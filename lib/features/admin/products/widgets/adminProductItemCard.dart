import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/skeletonImage.dart';

class AdminProductItemCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final VoidCallback onQuickToggleActive;

  const AdminProductItemCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onQuickToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final title = (product['title'] ?? 'Product').toString();
    final image = (product['image_url'] ?? '').toString();
    final unit = (product['unit'] ?? '1 kg').toString();
    final pricePaise = product['price_paise'] as int? ?? 0;
    final origPricePaise = product['original_price_paise'] as int? ?? 0;
    final priceVal = (pricePaise / 100).round();
    final origVal = (origPricePaise / 100).round();
    final stock = product['stock_quantity'] as int? ?? 0;
    final orderedCount = int.tryParse(
          (product['orders_count'] ?? product['ordered_count'] ?? product['total_orders'] ?? 0).toString(),
        ) ??
        0;
    final isActive = product['is_active'] != false;
    final catName = product['category_name']?.toString() ?? '';

    int? discountPercent;
    if (origVal > priceVal && origVal > 0) {
      discountPercent = (((origVal - priceVal) / origVal) * 100).round();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? AppColors.border : AppColors.divider,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 74,
                        height: 74,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SkeletonImage(imageUrl: image, fit: BoxFit.cover),
                            if (!isActive)
                              Container(
                                color: Colors.black.withValues(alpha: 0.40),
                                child: Center(
                                  child: Text(
                                    'Hidden',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: GoogleFonts.outfit(
                                    fontSize: 15,
                                    height: 1.2,
                                    fontWeight: FontWeight.w700,
                                    color: isActive ? AppColors.textPrimary : AppColors.textMuted,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: onQuickToggleActive,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isActive ? AppColors.primaryMint : AppColors.divider,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isActive ? AppColors.success : AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isActive ? 'Active' : 'Hidden',
                                        style: GoogleFonts.outfit(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: isActive ? AppColors.success : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Text(
                                '₹$priceVal',
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              if (origVal > priceVal) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '₹$origVal',
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                              if (discountPercent != null && discountPercent > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryMint,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '$discountPercent% OFF',
                                    style: GoogleFonts.outfit(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '• $unit',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
                                ),
                              ),
                            ],
                          ),
                          if (catName.isNotEmpty ||
                              product['is_special_deal'] == true ||
                              product['is_todays_choice'] == true ||
                              product['is_popular'] == true) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 5,
                              runSpacing: 4,
                              children: [
                                if (catName.isNotEmpty)
                                  _tagPill(catName, AppColors.divider, AppColors.textSecondary, 10),
                                if (product['is_special_deal'] == true)
                                  _tagPill('Deal', AppColors.warningSoft, AppColors.warning, 9.5),
                                if (product['is_todays_choice'] == true)
                                  _tagPill("Today's Choice", const Color(0xFFE0E7FF), const Color(0xFF4338CA), 9.5),
                                if (product['is_popular'] == true)
                                  _tagPill('Popular', const Color(0xFFFCE7F3), const Color(0xFFBE185D), 9.5),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, thickness: 0.8, color: AppColors.divider),
                const SizedBox(height: 8),

                // Ordered & Remaining Stock Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 5),
                          Text(
                            'Ordered: $orderedCount',
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: stock <= 0 ? AppColors.dangerSoft : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 13,
                            color: stock <= 0 ? AppColors.danger : AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            stock <= 0 ? 'OUT OF STOCK' : 'Remaining: $stock',
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: stock <= 0 ? AppColors.danger : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textMuted,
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

  Widget _tagPill(String label, Color bg, Color fg, double fontSize) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}
