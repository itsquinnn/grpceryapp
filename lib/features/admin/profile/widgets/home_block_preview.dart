import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/customer/home/providers/homeLayoutConfigProvider.dart';

class HomeBlockVisualMeta {
  final String tag;
  final IconData icon;
  final Color color;

  const HomeBlockVisualMeta({
    required this.tag,
    required this.icon,
    required this.color,
  });
}

HomeBlockVisualMeta homeBlockMetaFor(HomeSectionConfig section) {
  switch (section.id) {
    case 'banners':
      return const HomeBlockVisualMeta(
        tag: 'SLIDER',
        icon: Icons.view_carousel_outlined,
        color: Color(0xFFEA580C),
      );
    case 'categories':
      return const HomeBlockVisualMeta(
        tag: 'CATEGORIES',
        icon: Icons.grid_view_rounded,
        color: AppColors.success,
      );
    case 'offers_banner':
      return const HomeBlockVisualMeta(
        tag: 'CALLOUT',
        icon: Icons.local_offer_outlined,
        color: Color(0xFF7C3AED),
      );
    default:
      return HomeBlockVisualMeta(
        tag: section.isCustom ? 'CUSTOM' : 'PRODUCTS',
        icon: Icons.shopping_bag_outlined,
        color: section.isCustom ? const Color(0xFF0284C7) : AppColors.primary,
      );
  }
}

/// Live Customer Home UI preview rendered inside each customizer block and the Preview sheet.
class HomeBlockPreview extends StatelessWidget {
  final HomeSectionConfig section;
  final List<Map<String, dynamic>> allProducts;
  final List<Map<String, dynamic>> allCategories;

  const HomeBlockPreview({
    super.key,
    required this.section,
    required this.allProducts,
    required this.allCategories,
  });

  List<Map<String, dynamic>> _productsForSection() {
    if (section.isCustom) {
      if (section.productIds.isEmpty) return allProducts;
      return allProducts
          .where((p) => section.productIds.contains((p['id'] ?? '').toString()))
          .toList();
    }
    switch (section.id) {
      case 'todays_choice':
        final list = allProducts.where((p) => p['is_todays_choice'] == true).toList();
        return list.isNotEmpty ? list : allProducts.take(4).toList();
      case 'special_deal':
        final list = allProducts
            .where((p) =>
                p['is_special_deal'] == true ||
                (p['original_price_paise'] != null &&
                    (p['original_price_paise'] as int) > (p['price_paise'] as int? ?? 0)))
            .toList();
        return list.isNotEmpty ? list : allProducts.take(4).toList();
      case 'popular_items':
        final list = allProducts.where((p) => p['is_popular'] == true).toList();
        return list.isNotEmpty ? list : allProducts.take(4).toList();
      default:
        return allProducts;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (section.id == 'banners') return _buildBannersPreview();
    if (section.id == 'categories') return _buildCategoriesPreview();
    if (section.id == 'offers_banner') return _buildOffersBannerPreview();
    return _buildProductsPreview();
  }

  Widget _buildBannersPreview() {
    final deals = AdminMockData.homeDeals;
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: deals.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = deals[i];
          final bg = parseHexColor(d['bg_color']?.toString(), fallback: AppColors.primary);
          final title = (d['title'] ?? '').toString();
          final subtitle = (d['subtitle'] ?? '').toString();
          final image = (d['image_url'] ?? '').toString();

          return Container(
            width: 215,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 50,
                    height: 56,
                    child: SkeletonImage(imageUrl: image, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoriesPreview() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: allCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c = allCategories[i];
          final name = (c['label'] ?? c['name'] ?? '').toString();
          final img = (c['image_url'] ?? c['image'] ?? '').toString();
          final tint = parseHexColor(
            c['color_hex']?.toString() ?? c['color']?.toString(),
            fallback: AppColors.primary,
          );

          return SizedBox(
            width: 66,
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tint.withValues(alpha: 0.25)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SkeletonImage(imageUrl: img, fit: BoxFit.cover),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOffersBannerPreview() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE8F6EF), Color(0xFFF4FAF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBCE3D1)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.percent_rounded, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Exclusive Offers & Promo Codes',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Customer promo banner shown on Home',
                  style: GoogleFonts.outfit(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsPreview() {
    final sectionProducts = _productsForSection();
    if (sectionProducts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Text(
            'No products selected in this block',
            style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ),
      );
    }

    return SizedBox(
      height: 106,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sectionProducts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final p = sectionProducts[i];
          final title = (p['title'] ?? p['name'] ?? 'Product').toString();
          final image = (p['image_url'] ?? '').toString();
          final pricePaise = p['price_paise'] as int? ?? 0;
          final price = (pricePaise / 100).round();

          return Container(
            width: 92,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: SkeletonImage(imageUrl: image, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '₹$price',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
