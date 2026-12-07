import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

Color orderStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'cancelled':
    case 'canceled':
      return const Color(0xFFE11D48);
    case 'pending':
      return const Color(0xFFD97706);
    case 'packed':
      return const Color(0xFF2563EB);
    case 'on the way':
    case 'out for delivery':
      return const Color(0xFF7C3AED);
    case 'delivered':
    default:
      return const Color(0xFF16A34A);
  }
}

Color orderStatusBg(String status) {
  switch (status.toLowerCase()) {
    case 'cancelled':
    case 'canceled':
      return const Color(0xFFFEE2E2);
    case 'pending':
      return const Color(0xFFFEF3C7);
    case 'packed':
      return const Color(0xFFDBEAFE);
    case 'on the way':
    case 'out for delivery':
      return const Color(0xFFEDE9FE);
    case 'delivered':
    default:
      return const Color(0xFFDCFCE7);
  }
}

class AdminOrderStatusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const AdminOrderStatusChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onTap;
  final void Function(dynamic orderId, String newStatus) onUpdateStatus;

  const AdminOrderCard({
    super.key,
    required this.order,
    required this.onTap,
    required this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    final rawId = order['id']?.toString() ?? 'ORD';
    final id = (rawId.length > 8 ? rawId.substring(0, 8) : rawId).toUpperCase();
    final status = order['status']?.toString() ?? 'Pending';
    final totalPaise = order['total_paise'] ??
        order['total_amount_paise'] ??
        ((order['total_amount'] ?? 0) * 100);
    final total = (totalPaise / 100).round();
    final paymentMethod = order['payment_method'] ?? 'Cash on Delivery';
    final user = order['users'] is Map ? order['users'] : null;
    final customerName = user?['full_name'] ?? user?['name'] ?? order['customer_name'] ?? 'Customer';
    final phone = user?['phone'] ?? order['phone'] ?? '';
    final items = (order['order_items'] is List)
        ? (order['order_items'] as List)
        : ((order['items'] is List) ? (order['items'] as List) : []);

    final discrepancyKm = (order['location_discrepancy_km'] as num?)?.toDouble() ?? 0.0;
    final isFraudFlagged = order['is_fraud_flagged'] == true || discrepancyKm > 15;

    final snapshot = order['address_snapshot'] is Map ? order['address_snapshot'] as Map : null;
    final destAddress = order['destination_address']?.toString() ??
        (snapshot != null
            ? (snapshot['address'] ?? snapshot['street'] ?? snapshot['details'])?.toString()
            : null) ??
        'Delivery Address';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFraudFlagged ? const Color(0xFFFDA4AF) : const Color(0xFFE2E8F0),
          width: isFraudFlagged ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Order ID, Status, and Click Affordance
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.receipt_long_rounded, color: Color(0xFF185B3A), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Order #$id',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: orderStatusBg(status),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status,
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: orderStatusColor(status),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF94A3B8)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Customer Info
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 15, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      customerName,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF334155),
                      ),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        '•  $phone',
                        style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),

                // Destination Address
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFFE11D48)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        destAddress,
                        style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF475569)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Discrepancy & Verification Minimal Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isFraudFlagged ? const Color(0xFFFEE2E8) : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFraudFlagged ? Icons.warning_amber_rounded : Icons.shield_rounded,
                            size: 13,
                            color: isFraudFlagged ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFraudFlagged
                                ? 'High Risk: ${discrepancyKm.toStringAsFixed(1)} km discrepancy'
                                : (discrepancyKm > 0
                                    ? 'GPS Verified • ${discrepancyKm.toStringAsFixed(1)} km'
                                    : 'GPS Verified • Match'),
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isFraudFlagged ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${items.length} item(s)',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Bottom Row: Total Amount & Status Quick Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total: ₹$total',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF185B3A),
                          ),
                        ),
                        Text(
                          paymentMethod,
                          style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (status.toLowerCase() == 'pending')
                          _buildTransitionBtn(
                            'Mark Packed',
                            const Color(0xFF2563EB),
                            () => onUpdateStatus(order['id'], 'Packed'),
                          ),
                        if (status.toLowerCase() == 'packed')
                          _buildTransitionBtn(
                            'Dispatch',
                            const Color(0xFF7C3AED),
                            () => onUpdateStatus(order['id'], 'On the way'),
                          ),
                        if (status.toLowerCase() == 'on the way')
                          _buildTransitionBtn(
                            'Mark Delivered',
                            const Color(0xFF16A34A),
                            () => onUpdateStatus(order['id'], 'Delivered'),
                          ),
                        if (status.toLowerCase() != 'delivered' &&
                            status.toLowerCase() != 'cancelled') ...[
                          const SizedBox(width: 6),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFE11D48),
                              side: const BorderSide(color: Color(0xFFFDA4AF)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => onUpdateStatus(order['id'], 'Cancelled'),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransitionBtn(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
