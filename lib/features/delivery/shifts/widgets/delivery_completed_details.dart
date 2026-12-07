import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/delivery/shifts/widgets/google_maps_pin_icon.dart';

/// Slid-in detailed view of a completed delivery order shown in DeliveryShiftsPage.
class DeliveryCompletedDetailsView extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onBack;

  const DeliveryCompletedDetailsView({
    super.key,
    required this.order,
    required this.onBack,
  });

  Future<void> _openLocationInMaps(String address) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderId = order['id']?.toString() ?? '';
    final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
    final customerName = (order['customer_name'] ?? 'Customer').toString();
    final acceptedBy = (order['accepted_by'] ?? customerName).toString();
    final relation = (order['accepted_relation'] ?? 'Customer').toString();
    final contactPhone =
        (order['accepted_phone'] ?? order['customer_phone'] ?? '+977 9809876543')
            .toString();
    final assignedBy =
        (order['assigned_by'] ?? order['admin_name'] ?? 'Dovan Admin')
            .toString();
    final orderedFrom =
        (order['ordered_from'] ?? order['store'] ?? 'Dovan Supermarket, Kathmandu')
            .toString();
    final markedLocation = (order['marked_location'] ??
            order['delivery_address'] ??
            order['customer_address'] ??
            'Kathmandu')
        .toString();
    final rawPayment =
        (order['payment_method'] ?? 'cash').toString().toLowerCase();
    final isEsewa = rawPayment.contains('esewa');
    final paymentLabel = isEsewa ? 'Paid via eSewa' : 'Paid via Cash';
    final totalPrice = order['total_price']?.toString() ?? 'Rs 540';
    final rawItems =
        order['items'] ?? order['order_items'] ?? order['products'];
    final List<dynamic> items = (rawItems is List && rawItems.isNotEmpty)
        ? rawItems
        : [
            {'name': 'Fresh Organic Apples', 'quantity': 2, 'price': 'Rs 240'},
            {'name': 'Farm Fresh Milk (1L)', 'quantity': 1, 'price': 'Rs 110'},
            {'name': 'Whole Wheat Bread', 'quantity': 1, 'price': 'Rs 90'},
            {'name': 'Himalayan Green Tea', 'quantity': 1, 'price': 'Rs 100'},
          ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onBack,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Order #$shortId Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Delivered',
                  style: GoogleFonts.outfit(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Who Accepted & Contact Details
          _buildDetailsSection(
            title: 'Handover & Acceptance',
            children: [
              _buildDetailRow(
                Icons.how_to_reg_outlined,
                'Accepted By',
                acceptedBy,
              ),
              _buildDetailRow(
                Icons.people_outline_rounded,
                'Relation',
                relation,
              ),
              _buildDetailRow(Icons.phone_outlined, 'Contact', contactPhone),
              _buildDetailRow(
                Icons.verified_user_outlined,
                'Assigned By',
                assignedBy,
                isLast: true,
              ),
            ],
          ),
          const Divider(height: 28, color: AppColors.border),

          // Ordered From & Marked Location
          _buildDetailsSection(
            title: 'Order & Delivery Locations',
            children: [
              _buildDetailRow(
                Icons.storefront_outlined,
                'Ordered From',
                orderedFrom,
                onMapTap: () => _openLocationInMaps(orderedFrom),
              ),
              _buildDetailRow(
                Icons.location_on_outlined,
                'Delivered To',
                markedLocation,
                isLast: true,
                onMapTap: () => _openLocationInMaps(markedLocation),
              ),
            ],
          ),
          const Divider(height: 28, color: AppColors.border),

          // Products & Payment Summary
          _buildDetailsSection(
            title: 'Products (${items.length})',
            children: [
              ...items.map((item) {
                final m = item is Map ? item : <String, dynamic>{};
                final name = (m['name'] ??
                        m['product_name'] ??
                        m['title'] ??
                        item.toString())
                    .toString();
                final qty = m['quantity'] ?? m['qty'] ?? 1;
                final price = m['price']?.toString();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryMint,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${qty}x',
                          style: GoogleFonts.outfit(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (price != null)
                        Text(
                          price,
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF334155),
                          ),
                        ),
                    ],
                  ),
                );
              }),
              const Divider(height: 18, color: AppColors.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    paymentLabel,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isEsewa
                          ? AppColors.success
                          : const Color(0xFFB45309),
                    ),
                  ),
                  Text(
                    'Total: $totalPrice',
                    style: GoogleFonts.outfit(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.quicksand(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    bool isLast = false,
    VoidCallback? onMapTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF64748B)),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (onMapTap != null) ...[
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onMapTap,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: GoogleMapsPinIcon(size: 19),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
