import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/core/widgets/skeletonImage.dart';

class HomeDealProductPickerSheet extends StatefulWidget {
  final List<dynamic> allProducts;
  final List<String> initialSelected;
  final ValueChanged<List<String>> onSave;

  const HomeDealProductPickerSheet({
    super.key,
    required this.allProducts,
    required this.initialSelected,
    required this.onSave,
  });

  @override
  State<HomeDealProductPickerSheet> createState() => _HomeDealProductPickerSheetState();
}

class _HomeDealProductPickerSheetState extends State<HomeDealProductPickerSheet> {
  late final List<String> _tempSelected;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchFilter = '';

  @override
  void initState() {
    super.initState();
    _tempSelected = List<String>.from(widget.initialSelected);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.allProducts.where((p) {
      final title = (p['title'] ?? p['name'] ?? '').toString().toLowerCase();
      return title.contains(_searchFilter.toLowerCase());
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          const AppBottomSheetHandle(margin: EdgeInsets.only(top: 12, bottom: 8)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Bound Products',
                  style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '${_tempSelected.length} selected',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF185B3A),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: AppSearchBar(
              controller: _searchCtrl,
              hintText: 'Search products...',
              query: _searchFilter,
              onChanged: (val) => setState(() => _searchFilter = val),
              onClear: () {
                _searchCtrl.clear();
                setState(() => _searchFilter = '');
              },
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, i) {
                final p = filtered[i];
                final id = p['id'].toString();
                final title = (p['title'] ?? p['name'] ?? 'Product').toString();
                final price = p['price'] ??
                    (p['price_paise'] != null ? (p['price_paise'] / 100).toStringAsFixed(0) : '0');
                final image = (p['image_url'] ?? p['image'] ?? '').toString();
                final isSelected = _tempSelected.contains(id);

                return CheckboxListTile(
                  value: isSelected,
                  activeColor: const Color(0xFF185B3A),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  secondary: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: SkeletonImage(imageUrl: image, fit: BoxFit.cover),
                    ),
                  ),
                  title: Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  subtitle: Text(
                    '₹$price  •  ${p['unit'] ?? '1 pc'}',
                    style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                  ),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _tempSelected.add(id);
                      } else {
                        _tempSelected.remove(id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185B3A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  widget.onSave(_tempSelected);
                  Navigator.pop(context);
                },
                child: Text(
                  'Done (${_tempSelected.length} Products)',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
