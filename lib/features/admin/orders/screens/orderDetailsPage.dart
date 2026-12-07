import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/features/admin/orders/providers/adminOrderProviders.dart';
import 'package:app/features/admin/orders/providers/liveLocationService.dart';
import 'package:app/features/admin/orders/screens/orderNavigationPage.dart';
import 'package:app/features/admin/orders/widgets/assignPartnerBottomSheet.dart';
import 'package:app/features/admin/orders/widgets/orderMapHelpers.dart';
import 'package:app/features/admin/orders/widgets/order_details_info_cards.dart';
import 'package:app/features/admin/orders/widgets/order_details_location_card.dart';
import 'package:app/features/admin/orders/widgets/order_details_status_card.dart';

class OrderDetailsPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> order;
  final Function(dynamic orderId, String newStatus)? onStatusUpdate;

  const OrderDetailsPage({
    super.key,
    required this.order,
    this.onStatusUpdate,
  });

  @override
  ConsumerState<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends ConsumerState<OrderDetailsPage> {
  late Map<String, dynamic> _order;

  @override
  void initState() {
    super.initState();
    _order = Map<String, dynamic>.from(widget.order);
    final initialStatus = (_order['status'] ?? 'Pending').toString();
    final initialPartner = _order['delivery_partner'] is Map<String, dynamic>
        ? _order['delivery_partner'] as Map<String, dynamic>
        : (_order['delivery_assignment'] is Map &&
                _order['delivery_assignment']['delivery_partner'] is Map
            ? Map<String, dynamic>.from(_order['delivery_assignment']['delivery_partner'])
            : null);

    Future.microtask(() {
      if (!mounted) return;
      ref.read(orderDetailsUiProvider.notifier).init(
            currentStatus: initialStatus,
            assignedPartner: initialPartner,
          );
      _fetchAdminLocation();
    });
  }

  Future<void> _fetchAdminLocation() async {
    if (!mounted) return;
    ref.read(orderDetailsUiProvider.notifier).setLocatingAdmin(true);
    try {
      final loc = await LiveLocationService.getLiveLocation();
      if (mounted) {
        ref.read(orderDetailsUiProvider.notifier).setAdminLocation(
              point: loc.point,
              address: loc.address,
              isLocating: false,
            );
      }
    } catch (_) {
      if (mounted) {
        ref.read(orderDetailsUiProvider.notifier).setAdminLocation(
              point: LiveLocationService.defaultPoint,
              address: LiveLocationService.defaultAddress,
              isLocating: false,
            );
      }
    }
  }

  String _formatDateTime(dynamic dt) {
    if (dt == null) return 'N/A';
    try {
      final parsed = DateTime.parse(dt.toString()).toLocal();
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = months[parsed.month - 1];
      final day = parsed.day.toString().padLeft(2, '0');
      final year = parsed.year;
      final hour = parsed.hour > 12 ? parsed.hour - 12 : (parsed.hour == 0 ? 12 : parsed.hour);
      final ampm = parsed.hour >= 12 ? 'PM' : 'AM';
      final min = parsed.minute.toString().padLeft(2, '0');
      return '$day $month $year, $hour:$min $ampm';
    } catch (_) {
      return dt.toString();
    }
  }

  void _updateStatus(String newStatus) {
    _order['status'] = newStatus;
    ref.read(orderDetailsUiProvider.notifier).setStatus(newStatus);
    widget.onStatusUpdate?.call(_order['id'], newStatus);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order status updated to $newStatus'),
        backgroundColor: const Color(0xFF185B3A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showAssignDeliveryDialog() async {
    final uiState = ref.read(orderDetailsUiProvider);
    final orderId = _order['id']?.toString() ?? '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AssignPartnerBottomSheet(
        orderId: orderId,
        currentAssignedId: uiState.assignedPartner?['id']?.toString(),
        onPartnerAssigned: (partner) {
          final currentStatus = ref.read(orderDetailsUiProvider).currentStatus;
          String? nextStatus;
          if (currentStatus.toLowerCase() == 'pending') {
            nextStatus = 'Processing';
            _order['status'] = 'Processing';
          }
          ref.read(orderDetailsUiProvider.notifier).setAssignedPartner(
                partner,
                newStatus: nextStatus,
              );
          widget.onStatusUpdate?.call(
            _order['id'],
            ref.read(orderDetailsUiProvider).currentStatus,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(orderDetailsUiProvider);
    final orderId = (_order['id'] ?? '').toString();
    final total = _order['total_amount'] ?? _order['total'] ?? '0';
    final user = _order['account'] ?? _order['user'] ?? {};
    final customerName = (user['full_name'] ?? user['name'] ?? _order['customer_name'] ?? 'Customer').toString();
    final customerPhone = (user['phone'] ?? _order['customer_phone'] ?? _order['phone'] ?? '').toString();
    final customerEmail = (user['email'] ?? _order['email'] ?? '').toString();
    final paymentMethod = (_order['payment_method'] ?? 'Cash on Delivery').toString();
    final paymentStatus = (_order['payment_status'] ?? 'pending').toString();
    final deliverySlot = (_order['delivery_slot'] ?? 'Standard Delivery').toString();
    final createdAt = _formatDateTime(_order['created_at']);
    final items = (_order['order_items'] is List)
        ? (_order['order_items'] as List)
        : ((_order['items'] is List) ? (_order['items'] as List) : []);

    // 1. Orderer Device Location
    final deviceLat = toDouble(_order['device_latitude']);
    final deviceLng = toDouble(_order['device_longitude']);
    final devicePoint = (deviceLat != null && deviceLng != null) ? LatLng(deviceLat, deviceLng) : null;
    final deviceAddress = _order['device_location_address']?.toString();

    // 2. Delivery Destination Location
    final snapshot = _order['address_snapshot'] is Map ? _order['address_snapshot'] as Map : null;
    final destLat = toDouble(_order['destination_latitude']) ??
        (snapshot != null ? toDouble(snapshot['latitude']) : null);
    final destLng = toDouble(_order['destination_longitude']) ??
        (snapshot != null ? toDouble(snapshot['longitude']) : null);
    final destPoint = (destLat != null && destLng != null) ? LatLng(destLat, destLng) : null;

    final destAddress = _order['destination_address']?.toString() ??
        _order['delivery_address']?.toString() ??
        (snapshot != null
            ? (snapshot['address'] ?? snapshot['street'] ?? snapshot['details'])?.toString()
            : null) ??
        'Delivery Destination';

    // 3. Discrepancy & Delivery Leg Distance
    double discrepancyKm = (_order['location_discrepancy_km'] as num?)?.toDouble() ?? 0.0;
    if (discrepancyKm == 0 && devicePoint != null && destPoint != null) {
      discrepancyKm = calcDistanceKm(devicePoint, destPoint);
    }
    final isFraudFlagged = _order['is_fraud_flagged'] == true || discrepancyKm > 15.0;

    final deliveryDistanceKm = destPoint != null
        ? calcDistanceKm(uiState.adminPoint, destPoint)
        : (devicePoint != null ? calcDistanceKm(uiState.adminPoint, devicePoint) : 0.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${orderId.length > 8 ? orderId.substring(0, 8) : orderId}',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              createdAt,
              style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: orderDetailsStatusBg(uiState.currentStatus),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              uiState.currentStatus.toUpperCase(),
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: orderDetailsStatusColor(uiState.currentStatus),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrderDetailsStatusCard(
              currentStatus: uiState.currentStatus,
              assignedPartner: uiState.assignedPartner,
              onAssignPartner: _showAssignDeliveryDialog,
              onUpdateStatus: _updateStatus,
            ),
            const SizedBox(height: 16),
            OrderDetailsCustomerCard(
              name: customerName,
              phone: customerPhone,
              email: customerEmail,
              address: destAddress,
            ),
            const SizedBox(height: 16),
            OrderDetailsLocationCard(
              adminPoint: uiState.adminPoint,
              adminAddress: uiState.adminAddress,
              isLocatingAdmin: uiState.isLocatingAdmin,
              onRefreshAdminLocation: _fetchAdminLocation,
              devicePoint: devicePoint,
              deviceAddress: deviceAddress,
              destPoint: destPoint,
              destAddress: destAddress,
              discrepancyKm: discrepancyKm,
              deliveryDistanceKm: deliveryDistanceKm,
              isFraudFlagged: isFraudFlagged,
              onOpenNavigation: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderNavigationPage(
                      order: _order,
                      adminPoint: uiState.adminPoint,
                      adminAddress: uiState.adminAddress,
                      devicePoint: devicePoint,
                      deviceAddress: deviceAddress,
                      destPoint: destPoint,
                      destAddress: destAddress,
                      discrepancyKm: discrepancyKm,
                      deliveryDistanceKm: deliveryDistanceKm,
                      isFraudFlagged: isFraudFlagged,
                      onStatusUpdate: (id, newStatus) {
                        ref.read(orderDetailsUiProvider.notifier).setStatus(newStatus);
                        widget.onStatusUpdate?.call(id, newStatus);
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            OrderDetailsItemsCard(items: items),
            const SizedBox(height: 16),
            OrderDetailsPaymentCard(
              total: total,
              paymentMethod: paymentMethod,
              paymentStatus: paymentStatus,
              deliverySlot: deliverySlot,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
