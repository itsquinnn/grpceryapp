import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/skeletonImage.dart';
import 'package:app/features/admin/promotions/widgets/home_deal_product_picker.dart';

void showAdminHomeDealDialog(
  BuildContext context, {
  Map<String, dynamic>? deal,
  required List<dynamic> allProducts,
  required VoidCallback onSaved,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _HomeDealDialogSheet(
      deal: deal,
      allProducts: allProducts,
      onSaved: onSaved,
    ),
  );
}

class _HomeDealDialogSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic>? deal;
  final List<dynamic> allProducts;
  final VoidCallback onSaved;

  const _HomeDealDialogSheet({
    this.deal,
    required this.allProducts,
    required this.onSaved,
  });

  @override
  ConsumerState<_HomeDealDialogSheet> createState() => _HomeDealDialogSheetState();
}

class _HomeDealDialogSheetState extends ConsumerState<_HomeDealDialogSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _badgeCtrl;
  late final TextEditingController _buttonTextCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _imageCtrl;
  late final TextEditingController _bgColorCtrl;
  late final TextEditingController _btnColorCtrl;

  late List<String> _selectedProductIds;
  bool _isUploading = false;
  bool _isSaving = false;

  bool get _isEdit => widget.deal != null;

  @override
  void initState() {
    super.initState();
    final deal = widget.deal;
    _titleCtrl = TextEditingController(text: _isEdit ? (deal!['title'] ?? '') : '');
    _subtitleCtrl = TextEditingController(text: _isEdit ? (deal!['subtitle'] ?? '') : '');
    _badgeCtrl = TextEditingController(text: _isEdit ? (deal!['badge_text'] ?? 'FLASH SALE') : 'FLASH SALE');
    _buttonTextCtrl = TextEditingController(text: _isEdit ? (deal!['button_text'] ?? 'Shop Now') : 'Shop Now');
    _discountCtrl = TextEditingController(
      text: _isEdit ? (deal!['discount_percent']?.toString() ?? '25') : '25',
    );
    _imageCtrl = TextEditingController(text: _isEdit ? (deal!['image_url'] ?? '') : '');
    _bgColorCtrl = TextEditingController(text: _isEdit ? (deal!['bg_color'] ?? '#E8F5EE') : '#E8F5EE');
    _btnColorCtrl = TextEditingController(text: _isEdit ? (deal!['button_color'] ?? '#185B3A') : '#185B3A');

    _selectedProductIds = (_isEdit && deal!['product_ids'] is List)
        ? List<String>.from((deal['product_ids'] as List).map((e) => e.toString()))
        : [];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _badgeCtrl.dispose();
    _buttonTextCtrl.dispose();
    _discountCtrl.dispose();
    _imageCtrl.dispose();
    _bgColorCtrl.dispose();
    _btnColorCtrl.dispose();
    super.dispose();
  }

  Color _safeHex(String raw, Color fallback) {
    final clean = raw.replaceAll('#', '').trim();
    return parseHexColor(clean.length == 6 ? clean : null, fallback: fallback);
  }

  Future<void> _uploadImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    setState(() => _isUploading = true);
    try {
      final bytes = await picked.readAsBytes();
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/home-deals/upload');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(ref.read(authRepositoryProvider).authHeaders);
      final ext = picked.name.toLowerCase().split('.').last;
      final subType =
          (ext == 'png' || ext == 'webp' || ext == 'gif' || ext == 'heic') ? ext : 'jpeg';
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: picked.name,
          contentType: MediaType('image', subType),
        ),
      );
      final streamedRes = await request.send();
      final res = await http.Response.fromStream(streamedRes);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['image_url'] != null && mounted) {
          setState(() => _imageCtrl.text = data['image_url']);
        }
      }
    } catch (e) {
      debugPrint('Error uploading image: $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveDeal() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Banner Title is required')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = {
        if (_isEdit) 'id': widget.deal!['id'],
        'title': _titleCtrl.text.trim(),
        'subtitle': _subtitleCtrl.text.trim(),
        'badge_text': _badgeCtrl.text.trim(),
        'button_text': _buttonTextCtrl.text.trim(),
        'discount_percent': double.tryParse(_discountCtrl.text) ?? 25.0,
        'image_url': _imageCtrl.text.trim(),
        'bg_color': _bgColorCtrl.text.trim(),
        'button_color': _btnColorCtrl.text.trim(),
        'target_type': 'products',
        'product_ids': _selectedProductIds,
        'is_active': true,
      };

      final headers = {
        ...ref.read(authRepositoryProvider).authHeaders,
        'Content-Type': 'application/json',
      };
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/home-deals');
      final res = _isEdit
          ? await http.put(uri, headers: headers, body: jsonEncode(payload))
          : await http.post(uri, headers: headers, body: jsonEncode(payload));

      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 201) {
        Navigator.pop(context);
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Banner updated!' : 'Banner created!')),
        );
      } else {
        final errData = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errData['error'] ?? 'Failed to save deal')),
        );
      }
    } catch (e) {
      debugPrint('Error saving deal: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openProductPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HomeDealProductPickerSheet(
        allProducts: widget.allProducts,
        initialSelected: _selectedProductIds,
        onSave: (updated) => setState(() => _selectedProductIds = updated),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgPreview = _safeHex(_bgColorCtrl.text, const Color(0xFFE8F5EE));
    final btnPreview = _safeHex(_btnColorCtrl.text, const Color(0xFF185B3A));

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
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
                  _isEdit ? 'Edit Campaign Banner' : 'New Campaign Banner',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LIVE PREVIEW',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: bgPreview,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 11,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_badgeCtrl.text.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: btnPreview.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _badgeCtrl.text,
                                      style: GoogleFonts.outfit(
                                        color: btnPreview,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  _titleCtrl.text.isEmpty ? 'Banner Title' : _titleCtrl.text,
                                  style: GoogleFonts.outfit(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  _subtitleCtrl.text.isEmpty ? 'Subtitle goes here' : _subtitleCtrl.text,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: const Color(0xFF64748B),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_imageCtrl.text.isNotEmpty)
                          Expanded(
                            flex: 9,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                              child: SkeletonImage(
                                imageUrl: _imageCtrl.text,
                                fit: BoxFit.cover,
                                height: 120,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    'Title *',
                    _titleCtrl,
                    'e.g. Farm Fresh Mega Deal',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    'Subtitle',
                    _subtitleCtrl,
                    'e.g. Grab fresh organic veggies & farm fruits',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          'Badge Text',
                          _badgeCtrl,
                          'e.g. FLASH SALE',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Discount %', _discountCtrl, 'e.g. 25', isNumber: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Banner Image URL',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _imageCtrl,
                          onChanged: (_) => setState(() {}),
                          style: GoogleFonts.outfit(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'https://images.unsplash.com/...',
                            hintStyle: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF94A3B8)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF185B3A),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isUploading ? null : _uploadImage,
                        icon: _isUploading
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.upload_file, size: 16, color: Colors.white),
                        label: Text(
                          'Upload',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          'Bg Color (Hex)',
                          _bgColorCtrl,
                          '#E8F5EE',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          'Theme/Btn Color',
                          _btnColorCtrl,
                          '#185B3A',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Bound Products Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.link_rounded, color: Color(0xFF185B3A), size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  'Bound Products (${_selectedProductIds.length})',
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: _openProductPicker,
                              icon: const Icon(Icons.add_shopping_cart, size: 16, color: Color(0xFF185B3A)),
                              label: Text(
                                'Select Products',
                                style: GoogleFonts.outfit(
                                  color: const Color(0xFF185B3A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_selectedProductIds.isEmpty)
                          Text(
                            'No products bound yet. Tap "Select Products" to choose exact products for this banner.',
                            style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF94A3B8)),
                          )
                        else
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _selectedProductIds.map((pId) {
                              final matched = widget.allProducts.firstWhere(
                                (p) => p['id'] == pId,
                                orElse: () => {'title': 'Product ($pId)'},
                              );
                              final title = (matched['title'] ?? 'Product').toString();
                              return Chip(
                                backgroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                label: Text(
                                  title,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () {
                                  setState(() => _selectedProductIds.remove(pId));
                                },
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185B3A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _isSaving ? null : _saveDeal,
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isEdit ? 'Save Changes' : 'Create Banner',
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    bool isNumber = false,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          onChanged: onChanged,
          style: GoogleFonts.outfit(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF94A3B8)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }
}
