import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/productQrSheet.dart';

String resolveSubmissionStatusKey(Map<String, dynamic> p) {
  final stock = (p['stock_quantity'] as num?)?.toInt() ?? 1;
  final raw = (p['approval_status'] ??
          (p['is_active'] == true ? 'approved' : 'pending'))
      .toString()
      .toLowerCase();
  if (raw == 'rejected' || raw == 'not_approved') return 'not_approved';
  if (raw == 'pending') return 'pending';
  if (stock <= 0 || raw == 'out_of_stock') return 'out_of_stock';
  return 'approved';
}

class SubmissionProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final bool isAdmin;
  final void Function(String action) onAdminAction;
  final VoidCallback onToggleStock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SubmissionProductCard({
    super.key,
    required this.product,
    required this.isAdmin,
    required this.onAdminAction,
    required this.onToggleStock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final id = product['id']?.toString() ?? '';
    final title = product['title']?.toString() ?? 'Product';
    final unit = product['unit']?.toString() ?? '1 unit';
    final imageUrl = product['image_url']?.toString();
    final shortId = id.length >= 6 ? id.substring(0, 6) : id;
    final code =
        product['product_code']?.toString() ?? 'AERO-PRD-${shortId.toUpperCase()}';
    final status = resolveSubmissionStatusKey(product);
    final pickupAddress = product['pickup_address']?.toString() ?? 'Default Store';
    final isActive = product['is_active'] ?? (status == 'approved');

    final pricePaise = product['price_paise'] is int
        ? product['price_paise'] as int
        : int.tryParse(product['price_paise']?.toString() ?? '0') ?? 0;
    final priceRs =
        (pricePaise / 100).toStringAsFixed(pricePaise % 100 == 0 ? 0 : 2);

    final (statusColor, statusBadgeText) = switch (status) {
      'approved' => (const Color(0xFF15803D), 'Approved'),
      'not_approved' => (const Color(0xFFB91C1C), 'Not Approved'),
      'out_of_stock' => (const Color(0xFF64748B), 'Out of Stock'),
      _ => (const Color(0xFFB45309), 'Pending'),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 64,
                      height: 64,
                      color: AppColors.background,
                      child: imageUrl != null && imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.shopping_basket_outlined,
                                size: 26,
                                color: AppColors.textMuted,
                              ),
                            )
                          : const Icon(
                              Icons.shopping_basket_outlined,
                              size: 26,
                              color: AppColors.textMuted,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: GoogleFonts.outfit(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              statusBadgeText,
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Rs $priceRs • $unit',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$code • $pickupAddress',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => ProductQrSheet.show(context, product),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'QR Pass',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (isAdmin) ...[
                        if (status == 'pending') ...[
                          _AdminActionChip(
                            label: 'Schedule Pickup',
                            bgColor: const Color(0xFFE0F2FE),
                            textColor: const Color(0xFF0369A1),
                            onTap: () => onAdminAction('schedule_pickup'),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (status == 'scheduled_for_pickup') ...[
                          _AdminActionChip(
                            label: 'Confirm & List Live',
                            bgColor: AppColors.primaryMint,
                            textColor: const Color(0xFF15803D),
                            onTap: () => onAdminAction('list_in_store'),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (status != 'rejected' && status != 'listed') ...[
                          _AdminActionChip(
                            label: 'Reject',
                            bgColor: AppColors.dangerSoft,
                            textColor: const Color(0xFFB91C1C),
                            onTap: () => onAdminAction('reject'),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                      if (status == 'listed')
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(
                            value: isActive,
                            activeThumbColor: AppColors.primary,
                            onChanged: (_) => onToggleStock(),
                          ),
                        ),
                      InkWell(
                        onTap: onEdit,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onDelete,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                            color: Color(0xFFE11D48),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}

class _AdminActionChip extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTap;

  const _AdminActionChip({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
