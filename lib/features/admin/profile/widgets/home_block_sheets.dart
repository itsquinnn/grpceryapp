import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/profile/widgets/home_block_preview.dart';
import 'package:app/features/customer/home/providers/homeLayoutConfigProvider.dart';

/// Shows a full Customer Home live preview modal bottom sheet.
void showHomeLivePreviewSheet(
  BuildContext context, {
  required List<HomeSectionConfig> sections,
  required List<Map<String, dynamic>> allProducts,
  required List<Map<String, dynamic>> allCategories,
}) {
  final visibleSections = sections.where((s) => s.isVisible).toList();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (modalCtx) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(modalCtx).size.height * 0.86),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const AppBottomSheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
              child: Row(
                children: [
                  const Icon(Icons.phone_iphone_rounded, size: 19, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Customer Home Preview',
                      style: GoogleFonts.quicksand(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(modalCtx),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: visibleSections.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'All sections are hidden.\nEnable at least one block to display.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: visibleSections.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (_, i) {
                        final s = visibleSections[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.id != 'banners' && s.id != 'offers_banner') ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    s.title,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'See more',
                                    style: GoogleFonts.outfit(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            HomeBlockPreview(
                              section: s,
                              allProducts: allProducts,
                              allCategories: allCategories,
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Shows the Add Home Block sheet with quick templates and product checklist.
void showAddHomeBlockSheet(
  BuildContext context,
  WidgetRef ref, {
  required List<Map<String, dynamic>> products,
}) {
  final titleCtrl = TextEditingController();
  final subtitleCtrl = TextEditingController();
  final selectedIds = <String>{};
  const templates = [
    {'title': 'Weekend Specials', 'subtitle': 'Handpicked weekend deals'},
    {'title': 'Fresh Arrivals', 'subtitle': 'Newly added farm fresh items'},
    {'title': 'Combo Savers', 'subtitle': 'Value packs for families'},
  ];

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (modalCtx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.86),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppBottomSheetHandle(),
                  const SizedBox(height: 14),
                  Text(
                    'Add Home Block',
                    style: GoogleFonts.quicksand(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pick a quick template or create a custom product block.',
                    style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 30,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: templates.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () {
                          titleCtrl.text = templates[i]['title']!;
                          subtitleCtrl.text = templates[i]['subtitle']!;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '+ ${templates[i]['title']}',
                            style: GoogleFonts.outfit(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    style: GoogleFonts.outfit(fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Block Title *',
                      hintText: 'e.g. Weekend Specials, Fresh Arrivals',
                      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: subtitleCtrl,
                    style: GoogleFonts.outfit(fontSize: 13.5),
                    decoration: InputDecoration(
                      labelText: 'Subtitle (optional)',
                      hintText: 'Short description for admin reference',
                      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Select Products (${selectedIds.length} selected)',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: _ProductChecklist(
                      products: products,
                      selectedIds: selectedIds,
                      onChanged: () => setSheetState(() {}),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) {
                          AppToast.warning(context, 'Please enter a block title');
                          return;
                        }
                        ref.read(homeLayoutConfigProvider.notifier).addCustomSection(
                              title: title,
                              subtitle: subtitleCtrl.text.trim(),
                              productIds: selectedIds.toList(),
                            );
                        Navigator.pop(modalCtx);
                        AppToast.success(context, 'Added "$title" block');
                      },
                      child: Text(
                        'Insert Block',
                        style: GoogleFonts.outfit(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Shows the Rename Block alert dialog.
void showRenameHomeBlockDialog(
  BuildContext context,
  WidgetRef ref,
  HomeSectionConfig section,
) {
  final ctrl = TextEditingController(text: section.title);
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Rename Block', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        style: GoogleFonts.outfit(fontSize: 14),
        decoration: InputDecoration(
          labelText: 'Block Title',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () {
            ref.read(homeLayoutConfigProvider.notifier).updateTitle(section.id, ctrl.text);
            Navigator.pop(ctx);
          },
          child: Text('Save', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

/// Shows the Edit Products sheet for a custom home block.
void showEditHomeBlockProductsSheet(
  BuildContext context,
  WidgetRef ref, {
  required HomeSectionConfig section,
  required List<Map<String, dynamic>> products,
}) {
  final selectedIds = <String>{...section.productIds};

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (modalCtx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.78),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppBottomSheetHandle(),
                  const SizedBox(height: 14),
                  Text(
                    'Products in "${section.title}"',
                    style: GoogleFonts.quicksand(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: _ProductChecklist(
                      products: products,
                      selectedIds: selectedIds,
                      onChanged: () => setSheetState(() {}),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ref
                            .read(homeLayoutConfigProvider.notifier)
                            .updateSectionProducts(section.id, selectedIds.toList());
                        Navigator.pop(modalCtx);
                        AppToast.success(context, 'Updated block products');
                      },
                      child: Text(
                        'Save Products',
                        style: GoogleFonts.outfit(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _ProductChecklist extends StatelessWidget {
  final List<Map<String, dynamic>> products;
  final Set<String> selectedIds;
  final VoidCallback onChanged;

  const _ProductChecklist({
    required this.products,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final p = products[i];
        final id = (p['id'] ?? '').toString();
        final title = (p['title'] ?? p['name'] ?? 'Product').toString();
        final image = (p['image_url'] ?? '').toString();
        final isSelected = selectedIds.contains(id);

        return CheckboxListTile(
          dense: true,
          value: isSelected,
          activeColor: AppColors.primary,
          contentPadding: const EdgeInsets.symmetric(horizontal: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          secondary: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 38,
              height: 38,
              child: SkeletonImage(imageUrl: image, fit: BoxFit.cover),
            ),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          onChanged: (checked) {
            if (checked == true) {
              selectedIds.add(id);
            } else {
              selectedIds.remove(id);
            }
            onChanged();
          },
        );
      },
    );
  }
}
