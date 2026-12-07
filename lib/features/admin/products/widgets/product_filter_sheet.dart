import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

/// Filter modal bottom sheet for products (category, stock availability, visibility status).
Future<void> showProductFilterSheet(
  BuildContext context, {
  required List<dynamic> categories,
  required String selectedCategory,
  required String selectedStockStatus,
  required String selectedStatus,
  required void Function(String category, String stockStatus, String status) onApply,
}) {
  String tempCategory = selectedCategory;
  String tempStock = selectedStockStatus;
  String tempStatus = selectedStatus;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalCtx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        dynamic matchingCat;
        for (final c in categories) {
          if ((c['name'] ?? c['label'] ?? '').toString().toLowerCase() == tempCategory.toLowerCase()) {
            matchingCat = c;
            break;
          }
        }
        final safeCategoryValue = matchingCat != null
            ? (matchingCat['name'] ?? matchingCat['label'] ?? '').toString()
            : 'All';

        final seenCatNames = <String>{'All'};
        final List<DropdownMenuItem<String>> categoryItems = [
          DropdownMenuItem<String>(
            value: 'All',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.grid_view_rounded, size: 15, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  'All Categories',
                  style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ];

        for (final c in categories) {
          final name = (c['name'] ?? c['label'] ?? '').toString().trim();
          if (name.isEmpty || seenCatNames.contains(name)) continue;
          seenCatNames.add(name);

          final colorHex = c['color_hex']?.toString() ?? c['color']?.toString();
          final dotColor = parseHexColor(colorHex, fallback: AppColors.primary);

          categoryItems.add(
            DropdownMenuItem<String>(
              value: name,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black12, width: 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppBottomSheetHandle(margin: EdgeInsets.only(bottom: 16)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.tune_rounded, size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Filter Products',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        setSheetState(() {
                          tempCategory = 'All';
                          tempStock = 'All';
                          tempStatus = 'All';
                        });
                      },
                      child: Text(
                        'Reset All',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1),
                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Category',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF334155),
                      ),
                    ),
                    if (tempCategory != 'All')
                      InkWell(
                        onTap: () => setSheetState(() => tempCategory = 'All'),
                        child: Text(
                          'Reset',
                          style: GoogleFonts.outfit(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.background,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      menuMaxHeight: 350,
                      value: safeCategoryValue,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                      items: categoryItems,
                      onChanged: (val) {
                        if (val != null) setSheetState(() => tempCategory = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  'Stock Availability',
                  style: GoogleFonts.outfit(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterModalChip(
                      label: 'All Stock',
                      isSelected: tempStock == 'All',
                      onTap: () => setSheetState(() => tempStock = 'All'),
                    ),
                    _FilterModalChip(
                      label: 'In Stock Only',
                      isSelected: tempStock == 'In Stock',
                      onTap: () => setSheetState(() => tempStock = 'In Stock'),
                    ),
                    _FilterModalChip(
                      label: 'Out of Stock',
                      isSelected: tempStock == 'Out of Stock',
                      onTap: () => setSheetState(() => tempStock = 'Out of Stock'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                Text(
                  'Visibility Status',
                  style: GoogleFonts.outfit(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterModalChip(
                      label: 'All Status',
                      isSelected: tempStatus == 'All',
                      onTap: () => setSheetState(() => tempStatus = 'All'),
                    ),
                    _FilterModalChip(
                      label: 'Active in Catalog',
                      isSelected: tempStatus == 'Active',
                      onTap: () => setSheetState(() => tempStatus = 'Active'),
                    ),
                    _FilterModalChip(
                      label: 'Hidden / Inactive',
                      isSelected: tempStatus == 'Hidden',
                      onTap: () => setSheetState(() => tempStatus = 'Hidden'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.pop(modalCtx),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        onPressed: () {
                          onApply(tempCategory, tempStock, tempStatus);
                          Navigator.pop(modalCtx);
                        },
                        child: Text(
                          'Apply Filters',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _FilterModalChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterModalChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.divider,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
