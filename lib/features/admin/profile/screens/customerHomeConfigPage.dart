import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/products/providers/adminProductProviders.dart';
import 'package:app/features/admin/profile/widgets/home_block_preview.dart';
import 'package:app/features/admin/profile/widgets/home_block_sheets.dart';
import 'package:app/features/customer/home/providers/homeLayoutConfigProvider.dart';

class CustomerHomeConfigPage extends ConsumerWidget {
  const CustomerHomeConfigPage({super.key});

  List<Map<String, dynamic>> _availableProducts(WidgetRef ref) {
    final list = ref.read(adminProductsListProvider);
    if (list.isNotEmpty) {
      return list.whereType<Map<String, dynamic>>().toList();
    }
    return AdminMockData.products;
  }

  List<Map<String, dynamic>> _availableCategories(WidgetRef ref) {
    final list = ref.read(adminCategoriesListProvider);
    if (list.isNotEmpty) {
      return list.whereType<Map<String, dynamic>>().toList();
    }
    return AdminMockData.categories;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(homeLayoutConfigProvider);
    final activeCount = sections.where((s) => s.isVisible).length;
    final allProducts = _availableProducts(ref);
    final allCategories = _availableCategories(ref);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Customer Home',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => showHomeLivePreviewSheet(
              context,
              sections: sections,
              allProducts: allProducts,
              allCategories: allCategories,
            ),
            icon: const Icon(Icons.visibility_outlined, size: 17, color: AppColors.primary),
            label: Text(
              'Preview',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20, color: Color(0xFF64748B)),
            color: Colors.white,
            position: PopupMenuPosition.under,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            onSelected: (val) {
              if (val == 'reset') {
                ref.read(homeLayoutConfigProvider.notifier).resetDefaults();
                AppToast.info(context, 'Restored default home layout');
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                height: 38,
                value: 'reset',
                child: Row(
                  children: [
                    const Icon(Icons.restart_alt_rounded, size: 17, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Text('Reset Default Layout', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddHomeBlockSheet(context, ref, products: allProducts),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Live customer blocks — drag to reorder or toggle ON/OFF.',
                    style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$activeCount/${sections.length} Active',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: sections.length,
              onReorder: (oldIndex, newIndex) {
                ref.read(homeLayoutConfigProvider.notifier).reorder(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final section = sections[index];
                final meta = homeBlockMetaFor(section);

                return Container(
                  key: ValueKey(section.id),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: section.isVisible ? AppColors.border : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(Icons.drag_indicator_rounded, color: AppColors.textMuted, size: 20),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    section.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: section.isVisible ? AppColors.textPrimary : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: meta.color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    meta.tag,
                                    style: GoogleFonts.outfit(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: meta.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Transform.scale(
                            scale: 0.80,
                            child: Switch.adaptive(
                              value: section.isVisible,
                              activeTrackColor: AppColors.primary,
                              onChanged: (_) {
                                ref.read(homeLayoutConfigProvider.notifier).toggleVisibility(section.id);
                              },
                            ),
                          ),
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            position: PopupMenuPosition.under,
                            offset: const Offset(0, 6),
                            constraints: const BoxConstraints(minWidth: 150),
                            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 19),
                            color: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            onSelected: (value) {
                              if (value == 'rename') {
                                showRenameHomeBlockDialog(context, ref, section);
                              } else if (value == 'products') {
                                showEditHomeBlockProductsSheet(
                                  context,
                                  ref,
                                  section: section,
                                  products: allProducts,
                                );
                              } else if (value == 'delete') {
                                ref.read(homeLayoutConfigProvider.notifier).deleteCustomSection(section.id);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                height: 38,
                                value: 'rename',
                                child: Row(
                                  children: [
                                    const Icon(Icons.edit_outlined, size: 17, color: AppColors.primary),
                                    const SizedBox(width: 10),
                                    Text('Rename', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              if (section.isCustom)
                                PopupMenuItem(
                                  height: 38,
                                  value: 'products',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.inventory_2_outlined, size: 17, color: Color(0xFF0284C7)),
                                      const SizedBox(width: 10),
                                      Text('Products', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              if (section.isCustom)
                                PopupMenuItem(
                                  height: 38,
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Delete',
                                        style: GoogleFonts.outfit(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFFEF4444),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: section.isVisible ? 1.0 : 0.42,
                        child: HomeBlockPreview(
                          section: section,
                          allProducts: allProducts,
                          allCategories: allCategories,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
