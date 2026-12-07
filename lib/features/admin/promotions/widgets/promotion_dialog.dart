import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

void showAdminPromotionDialog(
  BuildContext context, {
  Map<String, dynamic>? promo,
  required VoidCallback onSaved,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PromotionDialogSheet(
      promo: promo,
      onSaved: onSaved,
    ),
  );
}

class _PromotionDialogSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic>? promo;
  final VoidCallback onSaved;

  const _PromotionDialogSheet({
    this.promo,
    required this.onSaved,
  });

  @override
  ConsumerState<_PromotionDialogSheet> createState() => _PromotionDialogSheetState();
}

class _PromotionDialogSheetState extends ConsumerState<_PromotionDialogSheet> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _minSpendCtrl;
  late String _discountType;
  bool _isSaving = false;

  bool get _isEdit => widget.promo != null;

  @override
  void initState() {
    super.initState();
    final promo = widget.promo;
    _codeCtrl = TextEditingController(text: _isEdit ? (promo!['code'] ?? '') : '');
    _titleCtrl = TextEditingController(text: _isEdit ? (promo!['title'] ?? '') : '');
    _descCtrl = TextEditingController(text: _isEdit ? (promo!['description'] ?? '') : '');
    _discountCtrl = TextEditingController(
      text: _isEdit
          ? (promo!['discount_value']?.toString() ?? promo['discount_percent']?.toString() ?? '20')
          : '20',
    );
    _minSpendCtrl = TextEditingController(
      text: _isEdit ? (promo!['min_order_amount']?.toString() ?? '300') : '300',
    );
    _discountType = _isEdit ? (promo!['discount_type'] ?? 'percentage').toString() : 'percentage';
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _discountCtrl.dispose();
    _minSpendCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePromotion() async {
    if (_codeCtrl.text.trim().isEmpty || _titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coupon Code and Title are required')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = {
        if (_isEdit) 'id': widget.promo!['id'],
        'code': _codeCtrl.text.trim().toUpperCase(),
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'discount_type': _discountType,
        'discount_value': double.tryParse(_discountCtrl.text) ?? 20.0,
        'min_order_amount': double.tryParse(_minSpendCtrl.text) ?? 0.0,
        'is_active': true,
      };

      final headers = {
        ...ref.read(authRepositoryProvider).authHeaders,
        'Content-Type': 'application/json',
      };
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/promotions');
      final res = _isEdit
          ? await http.put(uri, headers: headers, body: jsonEncode(payload))
          : await http.post(uri, headers: headers, body: jsonEncode(payload));

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          Navigator.pop(context);
          widget.onSaved();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_isEdit ? 'Coupon updated!' : 'Coupon created!')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error saving promo: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  _isEdit ? 'Edit Coupon Code' : 'Create New Coupon',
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
                  _buildField('Coupon Code *', _codeCtrl, 'e.g. MEGA50 or WELCOME20', isUpper: true),
                  const SizedBox(height: 14),
                  _buildField('Campaign Title *', _titleCtrl, 'e.g. 20% Off Weekend Grocery Sale'),
                  const SizedBox(height: 14),
                  _buildField(
                    'Description',
                    _descCtrl,
                    'e.g. Valid on all fresh organic produce',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Discount Type',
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
                        child: ChoiceChip(
                          label: Text('Percentage (%)', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                          selected: _discountType == 'percentage',
                          selectedColor: const Color(0xFFDCFCE7),
                          onSelected: (_) => setState(() => _discountType = 'percentage'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: Text('Fixed Amount (₹)', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                          selected: _discountType == 'fixed',
                          selectedColor: const Color(0xFFDCFCE7),
                          onSelected: (_) => setState(() => _discountType = 'fixed'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(child: _buildField('Discount Value *', _discountCtrl, '20', isNumber: true)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildField('Min Order (₹)', _minSpendCtrl, '300', isNumber: true)),
                    ],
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
                      onPressed: _isSaving ? null : _savePromotion,
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isEdit ? 'Save Coupon' : 'Create Voucher',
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

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    String hint, {
    bool isNumber = false,
    bool isUpper = false,
    int maxLines = 1,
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
          controller: ctrl,
          maxLines: maxLines,
          textCapitalization: isUpper ? TextCapitalization.characters : TextCapitalization.none,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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
