import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/admin/orders/providers/adminOrderProviders.dart';
import 'package:app/features/admin/orders/widgets/orderMapHelpers.dart';
import 'package:app/features/admin/orders/widgets/order_navigation_overlays.dart';
import 'package:app/features/admin/orders/widgets/order_navigation_steps_sheet.dart';
import 'package:app/features/admin/orders/widgets/positionBarFloating.dart';

/// Dedicated full-screen Google Maps / inDrive style navigation page.
class OrderNavigationPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> order;
  final LatLng adminPoint;
  final String adminAddress;
  final LatLng? devicePoint;
  final String? deviceAddress;
  final LatLng? destPoint;
  final String destAddress;
  final double discrepancyKm;
  final double deliveryDistanceKm;
  final bool isFraudFlagged;
  final Function(dynamic orderId, String newStatus)? onStatusUpdate;

  const OrderNavigationPage({
    super.key,
    required this.order,
    required this.adminPoint,
    required this.adminAddress,
    this.devicePoint,
    this.deviceAddress,
    this.destPoint,
    required this.destAddress,
    required this.discrepancyKm,
    required this.deliveryDistanceKm,
    required this.isFraudFlagged,
    this.onStatusUpdate,
  });

  @override
  ConsumerState<OrderNavigationPage> createState() => _OrderNavigationPageState();
}

class _OrderNavigationPageState extends ConsumerState<OrderNavigationPage>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  Timer? _simulationTimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(orderNavigationProvider.notifier).setSimulatedPosition(widget.adminPoint);
      _fetchRoadRouteWithSteps();
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchRoadRouteWithSteps() async {
    if (!mounted) return;
    final notifier = ref.read(orderNavigationProvider.notifier);
    notifier.setLoadingRoute(true);

    final waypoints = <LatLng>[widget.adminPoint];
    if (widget.devicePoint != null) waypoints.add(widget.devicePoint!);
    if (widget.destPoint != null) waypoints.add(widget.destPoint!);

    if (waypoints.length < 2) {
      if (mounted) notifier.setLoadingRoute(false);
      return;
    }

    try {
      final result = await ref.read(routingServiceProvider).fetchRoute(
            waypoints,
            fallbackOrigin: widget.adminPoint,
          );

      if (result != null && mounted) {
        notifier.setRouteResult(
          roadRoutePoints: result.points,
          routeSteps: result.steps,
          totalDistanceMeters: result.distanceMeters,
          totalDurationSecs: result.durationSecs,
          isLoadingRoute: false,
          simulatedCurrentPosition:
              result.points.isNotEmpty ? result.points.first : widget.adminPoint,
        );
        _fitRoute();
        return;
      }
    } catch (e) {
      debugPrint('Error fetching OSRM road steps: $e');
    }

    if (mounted) {
      notifier.setRouteResult(
        roadRoutePoints: waypoints,
        isLoadingRoute: false,
      );
      _fitRoute();
    }
  }

  void _fitRoute() {
    final roadPoints = ref.read(orderNavigationProvider).roadRoutePoints;
    final points = roadPoints.isNotEmpty
        ? roadPoints
        : [widget.adminPoint, if (widget.destPoint != null) widget.destPoint!];
    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    _mapController.move(center, 14.2);
  }

  void _toggleLiveNavigationSimulation() {
    final navState = ref.read(orderNavigationProvider);
    final notifier = ref.read(orderNavigationProvider.notifier);

    if (navState.isNavigating) {
      _simulationTimer?.cancel();
      notifier.setNavigating(false);
      return;
    }

    if (navState.roadRoutePoints.isEmpty) return;
    notifier.startNavigation(
      resetIndices: navState.simulationCoordIndex >= navState.roadRoutePoints.length - 1,
    );

    _simulationTimer = Timer.periodic(const Duration(milliseconds: 350), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final current = ref.read(orderNavigationProvider);
      if (current.simulationCoordIndex < current.roadRoutePoints.length - 1) {
        final nextCoordIndex = current.simulationCoordIndex + 1;
        final nextPosition = current.roadRoutePoints[nextCoordIndex];
        var nextStepIdx = current.currentStepIndex;

        if (nextStepIdx < current.routeSteps.length - 1) {
          final nextStepLoc = current.routeSteps[nextStepIdx + 1].location;
          const distCalc = Distance();
          final meters = distCalc.as(LengthUnit.Meter, nextPosition, nextStepLoc);
          if (meters < 45) {
            nextStepIdx++;
          }
        }

        notifier.advanceSimulation(
          coordIndex: nextCoordIndex,
          position: nextPosition,
          stepIndex: nextStepIdx,
        );
        _mapController.move(nextPosition, 16.5);
      } else {
        timer.cancel();
        notifier.setNavigating(false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Arrived at Delivery Destination (${widget.destAddress})',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  String _getTileUrl(String mapLayer) {
    if (mapLayer == 'satellite') {
      return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
    }
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  @override
  Widget build(BuildContext context) {
    final navState = ref.watch(orderNavigationProvider);
    final order = widget.order;
    final customerName = (order['customer_name'] ?? order['full_name'] ?? 'Customer').toString();
    final customerPhone = (order['phone_number'] ?? order['customer_phone'] ?? '').toString();

    final currentStep = navState.routeSteps.isNotEmpty &&
            navState.currentStepIndex < navState.routeSteps.length
        ? navState.routeSteps[navState.currentStepIndex]
        : null;

    final roadKm = navState.totalDistanceMeters > 0
        ? (navState.totalDistanceMeters / 1000.0)
        : widget.deliveryDistanceKm;
    final roadMins = navState.totalDurationSecs > 0
        ? (navState.totalDurationSecs / 60.0).round()
        : ((roadKm * 2.8).round().clamp(2, 90));

    final etaTime = DateTime.now().add(Duration(minutes: roadMins));
    final etaHour = etaTime.hour > 12 ? etaTime.hour - 12 : (etaTime.hour == 0 ? 12 : etaTime.hour);
    final etaString =
        '$etaHour:${etaTime.minute.toString().padLeft(2, '0')} ${etaTime.hour >= 12 ? 'PM' : 'AM'}';

    final routeLinePoints = navState.roadRoutePoints.isNotEmpty
        ? navState.roadRoutePoints
        : [widget.adminPoint, if (widget.destPoint != null) widget.destPoint!];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.destPoint ?? widget.adminPoint,
              initialZoom: 14.5,
              maxZoom: 18.5,
              minZoom: 4.0,
            ),
            children: [
              TileLayer(
                urlTemplate: _getTileUrl(navState.mapLayer),
                userAgentPackageName: 'com.dovan.groceryapp',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routeLinePoints,
                    strokeWidth: 7.0,
                    color: const Color(0xFF064E3B).withValues(alpha: 0.85),
                  ),
                  Polyline(
                    points: routeLinePoints,
                    strokeWidth: 4.5,
                    color: const Color(0xFF10B981),
                  ),
                  if (widget.devicePoint != null &&
                      widget.destPoint != null &&
                      widget.isFraudFlagged)
                    Polyline(
                      points: [widget.devicePoint!, widget.destPoint!],
                      strokeWidth: 2.5,
                      color: const Color(0xFFE11D48),
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.adminPoint,
                    width: 140,
                    height: 52,
                    alignment: Alignment.topCenter,
                    child: const NavigationWaypointMarker(
                      label: 'A: Store Hub',
                      color: Color(0xFF16A34A),
                      icon: Icons.storefront_rounded,
                    ),
                  ),
                  if (widget.devicePoint != null)
                    Marker(
                      point: widget.devicePoint!,
                      width: 150,
                      height: 52,
                      alignment: Alignment.topCenter,
                      child: const NavigationWaypointMarker(
                        label: 'B: Buyer GPS',
                        color: Color(0xFF2563EB),
                        icon: Icons.phonelink_ring_rounded,
                      ),
                    ),
                  if (widget.destPoint != null)
                    Marker(
                      point: widget.destPoint!,
                      width: 150,
                      height: 52,
                      alignment: Alignment.topCenter,
                      child: const NavigationWaypointMarker(
                        label: 'C: Drop-off',
                        color: Color(0xFFE11D48),
                        icon: Icons.location_on_rounded,
                      ),
                    ),
                  if (navState.simulatedCurrentPosition != null)
                    Marker(
                      point: navState.simulatedCurrentPosition!,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withValues(alpha: 0.5),
                              blurRadius: 12,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                ],
              ),
            ],
          ),

          NavigationGuidanceBanner(
            isLoadingRoute: navState.isLoadingRoute,
            currentStep: currentStep,
            roadKm: roadKm,
            destAddress: widget.destAddress,
            isMuted: navState.isMuted,
            onToggleMute: () {
              ref.read(orderNavigationProvider.notifier).toggleMuted();
              final isMutedNow = ref.read(orderNavigationProvider).isMuted;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isMutedNow ? 'Audio Guidance Muted' : 'Audio Guidance Active'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),

          PositionBarFloating(
            onBack: () => Navigator.of(context).pop(),
            mapLayer: navState.mapLayer,
            onToggleLayer: () => ref.read(orderNavigationProvider.notifier).toggleMapLayer(),
            onRecenter: _fitRoute,
            onToggleSteps: () => ref.read(orderNavigationProvider.notifier).toggleStepsSheet(),
            stepsCount: navState.routeSteps.length,
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: NavigationBottomSheet(
              customerName: customerName,
              customerPhone: customerPhone,
              destAddress: widget.destAddress,
              hasDevicePoint: widget.devicePoint != null,
              roadKm: roadKm,
              roadMins: roadMins,
              etaString: etaString,
              isNavigating: navState.isNavigating,
              onCallCustomer: () => launchPhoneCall(customerPhone),
              onToggleNavigation: _toggleLiveNavigationSimulation,
              onLaunchGoogleMaps: () => launchGoogleMapsNavigation(
                origin: widget.adminPoint,
                destination: widget.destPoint ?? widget.adminPoint,
                waypoint: widget.devicePoint,
              ),
            ),
          ),

          if (navState.showStepsSheet)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => ref.read(orderNavigationProvider.notifier).setShowStepsSheet(false),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onTap: () {},
                    child: NavigationStepsSheet(
                      routeSteps: navState.routeSteps,
                      currentStepIndex: navState.currentStepIndex,
                      onClose: () =>
                          ref.read(orderNavigationProvider.notifier).setShowStepsSheet(false),
                      onSelectStep: (idx, step) {
                        ref.read(orderNavigationProvider.notifier).selectStep(idx);
                        _mapController.move(step.location, 16.0);
                      },
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
