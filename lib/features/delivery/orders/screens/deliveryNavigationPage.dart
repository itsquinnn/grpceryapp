import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/models/routeStep.dart';
import 'package:app/core/services/locationService.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/orders/providers/deliveryOrderProviders.dart';
import 'package:app/features/delivery/orders/widgets/deliveryRouteMetric.dart';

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
  ConsumerState<DeliveryNavigationPage> createState() => _DeliveryNavigationPageState();
}

class _DeliveryNavigationPageState extends ConsumerState<DeliveryNavigationPage> {
  final MapController _mapController = MapController();

  // Navigation State
  bool get _isLoadingRoute => ref.read(deliveryNavigationProvider).isLoadingRoute;
  LatLng? get _driverLocation => ref.read(deliveryNavigationProvider).driverLocation;
  late LatLng _destinationLocation;
  String _destinationAddress = '';
  String _customerName = '';
  String _customerPhone = '';
  List<LatLng> get _roadPoints => ref.read(deliveryNavigationProvider).roadPoints;
  List<RouteStep> get _routeSteps => ref.read(deliveryNavigationProvider).routeSteps;
  double get _totalDistanceMeters => ref.read(deliveryNavigationProvider).totalDistanceMeters;
  double get _totalDurationSecs => ref.read(deliveryNavigationProvider).totalDurationSecs;
  int get _currentStepIndex => ref.read(deliveryNavigationProvider).currentStepIndex;
  Timer? _locationTimer;
  String? _selectedProductName;
  LatLng? _selectedProductLocation;

  @override
  void initState() {
    super.initState();
    _extractOrderLocations();
    Future.microtask(() => _initLocationAndRoute());
    // Periodically update live GPS position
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

    // Customer / Destination coordinates (prioritize live device GPS if available)
    final lat = ord['customer_latitude'] ?? ord['destination_latitude'] ?? ord['device_latitude'];
    final lng = ord['customer_longitude'] ?? ord['destination_longitude'] ?? ord['device_longitude'];

    final double validLat = (lat is num) ? lat.toDouble() : 27.7108;
    final double validLng = (lng is num) ? lng.toDouble() : 85.3251;
    _destinationLocation = LatLng(validLat, validLng);

    _destinationAddress = ord['customer_address'] ?? ord['destination_address'] ?? ord['device_location_address'] ?? 'Customer Delivery Location';
    _customerName = ord['customer_name'] ?? ord['address_snapshot']?['name'] ?? 'Customer';
    _customerPhone = ord['customer_phone'] ?? ord['address_snapshot']?['phone'] ?? '';
  }

  Future<void> _initLocationAndRoute() async {
    if (!mounted) return;
    final notifier = ref.read(deliveryNavigationProvider.notifier);
    notifier.setLoadingRoute(true);

    // 1. Get current driver location
    LatLng driverLoc;
    try {
      final loc = await LocationService.getLiveLocation();
      driverLoc = loc.point;
    } catch (_) {
      driverLoc = const LatLng(27.7172, 85.3240); // Dovan Hub fallback
    }
    if (!mounted) return;
    notifier.setDriverLocation(driverLoc);

    // 2. Fetch OSRM Road Route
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
      if (mounted && _driverLocation != null) {
        ref.read(deliveryNavigationProvider.notifier).setDriverLocation(loc.point);
        // Also sync live location with backend
        ref.read(deliveryRepositoryProvider).updateStatus('on_delivery', lat: loc.point.latitude, lng: loc.point.longitude);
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
    } else {
      if (mounted) AppToast.error(context, 'Could not launch dialer');
    }
  }

  Future<void> _openExternalMap() async {
    final lat = _destinationLocation.latitude;
    final lng = _destinationLocation.longitude;
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _handleCompleteDelivery() async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Confirm Delivery', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
                      Text('Order #${widget.order['id']?.toString().substring(0, 8) ?? ''}', style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Has the order been handed over to $_customerName at the delivery location?',
              style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF334155), height: 1.4),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Cancel', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF185B3A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text('Mark Delivered', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      final success = await ref.read(deliveryRepositoryProvider).performAction(
        widget.order['id'].toString(),
        'deliver',
        notes: 'Handed over to customer at destination GPS coordinates.',
      );
      if (success) {
        if (mounted) {
          AppToast.success(context, 'Delivery marked complete! Payout added to your balance.');
          widget.onOrderUpdated?.call();
          if (!widget.isEmbeddedTab && Navigator.of(context).canPop()) {
            Navigator.pop(context);
          }
        }
      } else {
        if (mounted) AppToast.error(context, 'Failed to update order status');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(deliveryNavigationProvider);
    final currentStep = _routeSteps.isNotEmpty && _currentStepIndex < _routeSteps.length
        ? _routeSteps[_currentStepIndex]
        : null;

    final distanceKm = (_totalDistanceMeters / 1000).toStringAsFixed(1);
    final durationMins = (_totalDurationSecs / 60).round();
    final rawItems = widget.order['items'] ?? widget.order['order_items'] ?? widget.order['products'];
    final List<dynamic> productItems = (rawItems is List && rawItems.isNotEmpty)
        ? rawItems
        : [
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
    final int itemCount = productItems.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // 1. Interactive Map
          _driverLocation == null
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
              : FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _driverLocation!,
                    initialZoom: 14.5,
                  ),
                  children: [
                    // CartoDB Voyager / OSM Tiles
                    TileLayer(
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.dovan.groceryapp',
                    ),

                    // Road polyline
                    if (_roadPoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          // Outer glow
                          Polyline(
                            points: _roadPoints,
                            strokeWidth: 7,
                            color: const Color(0xFF10B981).withValues(alpha: 0.4),
                          ),
                          // Main route line
                          Polyline(
                            points: _roadPoints,
                            strokeWidth: 4.5,
                            color: const Color(0xFF185B3A),
                          ),
                        ],
                      ),

                    // Markers
                    MarkerLayer(
                      markers: [
                        // Rider Live GPS Marker
                        Marker(
                          point: _driverLocation!,
                          width: 50,
                          height: 50,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF185B3A),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2.5),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                                ),
                                child: const Icon(Icons.two_wheeler_rounded, color: Colors.white, size: 18),
                              ),
                            ],
                          ),
                        ),

                        // Destination Customer Marker
                        Marker(
                          point: _destinationLocation,
                          width: 50,
                          height: 50,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2.5),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                                ),
                                child: const Icon(Icons.person_pin_circle_rounded, color: Colors.white, size: 20),
                              ),
                            ],
                          ),
                        ),

                        // Selected Product Ordered Location Marker
                        if (_selectedProductLocation != null && _selectedProductName != null)
                          Marker(
                            point: _selectedProductLocation!,
                            width: 170,
                            height: 70,
                            alignment: Alignment.topCenter,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF16A34A), width: 1.5),
                                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 3))],
                                  ),
                                  child: Text(
                                    _selectedProductName!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(
                                      color: const Color(0xFF0F172A),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 13),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
          if (_isLoadingRoute)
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

          // 2. Top Turn-by-Turn Guidance Banner
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Column(
              children: [
                // Top App Bar Controls
                Center(
                  child: GestureDetector(
                    onTap: () => _showProductsSheet(productItems, itemCount),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 15, color: Color(0xFF185B3A)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _selectedProductName ?? (itemCount > 0 ? 'Products ($itemCount)' : 'Products'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(color: const Color(0xFF0F172A), fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 17,
                            color: Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Maneuver / Next Step Guidance Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))],
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.turn_right_rounded, color: Color(0xFF16A34A), size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentStep != null ? currentStep.instruction : 'Head toward destination',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(color: const Color(0xFF0F172A), fontSize: 14.5, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentStep != null
                                  ? 'In ${currentStep.distanceMeters.toStringAsFixed(0)} meters'
                                  : '$distanceKm km remaining • ~${durationMins > 0 ? durationMins : 1} mins',
                              style: GoogleFonts.outfit(color: const Color(0xFF64748B), fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _openExternalMap,
                        icon: const Icon(Icons.open_in_new_rounded, color: Color(0xFF475569)),
                        tooltip: 'Open Google Maps',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Bottom Customer & Delivery Actions Card + Floating My Location Button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 12),
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 4,
                    shadowColor: Colors.black26,
                    child: IconButton(
                      icon: const Icon(Icons.my_location_rounded, color: Color(0xFF185B3A)),
                      tooltip: 'Center on my location',
                      onPressed: () {
                        if (_driverLocation != null) {
                          _mapController.move(_driverLocation!, 15.5);
                        }
                      },
                    ),
                  ),
                ),
                Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFE2E8F0),
                        child: Text(
                          _customerName.isNotEmpty ? _customerName[0].toUpperCase() : 'C',
                          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _customerName,
                              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                            ),
                            Text(
                              _destinationAddress,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      // Phone button
                      IconButton(
                        onPressed: () => _makePhoneCall(_customerPhone),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFDCFCE7),
                          foregroundColor: const Color(0xFF16A34A),
                        ),
                        icon: const Icon(Icons.phone_rounded, size: 20),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 10),

                  // Delivery Metrics (Distance, Time, Payment)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetric(Icons.route_rounded, '$distanceKm km', 'Distance'),
                      _buildMetric(Icons.timer_outlined, '${durationMins > 0 ? durationMins : 1} min', 'Est. Time'),
                      _buildMetric(
                        Icons.payments_outlined,
                        widget.order['payment_method']?.toString().toUpperCase() ?? 'COD',
                        widget.order['payment_status'] == 'paid' ? 'PAID' : 'COLLECT CASH',
                        highlight: widget.order['payment_status'] != 'paid',
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185B3A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      onPressed: _handleCompleteDelivery,
                      icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                      label: Text(
                        'Mark as Delivered',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProductsSheet(List<dynamic> productItems, int itemCount) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      itemCount > 0 ? 'Order Products ($itemCount)' : 'Order Products',
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF0F172A),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_selectedProductName != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedProductName = null;
                            _selectedProductLocation = null;
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: Text(
                          'Reset',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF16A34A),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (productItems.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: productItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 12, color: Color(0xFFE2E8F0)),
                      itemBuilder: (_, index) {
                        final item = productItems[index];
                        final map = item is Map ? item : <String, dynamic>{};
                        final itemName = (map['name'] ?? map['product_name'] ?? map['title'] ?? item.toString()).toString();
                        final qty = map['quantity'] ?? map['qty'] ?? 1;
                        final imageUrl = (map['image_url'] ?? map['image'] ?? map['thumbnail'])?.toString();
                        final itemLat = map['latitude'] ?? map['lat'];
                        final itemLng = map['longitude'] ?? map['lng'];
                        final itemCustomer = (map['customer_name'] ?? _customerName).toString();
                        final LatLng itemLoc = (itemLat is num && itemLng is num)
                            ? LatLng(itemLat.toDouble(), itemLng.toDouble())
                            : _destinationLocation;

                        return _buildProductSheetRow(
                          sheetContext: sheetContext,
                          title: '${qty}x $itemName',
                          selectedTitle: itemName,
                          customerName: itemCustomer,
                          imageUrl: imageUrl,
                          targetLoc: itemLoc,
                        );
                      },
                    ),
                  )
                else
                  _buildProductSheetRow(
                    sheetContext: sheetContext,
                    title: itemCount > 0
                        ? '$itemCount items • ${widget.order['store'] ?? 'Dovan Supermarket'}'
                        : 'Order Products',
                    selectedTitle: itemCount > 0 ? '$itemCount Order Items' : 'Order Items',
                    customerName: _customerName,
                    imageUrl: (widget.order['image_url'] ?? widget.order['product_image'])?.toString(),
                    targetLoc: _destinationLocation,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductSheetRow({
    required BuildContext sheetContext,
    required String title,
    required String selectedTitle,
    required String customerName,
    required String? imageUrl,
    required LatLng targetLoc,
  }) {
    final isSelected = _selectedProductName == selectedTitle;

    void selectProduct() {
      setState(() {
        _selectedProductName = selectedTitle;
        _selectedProductLocation = targetLoc;
      });
      Navigator.pop(sheetContext);
      _mapController.move(targetLoc, 16.0);
    }

    return InkWell(
      onTap: selectProduct,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? Image.network(
                      imageUrl,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildProductThumbFallback(),
                    )
                  : _buildProductThumbFallback(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF0F172A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFDCFCE7) : const Color(0xFF185B3A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isSelected ? 'Selected' : 'Change',
                style: GoogleFonts.outfit(
                  color: isSelected ? const Color(0xFF16A34A) : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductThumbFallback() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF185B3A), size: 22),
    );
  }

  Widget _buildMetric(IconData icon, String value, String label, {bool highlight = false}) {
    return DeliveryRouteMetric(
      icon: icon,
      value: value,
      label: label,
      highlight: highlight,
    );
  }
}
