import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/orders/widgets/deliveryHandoverSheet.dart';
import 'package:app/features/delivery/shifts/widgets/google_maps_pin_icon.dart';

/// Order card used in the Assigned and Remaining tabs of DeliveryShiftsPage.
class DeliveryOrderCard extends ConsumerWidget {
  final Map<String, dynamic> order;
  final bool isAssigned;

  const DeliveryOrderCard({
    super.key,
    required this.order,
    required this.isAssigned,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderId = order['id']?.toString() ?? '';
    final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
    final customerName = (order['customer_name'] ?? 'Customer').toString();
    final customerPhone = (order['customer_phone'] ?? '').toString();
    final address =
        (order['delivery_address'] ?? order['customer_address'] ?? 'Kathmandu')
            .toString();
    final assignedBy =
        (order['assigned_by'] ?? order['admin_name'] ?? 'Dovan Admin')
            .toString();
    final itemCount = (order['item_count'] as num?)?.toInt() ??
        (order['items'] is List ? (order['items'] as List).length : 1);
    final imageUrl =
        (order['image_url'] ?? order['product_image'])?.toString();
    final rawPayment =
        (order['payment_method'] ?? 'cash').toString().toLowerCase();
    final isEsewa = rawPayment.contains('esewa');
    final paymentLabel = isEsewa ? 'Paid via eSewa' : 'Paid via Cash';
    final totalPrice = order['total_price']?.toString() ??
        (order['total_paise'] != null
            ? 'Rs ${((order['total_paise'] as num) / 100).toStringAsFixed(0)}'
            : null);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (imageUrl != null && imageUrl.isNotEmpty)
                    ? Image.network(
                        imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _thumbFallback(),
                      )
                    : _thumbFallback(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Order #$shortId',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => ref
                              .read(deliveryDashboardTabIndexProvider.notifier)
                              .state = 1,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: GoogleMapsPinIcon(size: 22),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$customerName • $address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 12.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 13,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Assigned by $assignedBy',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            'Qty: $itemCount',
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isEsewa
                                ? AppColors.primaryMint
                                : AppColors.warningSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            paymentLabel,
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isEsewa
                                  ? AppColors.success
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                        if (totalPrice != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.divider,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              totalPrice,
                              style: GoogleFonts.outfit(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: isAssigned
                ? _buildAssignedActions(context, ref, orderId, shortId)
                : _buildRemainingActions(
                    context,
                    ref,
                    orderId: orderId,
                    shortId: shortId,
                    customerName: customerName,
                    customerPhone: customerPhone,
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAssignedActions(
    BuildContext context,
    WidgetRef ref,
    String orderId,
    String shortId,
  ) {
    return [
      Expanded(
        child: OutlinedButton(
          onPressed: () async {
            final ok = await ref.read(deliveryRepositoryProvider).performAction(
                  orderId,
                  'decline',
                  notes: 'Declined from Orders tab.',
                );
            if (!context.mounted) return;
            if (ok) {
              AppToast.success(context, 'Order #$shortId declined');
              ref
                  .read(deliveryDashboardNotifierProvider.notifier)
                  .loadOrdersOnly();
            } else {
              AppToast.error(context, 'Failed to decline order');
            }
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'Decline',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        flex: 2,
        child: ElevatedButton.icon(
          onPressed: () async {
            final ok = await ref.read(deliveryRepositoryProvider).performAction(
                  orderId,
                  'accept',
                  notes: 'Accepted from Orders tab.',
                );
            if (!context.mounted) return;
            if (ok) {
              AppToast.success(context, 'Order #$shortId accepted');
              ref
                  .read(deliveryDashboardNotifierProvider.notifier)
                  .loadOrdersOnly();
            } else {
              AppToast.error(context, 'Failed to accept order');
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
          label: Text(
            'Accept Order',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildRemainingActions(
    BuildContext context,
    WidgetRef ref, {
    required String orderId,
    required String shortId,
    required String customerName,
    required String customerPhone,
  }) {
    return [
      if (customerPhone.isNotEmpty) ...[
        OutlinedButton.icon(
          onPressed: () async {
            final uri = Uri(scheme: 'tel', path: customerPhone);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri);
            }
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(
            Icons.phone_outlined,
            size: 17,
            color: AppColors.primary,
          ),
          label: Text(
            'Call',
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: ElevatedButton.icon(
          onPressed: () async {
            final handoverNote = await showDeliveryHandoverSheet(
              context,
              orderId: orderId,
              customerName: customerName,
            );
            if (handoverNote == null || !context.mounted) return;
            final ok = await ref.read(deliveryRepositoryProvider).performAction(
                  orderId,
                  'deliver',
                  notes: handoverNote,
                );
            if (!context.mounted) return;
            if (ok) {
              AppToast.success(context, 'Order #$shortId marked as delivered');
              ref
                  .read(deliveryDashboardNotifierProvider.notifier)
                  .loadOrdersOnly();
            } else {
              AppToast.error(context, 'Failed to mark order as delivered');
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(
            Icons.check_circle_outline_rounded,
            size: 17,
            color: Colors.white,
          ),
          label: Text(
            'Mark Delivered',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ];
  }

  Widget _thumbFallback() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primaryMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: AppColors.primary,
        size: 26,
      ),
    );
  }
}
