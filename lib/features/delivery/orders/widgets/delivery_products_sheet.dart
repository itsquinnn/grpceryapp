import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

/// Bottom sheet listing order products so the rider can jump to a specific drop-off location.
Future<void> showDeliveryProductsSheet(
  BuildContext context, {
  required List<dynamic> productItems,
  required int itemCount,
  required Map<String, dynamic> order,
  required String customerName,
  required LatLng destinationLocation,
  required String? selectedProductName,
  required void Function(String productName, LatLng targetLocation) onSelect,
  required VoidCallback onReset,
}) {
  return showModalBottomSheet<void>(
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
              const AppBottomSheetHandle(),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    itemCount > 0
                        ? 'Order Products ($itemCount)'
                        : 'Order Products',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (selectedProductName != null)
                    TextButton(
                      onPressed: () {
                        onReset();
                        Navigator.pop(sheetContext);
                      },
                      child: Text(
                        'Reset',
                        style: GoogleFonts.outfit(
                          color: AppColors.success,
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
                    separatorBuilder: (_, __) =>
                        const Divider(height: 12, color: AppColors.border),
                    itemBuilder: (_, index) {
                      final item = productItems[index];
                      final map = item is Map ? item : <String, dynamic>{};
                      final itemName = (map['name'] ??
                              map['product_name'] ??
                              map['title'] ??
                              item.toString())
                          .toString();
                      final qty = map['quantity'] ?? map['qty'] ?? 1;
                      final imageUrl =
                          (map['image_url'] ?? map['image'] ?? map['thumbnail'])
                              ?.toString();
                      final itemLat = map['latitude'] ?? map['lat'];
                      final itemLng = map['longitude'] ?? map['lng'];
                      final itemCustomer =
                          (map['customer_name'] ?? customerName).toString();
                      final LatLng itemLoc =
                          (itemLat is num && itemLng is num)
                              ? LatLng(itemLat.toDouble(), itemLng.toDouble())
                              : destinationLocation;

                      return _ProductSheetRow(
                        title: '${qty}x $itemName',
                        customerName: itemCustomer,
                        imageUrl: imageUrl,
                        isSelected: selectedProductName == itemName,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          onSelect(itemName, itemLoc);
                        },
                      );
                    },
                  ),
                )
              else
                _ProductSheetRow(
                  title: itemCount > 0
                      ? '$itemCount items • ${order['store'] ?? 'Dovan Supermarket'}'
                      : 'Order Products',
                  customerName: customerName,
                  imageUrl:
                      (order['image_url'] ?? order['product_image'])?.toString(),
                  isSelected: selectedProductName ==
                      (itemCount > 0 ? '$itemCount Order Items' : 'Order Items'),
                  onTap: () {
                    final fallbackTitle =
                        itemCount > 0 ? '$itemCount Order Items' : 'Order Items';
                    Navigator.pop(sheetContext);
                    onSelect(fallbackTitle, destinationLocation);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _ProductSheetRow extends StatelessWidget {
  final String title;
  final String customerName;
  final String? imageUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProductSheetRow({
    required this.title,
    required this.customerName,
    required this.imageUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: (imageUrl != null && imageUrl!.isNotEmpty)
                  ? Image.network(
                      imageUrl!,
                      width: 44,
                      height: 44,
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
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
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
                color: isSelected ? AppColors.primaryMint : AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isSelected ? 'Selected' : 'Change',
                style: GoogleFonts.outfit(
                  color: isSelected ? AppColors.success : Colors.white,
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

  Widget _thumbFallback() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primaryMint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: AppColors.primary,
        size: 22,
      ),
    );
  }
}
