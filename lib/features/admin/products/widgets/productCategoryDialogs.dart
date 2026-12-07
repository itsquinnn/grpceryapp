import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/services/cacheService.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/products/providers/adminProductProviders.dart';
import 'package:app/features/admin/products/widgets/productColorPicker.dart';
import 'package:app/features/admin/products/widgets/productNormalizers.dart';

/// Self-contained Add/Edit Category bottom sheet widget.
class AddCategoryDialog extends ConsumerStatefulWidget {
  final List<dynamic> categories;
  final Map<String, dynamic>? initialCategory;
  final VoidCallback onCategoryCreated;

  const AddCategoryDialog({
    super.key,
    required this.categories,
    this.initialCategory,
    required this.onCategoryCreated,
  });

  @override
  ConsumerState<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends ConsumerState<AddCategoryDialog> {
  static const _presetColors = [
    {'name': 'Emerald', 'hex': '#185B3A'},
    {'name': 'Forest', 'hex': '#10B981'},
    {'name': 'Blue', 'hex': '#3B82F6'},
    {'name': 'Amber', 'hex': '#F59E0B'},
    {'name': 'Rose', 'hex': '#EF4444'},
    {'name': 'Purple', 'hex': '#8B5CF6'},
  ];

  final nameCtrl = TextEditingController();
  final imageCtrl = TextEditingController();

  AddCategoryUiState get _uiState => ref.watch(addCategoryUiProvider);
  Uint8List? get pickedImageBytes => _uiState.pickedImageBytes;
  String? get pickedImageName => _uiState.pickedImageName;
  String? get selectedColor => _uiState.selectedColor;
  bool get isSaving => _uiState.isSaving;
  bool get _isEdit => widget.initialCategory != null;

  @override
  void initState() {
    super.initState();
    final cat = widget.initialCategory;
    if (cat != null) {
      nameCtrl.text = (cat['label'] ?? cat['name'] ?? '').toString();
      final img = (cat['image'] ?? cat['image_url'] ?? '').toString().trim();
      if (img.isNotEmpty && img != 'null' && !img.contains('unsplash.com')) {
        imageCtrl.text = img;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(addCategoryUiProvider.notifier);
      notifier.reset();
      if (cat != null) {
        final colorHex = (cat['color_hex'] ?? cat['color'] ?? '').toString().trim();
        if (colorHex.isNotEmpty && colorHex != 'null') {
          notifier.setColor(colorHex);
        }
      }
    });
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    imageCtrl.dispose();
    super.dispose();
  }

  void _openRgbPicker({String? initialHex}) {
    showDialog(
      context: context,
      builder: (_) => RgbColorPickerDialog(
        initialHex: initialHex,
        onSelected: (newHex) {
          ref.read(addCategoryUiProvider.notifier).setColor(newHex);
        },
      ),
    );
  }

  Future<void> _uploadImage() async {
    if (pickedImageBytes == null) return;
    try {
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/categories/upload');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(ref.read(authRepositoryProvider).multipartAuthHeaders);
      request.fields['type'] = 'category';
      request.fields['name'] = nameCtrl.text.trim();
      request.files.add(buildImageMultipartFile(pickedImageBytes!, pickedImageName ?? 'category.jpg'));
      final streamedRes = await request.send();
      final res = await http.Response.fromStream(streamedRes);
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        final uploadedUrl = data['image_url'] ?? data['url'] ?? data['data']?['url'];
        if (uploadedUrl != null) {
          imageCtrl.text = uploadedUrl.toString();
          ref.read(addCategoryUiProvider.notifier).setImage(bytes: null, name: null);
          return;
        }
      }
      String errTxt = 'Upload failed (${res.statusCode})';
      try {
        final d = jsonDecode(res.body);
        errTxt = d['error'] ?? d['message'] ?? errTxt;
      } catch (_) {}
      if (res.statusCode == 401) {
        errTxt = 'Session expired. Please log in again.';
      }
      if (mounted) AppToast.error(context, errTxt);
    } catch (e) {
      debugPrint('Error uploading category image: $e');
      if (mounted) AppToast.error(context, 'Failed to upload category image: $e');
    }
  }

  Future<void> _saveCategory() async {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      AppToast.warning(context, 'Please enter category name');
      return;
    }
    if (pickedImageBytes == null && imageCtrl.text.trim().isEmpty) {
      AppToast.warning(context, 'Please select or upload a category image');
      return;
    }

    ref.read(addCategoryUiProvider.notifier).setSaving(true);
    try {
      String? finalImageUrl;

      if (pickedImageBytes != null) {
        await _uploadImage();
        finalImageUrl = imageCtrl.text.trim().isNotEmpty ? imageCtrl.text.trim() : null;
      } else if (imageCtrl.text.trim().isNotEmpty) {
        finalImageUrl = imageCtrl.text.trim();
      }

      if (pickedImageBytes != null && (finalImageUrl == null || finalImageUrl.isEmpty)) {
        if (mounted) {
          AppToast.error(context, 'Failed to upload category image. Please try again.');
        }
        return;
      }

      final payload = {
        if (_isEdit) 'id': widget.initialCategory!['id'],
        'name': name,
        'label': name,
        'color_hex': selectedColor,
        'color': selectedColor,
        'image_url': finalImageUrl,
        'image': finalImageUrl,
      };
      final headers = {
        ...ref.read(authRepositoryProvider).authHeaders,
        'Content-Type': 'application/json',
      };
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/categories');
      final res = _isEdit
          ? await http.patch(uri, headers: headers, body: jsonEncode(payload))
          : await http.post(uri, headers: headers, body: jsonEncode(payload));

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) Navigator.pop(context);
        widget.onCategoryCreated();

        try {
          final currentCache = List<dynamic>.from(CacheService.get<List>('categories') ?? []);
          final dynamic resJson = jsonDecode(res.body);
          final savedCat = resJson is Map ? (resJson['data'] ?? resJson['category'] ?? payload) : payload;
          if (_isEdit) {
            final idx = currentCache.indexWhere((c) => c['id'] == widget.initialCategory!['id']);
            if (idx != -1) currentCache[idx] = savedCat;
            CacheService.set('categories', currentCache);
          } else {
            CacheService.set('categories', [...currentCache, savedCat]);
          }
        } catch (_) {}

        if (mounted) {
          AppToast.success(context, _isEdit ? 'Category updated successfully!' : 'Category created successfully!');
        }
      } else {
        String errorMsg = _isEdit ? 'Failed to update category' : 'Failed to create category';
        try {
          final errData = jsonDecode(res.body);
          errorMsg = errData['error'] ?? errData['message'] ?? errorMsg;
        } catch (_) {}

        if (errorMsg.contains('categories_slug_key') ||
            errorMsg.contains('duplicate key') ||
            errorMsg.contains('unique constraint')) {
          errorMsg = 'A category named "$name" already exists. Please use a different name.';
        }

        if (mounted) AppToast.error(context, errorMsg);
      }
    } catch (e) {
      debugPrint('Error creating category: $e');
      if (mounted) AppToast.error(context, 'Error creating category: $e');
    } finally {
      if (mounted) ref.read(addCategoryUiProvider.notifier).setSaving(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 12,
      ),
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
                Text(
                  _isEdit ? 'Edit Category' : 'New Category',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Text(
              'Category Name *',
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF334155)),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: nameCtrl,
              style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'e.g. Spices & Masalas',
                hintStyle: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 14),

            Text(
              'Category Image',
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF334155)),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: imageCtrl,
                    onChanged: (_) => ref.read(addCategoryUiProvider.notifier).setImage(bytes: null, name: null),
                    style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Image URL or pick from device...',
                      hintStyle: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                          if (picked != null) {
                            final bytes = await picked.readAsBytes();
                            ref.read(addCategoryUiProvider.notifier).setImage(bytes: bytes, name: picked.name);
                            imageCtrl.text = picked.name;
                          }
                        },
                  icon: const Icon(Icons.upload_file_rounded, size: 16, color: Colors.white),
                  label: Text(
                    'Upload',
                    style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            if (pickedImageBytes != null || imageCtrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: pickedImageBytes != null
                          ? Image.memory(pickedImageBytes!, fit: BoxFit.cover)
                          : SkeletonImage(imageUrl: imageCtrl.text.trim(), fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(addCategoryUiProvider.notifier).setImage(bytes: null, name: null);
                        imageCtrl.clear();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Theme Color',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF334155)),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _openRgbPicker(initialHex: selectedColor),
                  icon: const Icon(Icons.colorize_rounded, size: 14, color: AppColors.primary),
                  label: Text(
                    'RGB Picker',
                    style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => ref.read(addCategoryUiProvider.notifier).setColor(null),
                  child: Tooltip(
                    message: 'No Color (Null)',
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedColor == null ? AppColors.textPrimary : const Color(0xFFCBD5E1),
                          width: selectedColor == null ? 2.5 : 1.5,
                        ),
                        boxShadow: selectedColor == null
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2))]
                            : null,
                      ),
                      child: Center(
                        child: selectedColor == null
                            ? const Icon(Icons.check, size: 18, color: AppColors.textPrimary)
                            : const Icon(Icons.block_rounded, size: 16, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ),
                ..._presetColors.map((col) {
                  final hex = col['hex']!;
                  final isSel = selectedColor != null && selectedColor!.toUpperCase() == hex.toUpperCase();
                  final c = parseHexColor(hex);
                  return GestureDetector(
                    onTap: () => ref.read(addCategoryUiProvider.notifier).setColor(hex),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSel ? Colors.black87 : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: isSel
                            ? [BoxShadow(color: c.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))]
                            : null,
                      ),
                      child: isSel ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                    ),
                  );
                }),
                if (selectedColor != null &&
                    !_presetColors.any((col) => col['hex']!.toUpperCase() == selectedColor!.toUpperCase()))
                  Builder(
                    builder: (_) {
                      final c = parseHexColor(selectedColor);
                      return Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black87, width: 2.5),
                          boxShadow: [BoxShadow(color: c.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: const Icon(Icons.check, size: 18, color: Colors.white),
                      );
                    },
                  ),
                GestureDetector(
                  onTap: () => _openRgbPicker(initialHex: selectedColor),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [
                          Color(0xFFFF0000),
                          Color(0xFFFF8800),
                          Color(0xFFFFFF00),
                          Color(0xFF00FF00),
                          Color(0xFF00FFFF),
                          Color(0xFF0000FF),
                          Color(0xFFFF00FF),
                          Color(0xFFFF0000),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 4, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.palette_rounded, size: 16, color: Color(0xFF1E293B)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (selectedColor == null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                      ),
                      child: const Icon(Icons.block_rounded, size: 20, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Color Selected (Null)',
                            style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Category will display with default neutral styling',
                            style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _openRgbPicker(initialHex: null),
                      icon: const Icon(Icons.palette_rounded, size: 14),
                      label: Text('Pick Color', style: GoogleFonts.outfit(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              )
            else
              Builder(
                builder: (_) {
                  final color = parseHexColor(selectedColor);
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.black12, width: 1),
                                boxShadow: [
                                  BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedColor!.toUpperCase(),
                                    style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    'rgb(${RgbColorPickerDialog.colorR(color)}, ${RgbColorPickerDialog.colorG(color)}, ${RgbColorPickerDialog.colorB(color)})',
                                    style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => _openRgbPicker(initialHex: selectedColor),
                              icon: const Icon(Icons.tune_rounded, size: 14),
                              label: Text('RGB Picker', style: GoogleFonts.outfit(fontSize: 11.5, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: isSaving ? null : _saveCategory,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        _isEdit ? 'Save Changes' : 'Create Category',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Action option tile used in the "Create New" options sheet.
Widget buildActionOptionTile({
  required String title,
  required String subtitle,
  required IconData icon,
  required Color iconColor,
  required Color bgColor,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
        ],
      ),
    ),
  );
}
