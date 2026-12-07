import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/home/screens/productDetailPage.dart';
import 'package:app/features/customer/widgets/favoriteButton.dart';

int parseCampaignPriceVal(dynamic raw) {
  if (raw == null) return 0;
  if (raw is int) {
    return raw > 1000 ? (raw / 100).round() : raw;
  }
  final cleaned = raw.toString().replaceAll(RegExp(r'[^0-9]'), '');
  final val = int.tryParse(cleaned) ?? 0;
  return val > 1000 ? (val / 100).round() : val;
}

class CampaignProductCard extends ConsumerWidget {
  final dynamic product;
  final String defaultDiscount;

  const CampaignProductCard({
    super.key,
    required this.product,
    required this.defaultDiscount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = product['id'];
    final image = product['image'] as String? ?? product['image_url'] as String? ?? '';
    final title = product['title'] as String? ?? product['name'] as String? ?? 'Product';
    final unit = product['unit'] as String? ?? '1 kg';
    final rating = product['avg_rating'] ?? product['rating'] ?? 4.8;

    final priceVal = parseCampaignPriceVal(product['price'] ?? product['price_paise']);
    final priceStr = '₹$priceVal';

    int origVal = parseCampaignPriceVal(
      product['original_price'] ?? product['original_price_paise'],
    );
    if (origVal <= priceVal && priceVal > 0) {
      final double discountDbl = double.tryParse(defaultDiscount) ?? 25;
      origVal = (priceVal * (1 + (discountDbl / 100))).round();
    }
    final origStr = origVal > priceVal ? '₹$origVal' : '';

    int discountPct = 0;
    if (origVal > priceVal && origVal > 0) {
      discountPct = (((origVal - priceVal) / origVal) * 100).round();
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(
              id: id,
              image: image,
              title: title,
              price: priceStr,
              unit: unit,
              originalPrice: origStr,
              description: product['description']?.toString(),
              rating: rating,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: SkeletonImage(imageUrl: image, fit: BoxFit.cover),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 34,
                        child: Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                          const SizedBox(width: 2),
                          Text(
                            rating.toString(),
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '•  $unit',
                            style: GoogleFonts.outfit(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            priceStr,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 5),
                          if (origStr.isNotEmpty)
                            Text(
                              origStr,
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(cartStateProvider).addToCart(context, id);
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF277E53)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          'Add to Cart',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (discountPct > 0)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE11D48).withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    '$discountPct% OFF',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: FavoriteButton(
                productId: id,
                iconSize: 16,
                padding: 6,
                hasShadow: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
