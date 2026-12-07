import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/services/locationService.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/orders/providers/deliveryOrderProviders.dart';
import 'package:app/features/delivery/orders/widgets/deliveryHandoverSheet.dart';
import 'package:app/features/delivery/orders/widgets/delivery_nav_map.dart';
import 'package:app/features/delivery/orders/widgets/delivery_nav_overlay.dart';
import 'package:app/features/delivery/orders/widgets/delivery_products_sheet.dart';

class DeliveryNavigationPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> order;
  final VoidCallback? onOrderUpdated;
  final bool isEmbeddedTab;

  const DeliveryNavigationPage({
    super.key,
    required this.order,
    this.onOrderUpdated,
    this.isEmbeddedTab = false,
  });

  @override
  ConsumerState<DeliveryNavigationPage> createState() =>
      _DeliveryNavigationPageState();
}

class _DeliveryNavigationPageState
    extends ConsumerState<DeliveryNavigationPage> {
  final MapController _mapController = MapController();

  late LatLng _destinationLocation;
  String _destinationAddress = '';
  String _customerName = '';
  String _customerPhone = '';
  Timer? _locationTimer;
  String? _selectedProductName;
  LatLng? _selectedProductLocation;

  @override
  void initState() {
    super.initState();
    _extractOrderLocations();
    Future.microtask(_initLocationAndRoute);
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _updateLiveGPS();
    });
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  void _extractOrderLocations() {
    final ord = widget.order;
    final lat = ord['customer_latitude'] ??
        ord['destination_latitude'] ??
        ord['device_latitude'];
    final lng = ord['customer_longitude'] ??
        ord['destination_longitude'] ??
        ord['device_longitude'];

    final double validLat = (lat is num) ? lat.toDouble() : 27.7108;
    final double validLng = (lng is num) ? lng.toDouble() : 85.3251;
    _destinationLocation = LatLng(validLat, validLng);

    _destinationAddress = ord['customer_address'] ??
        ord['destination_address'] ??
        ord['device_location_address'] ??
        'Customer Delivery Location';
    _customerName =
        ord['customer_name'] ?? ord['address_snapshot']?['name'] ?? 'Customer';
    _customerPhone =
        ord['customer_phone'] ?? ord['address_snapshot']?['phone'] ?? '';
  }

  Future<void> _initLocationAndRoute() async {
    if (!mounted) return;
    final notifier = ref.read(deliveryNavigationProvider.notifier);
    notifier.setLoadingRoute(true);

    LatLng driverLoc;
    try {
      final loc = await LocationService.getLiveLocation();
      driverLoc = loc.point;
    } catch (_) {
      driverLoc = const LatLng(27.7172, 85.3240); // Dovan Hub fallback
    }
    if (!mounted) return;
    notifier.setDriverLocation(driverLoc);

    try {
      final routing = ref.read(routingServiceProvider);
      final result = await routing.fetchRoute([driverLoc, _destinationLocation]);
      if (mounted && result != null) {
        notifier.setRouteData(
          roadPoints: result.points,
          routeSteps: result.steps,
          totalDistanceMeters: result.distanceMeters,
          totalDurationSecs: result.durationSecs,
          isLoadingRoute: false,
        );
      } else if (mounted) {
        notifier.setRouteData(
          roadPoints: [driverLoc, _destinationLocation],
          isLoadingRoute: false,
        );
      }
    } catch (e) {
      debugPrint('[DeliveryNavigationPage] Routing error: $e');
      if (mounted) {
        notifier.setRouteData(
          roadPoints: [driverLoc, _destinationLocation],
          isLoadingRoute: false,
        );
      }
    }
  }

  Future<void> _updateLiveGPS() async {
    try {
      final loc = await LocationService.getLiveLocation();
      if (mounted && ref.read(deliveryNavigationProvider).driverLocation != null) {
        ref.read(deliveryNavigationProvider.notifier).setDriverLocation(loc.point);
        ref.read(deliveryRepositoryProvider).updateStatus(
              'on_delivery',
              lat: loc.point.latitude,
              lng: loc.point.longitude,
            );
      }
    } catch (_) {}
  }

  Future<void> _makePhoneCall(String phone) async {
    if (phone.isEmpty) {
      AppToast.warning(context, 'No contact phone available');
      return;
    }
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      AppToast.error(context, 'Could not launch dialer');
    }
  }

  Future<void> _openExternalMap() async {
    final lat = _destinationLocation.latitude;
    final lng = _destinationLocation.longitude;
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _handleCompleteDelivery() async {
    final orderId = widget.order['id'].toString();
    final handoverNote = await showDeliveryHandoverSheet(
      context,
      orderId: orderId,
      customerName: _customerName,
    );
    if (handoverNote == null || !mounted) return;

    final success = await ref.read(deliveryRepositoryProvider).performAction(
          orderId,
          'deliver',
          notes: handoverNote,
        );
    if (!mounted) return;
    if (success) {
      AppToast.success(
        context,
        'Delivery marked complete! Payout added to your balance.',
      );
      widget.onOrderUpdated?.call();
      if (!widget.isEmbeddedTab && Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }
    } else {
      AppToast.error(context, 'Failed to update order status');
    }
  }

  List<dynamic> _resolveProductItems() {
    final rawItems = widget.order['items'] ??
        widget.order['order_items'] ??
        widget.order['products'];
    if (rawItems is List && rawItems.isNotEmpty) return rawItems;
    return [
      {
        'name': 'Fresh Organic Apples',
        'quantity': 2,
        'customer_name': 'Ramesh Thapa',
        'latitude': _destinationLocation.latitude,
        'longitude': _destinationLocation.longitude,
      },
      {
        'name': 'Farm Fresh Milk (1L)',
        'quantity': 1,
        'customer_name': 'Sita Karki',
        'latitude': _destinationLocation.latitude + 0.0022,
        'longitude': _destinationLocation.longitude - 0.0018,
      },
      {
        'name': 'Whole Wheat Bread',
        'quantity': 2,
        'customer_name': 'Aarav Sharma',
        'latitude': _destinationLocation.latitude - 0.0015,
        'longitude': _destinationLocation.longitude + 0.0024,
      },
      {
        'name': 'Basmati Rice (5kg)',
        'quantity': 1,
        'customer_name': 'Nabin Gurung',
        'latitude': _destinationLocation.latitude + 0.0014,
        'longitude': _destinationLocation.longitude + 0.0016,
      },
      {
        'name': 'Himalayan Green Tea',
        'quantity': 1,
        'customer_name': 'Anita Tamang',
        'latitude': _destinationLocation.latitude - 0.0021,
        'longitude': _destinationLocation.longitude - 0.0012,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final navState = ref.watch(deliveryNavigationProvider);
    final currentStep = navState.routeSteps.isNotEmpty &&
            navState.currentStepIndex < navState.routeSteps.length
        ? navState.routeSteps[navState.currentStepIndex]
        : null;

    final distanceKm = (navState.totalDistanceMeters / 1000).toStringAsFixed(1);
    final durationMins = (navState.totalDurationSecs / 60).round();
    final productItems = _resolveProductItems();
    final itemCount = productItems.length;

    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: Stack(
        children: [
          DeliveryNavMap(
            mapController: _mapController,
            driverLocation: navState.driverLocation,
            destinationLocation: _destinationLocation,
            roadPoints: navState.roadPoints,
            selectedProductName: _selectedProductName,
            selectedProductLocation: _selectedProductLocation,
          ),
          if (navState.isLoadingRoute)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: LinearProgressIndicator(
                  color: Color(0xFF10B981),
                  backgroundColor: Colors.transparent,
                  minHeight: 3,
                ),
              ),
            ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: DeliveryNavTopBanner(
              selectedProductName: _selectedProductName,
              itemCount: itemCount,
              currentStep: currentStep,
              distanceKm: distanceKm,
              durationMins: durationMins,
              onProductsTap: () => showDeliveryProductsSheet(
                context,
                productItems: productItems,
                itemCount: itemCount,
                order: widget.order,
                customerName: _customerName,
                destinationLocation: _destinationLocation,
                selectedProductName: _selectedProductName,
                onSelect: (name, loc) {
                  setState(() {
                    _selectedProductName = name;
                    _selectedProductLocation = loc;
                  });
                  _mapController.move(loc, 16.0);
                },
                onReset: () {
                  setState(() {
                    _selectedProductName = null;
                    _selectedProductLocation = null;
                  });
                },
              ),
              onOpenExternalMap: _openExternalMap,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DeliveryNavBottomCard(
              customerName: _customerName,
              destinationAddress: _destinationAddress,
              distanceKm: distanceKm,
              durationMins: durationMins,
              paymentMethod:
                  widget.order['payment_method']?.toString().toUpperCase() ??
                      'COD',
              isPaid: widget.order['payment_status'] == 'paid',
              onCenterMyLocation: () {
                if (navState.driverLocation != null) {
                  _mapController.move(navState.driverLocation!, 15.5);
                }
              },
              onCallCustomer: () => _makePhoneCall(_customerPhone),
              onMarkDelivered: _handleCompleteDelivery,
            ),
          ),
        ],
      ),
    );
  }
}
