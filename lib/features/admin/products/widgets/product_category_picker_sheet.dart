import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

/// Reusable category image/color thumbnail used in the category picker bar and sheet.
class ProductCategoryThumb extends StatelessWidget {
  final dynamic category;
  final double size;

  const ProductCategoryThumb({
    super.key,
    required this.category,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final colorHex = category['color_hex']?.toString() ?? category['color']?.toString();
    final catColor = parseHexColor(colorHex, fallback: AppColors.primary);
    final rawImg = (category['image'] ?? category['image_url'] ?? '').toString().trim();
    final imageUrl = (rawImg.isEmpty || rawImg == 'null') ? '' : rawImg;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: catColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: catColor.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isNotEmpty
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.category_rounded,
                color: catColor,
                size: size * 0.5,
              ),
            )
          : Icon(
              Icons.category_rounded,
              color: catColor,
              size: size * 0.5,
            ),
    );
  }
}

/// Fixed-height scrollable category selector sheet with search and image/color thumbnails.
Future<void> showProductCategoryPickerSheet(
  BuildContext context, {
  required List<dynamic> categories,
  required String selectedCategory,
  required ValueChanged<String> onSelected,
}) {
  String catSearch = '';
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (modalCtx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final q = catSearch.trim().toLowerCase();
        final filteredCats = categories.where((c) {
          final name = (c['name'] ?? c['label'] ?? '').toString().toLowerCase();
          return q.isEmpty || name.contains(q);
        }).toList();
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppBottomSheetHandle(),
                const SizedBox(height: 14),
                Text(
                  'Select Category',
                  style: GoogleFonts.quicksand(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, size: 19, color: AppColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          autofocus: true,
                          onChanged: (val) => setSheetState(() => catSearch = val),
                          style: GoogleFonts.outfit(fontSize: 13.5, color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Search categories...',
                            hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 280,
                  child: ListView(
                    children: [
                      if (q.isEmpty || 'all categories'.contains(q))
                        ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.25),
                              ),
                            ),
                            child: const Icon(
                              Icons.grid_view_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            'All Categories',
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              fontWeight: selectedCategory == 'All' ? FontWeight.w700 : FontWeight.w500,
                              color: selectedCategory == 'All' ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                          trailing: selectedCategory == 'All'
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 19)
                              : null,
                          onTap: () {
                            onSelected('All');
                            Navigator.pop(modalCtx);
                          },
                        ),
                      ...filteredCats.map((cat) {
                        final name = (cat['name'] ?? cat['label'] ?? '').toString();
                        final isSelected = selectedCategory == name;
                        return ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          leading: ProductCategoryThumb(category: cat, size: 36),
                          title: Text(
                            name,
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 19)
                              : null,
                          onTap: () {
                            onSelected(name);
                            Navigator.pop(modalCtx);
                          },
                        );
                      }),
                      if (filteredCats.isEmpty && !'all categories'.contains(q))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              'No matching categories',
                              style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
