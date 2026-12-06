import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/widgets/favoriteButton.dart';
import 'package:app/features/customer/home/screens/productDetailPage.dart';

class FavoriteProductCard extends ConsumerWidget {
  final Map<String, dynamic> item;
  final VoidCallback onReturned;

  const FavoriteProductCard({
    super.key,
    required this.item,
    required this.onReturned,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = (item['title'] ?? item['name'] ?? '').toString();
    final imageUrl = (item['image_url'] ?? item['image'] ?? '').toString();
    final id = item['id']?.toString() ?? '';
    final pricePaise = (item['price_paise'] as num?)?.toInt() ?? 0;
    final originalPricePaise = (item['original_price_paise'] as num?)?.toInt() ?? pricePaise;
    final unit = item['unit']?.toString() ?? '';

    final price = 'Rs. ${(pricePaise / 100).toStringAsFixed(2)}';
    final originalPrice = 'Rs. ${(originalPricePaise / 100).toStringAsFixed(2)}';
    final discount = originalPricePaise > pricePaise
        ? ((originalPricePaise - pricePaise) / originalPricePaise * 100).round()
        : 0;

    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(
              id: id,
              image: imageUrl,
              title: title,
              price: price,
              unit: unit,
              originalPrice: originalPrice,
            ),
          ),
        );
        onReturned();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl.isNotEmpty
                        ? SkeletonImage(imageUrl: imageUrl)
                        : Container(color: Colors.grey.shade100),
                    if (discount > 0)
                      Positioned(
                        top: 5,
                        left: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE57373),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '-$discount%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.25,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      unit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        price,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF42A769),
                        ),
                      ),
                      if (discount > 0) ...[
                        const SizedBox(width: 6),
                        Text(
                          originalPrice,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FavoriteButton(productId: id, padding: 4),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    ref.read(cartStateProvider).addToCart(context, id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF42A769), width: 1.5),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Color(0xFF42A769),
                      size: 17,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
