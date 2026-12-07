import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/orders/providers/orderProviders.dart';
import 'package:app/features/customer/orders/widgets/orderTrackingMap.dart';
import 'package:app/features/customer/orders/widgets/orderTrackingSheet.dart';

class OrderTrackingPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> order;

  const OrderTrackingPage({
    super.key,
    required this.order,
  });

  @override
  ConsumerState<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends ConsumerState<OrderTrackingPage> {
  final MapController _mapController = MapController();
  Timer? _pollTimer;

  static const LatLng _storeHubLocation = LatLng(27.7172, 85.3240);

  Map<String, dynamic> get _order => ref.read(orderTrackingOrderProvider) ?? widget.order;
  bool get _isLoading => ref.read(orderTrackingIsLoadingProvider);
  LatLng get _customerLocation => ref.read(orderTrackingCustomerLocationProvider);
  LatLng? get _riderLocation => ref.read(orderTrackingRiderLocationProvider);
  List<LatLng> get _routePoints => ref.read(orderTrackingRoutePointsProvider);
  double get _distanceMeters => ref.read(orderTrackingDistanceMetersProvider);
  double get _durationSecs => ref.read(orderTrackingDurationSecsProvider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(orderTrackingOrderProvider.notifier).state = Map<String, dynamic>.from(widget.order);
      _resolveCoordinates();
      _refreshTracking();
    });
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) _refreshTracking();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _resolveCoordinates() {
    final snap = _order['address_snapshot'] is Map
        ? Map<String, dynamic>.from(_order['address_snapshot'] as Map)
        : <String, dynamic>{};

    final destLat = (_order['destination_latitude'] ??
            snap['latitude'] ??
            _order['device_latitude'] ??
            27.7025) as num;
    final destLng = (_order['destination_longitude'] ??
            snap['longitude'] ??
            _order['device_longitude'] ??
            85.3120) as num;

    final customerLoc = LatLng(destLat.toDouble(), destLng.toDouble());
    ref.read(orderTrackingCustomerLocationProvider.notifier).state = customerLoc;

    final partner = _order['delivery_partner'] is Map
        ? Map<String, dynamic>.from(_order['delivery_partner'] as Map)
        : null;

    if (partner != null &&
        partner['current_latitude'] is num &&
        partner['current_longitude'] is num) {
      ref.read(orderTrackingRiderLocationProvider.notifier).state = LatLng(
        (partner['current_latitude'] as num).toDouble(),
        (partner['current_longitude'] as num).toDouble(),
      );
    } else {
      final status = (_order['status'] ?? 'Pending').toString().toLowerCase();
      if (status == 'on the way' || status == 'out for delivery') {
        ref.read(orderTrackingRiderLocationProvider.notifier).state = LatLng(
          (_storeHubLocation.latitude + customerLoc.latitude) / 2,
          (_storeHubLocation.longitude + customerLoc.longitude) / 2,
        );
      } else if (status == 'delivered') {
        ref.read(orderTrackingRiderLocationProvider.notifier).state = customerLoc;
      } else {
        ref.read(orderTrackingRiderLocationProvider.notifier).state = _storeHubLocation;
      }
    }
  }

  Future<void> _refreshTracking() async {
    final orderId = _order['id']?.toString() ?? '';
    if (orderId.isEmpty) {
      await _computeRoute();
      return;
    }

    if (mounted) ref.read(orderTrackingIsLoadingProvider.notifier).state = true;
    try {
      final updated = await ref.read(customerOrderRepositoryProvider).fetchOrderById(orderId);
      if (updated != null && mounted) {
        ref.read(orderTrackingOrderProvider.notifier).state = updated;
        _resolveCoordinates();
      }
    } catch (_) {}
    await _computeRoute();
    if (mounted) ref.read(orderTrackingIsLoadingProvider.notifier).state = false;
  }

  Future<void> _computeRoute() async {
    final origin = _riderLocation ?? _storeHubLocation;
    try {
      final routing = ref.read(routingServiceProvider);
      final res = await routing.fetchRoute([origin, _customerLocation]);
      if (res != null && mounted) {
        ref.read(orderTrackingRoutePointsProvider.notifier).state = res.points;
        ref.read(orderTrackingDistanceMetersProvider.notifier).state = res.distanceMeters;
        ref.read(orderTrackingDurationSecsProvider.notifier).state = res.durationSecs;
        return;
      }
    } catch (_) {}

    if (mounted) {
      ref.read(orderTrackingRoutePointsProvider.notifier).state = [origin, _customerLocation];
    }
  }

  int _currentStepIndex(String status) {
    final s = status.toLowerCase();
    if (s == 'delivered') return 3;
    if (s == 'out for delivery' || s == 'on the way') return 2;
    if (s == 'processing' || s == 'packed') return 1;
    return 0;
  }

  Future<void> _callRider(String phone) async {
    if (phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(orderTrackingOrderProvider);
    ref.watch(orderTrackingIsLoadingProvider);
    ref.watch(orderTrackingCustomerLocationProvider);
    ref.watch(orderTrackingRiderLocationProvider);
    ref.watch(orderTrackingRoutePointsProvider);
    ref.watch(orderTrackingDistanceMetersProvider);
    ref.watch(orderTrackingDurationSecsProvider);

    final status = (_order['status'] ?? 'Pending').toString();
    final isCancelled = status.toLowerCase() == 'cancelled' || status.toLowerCase() == 'canceled';
    final stepIdx = _currentStepIndex(status);
    final rawId = _order['id']?.toString() ?? '';
    final shortId = (rawId.length > 8 ? rawId.substring(0, 8) : rawId).toUpperCase();

    final partner = _order['delivery_partner'] is Map
        ? Map<String, dynamic>.from(_order['delivery_partner'] as Map)
        : null;
    final riderName = (partner?['full_name'] ?? 'Dovan Express Rider').toString();
    final riderPhone = (partner?['phone'] ?? '').toString();
    final riderVehicle = (partner?['vehicle_type'] ?? 'Bike').toString().toUpperCase();
    final riderRating = (partner?['rating'] ?? 4.9).toString();

    final snap = _order['address_snapshot'] is Map
        ? Map<String, dynamic>.from(_order['address_snapshot'] as Map)
        : <String, dynamic>{};
    final destAddress = (_order['destination_address'] ??
            snap['address'] ??
            snap['street'] ??
            'Delivery Destination')
        .toString();

    final etaMins = stepIdx == 3
        ? 0
        : (_durationSecs > 0 ? (_durationSecs / 60).ceil() + (stepIdx < 2 ? 10 : 2) : 18);
    final distKm = _distanceMeters > 0 ? (_distanceMeters / 1000).toStringAsFixed(1) : '1.8';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Positioned.fill(
              bottom: MediaQuery.of(context).size.height * 0.44,
              child: OrderTrackingMap(
                mapController: _mapController,
                storeHubLocation: _storeHubLocation,
                customerLocation: _customerLocation,
                riderLocation: _riderLocation,
                routePoints: _routePoints,
                isCancelled: isCancelled,
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              right: 16,
              child: OrderTrackingTopBar(
                shortId: shortId,
                isCancelled: isCancelled,
                isLoading: _isLoading,
                onBack: () => Navigator.pop(context),
                onRefresh: _refreshTracking,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: OrderTrackingSheet(
                isCancelled: isCancelled,
                stepIdx: stepIdx,
                etaMins: etaMins,
                distKm: distKm,
                partner: partner,
                riderName: riderName,
                riderPhone: riderPhone,
                riderVehicle: riderVehicle,
                riderRating: riderRating,
                addressLabel: (snap['label'] ?? 'Address').toString(),
                destAddress: destAddress,
                onCallRider: _callRider,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
