import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/features/delivery/profile/widgets/kyc_document_card.dart';

/// Displays a read-only preview bottom sheet for a KYC document.
Future<void> showKycDocumentViewSheet(
  BuildContext context,
  Map<String, dynamic> doc,
) {
  final Uint8List? frontBytes = doc['frontBytes'] as Uint8List?;
  final Uint8List? backBytes = doc['backBytes'] as Uint8List?;
  final isVerified = doc['status'] == 'Verified';

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBottomSheetHandle(),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    doc['title'].toString(),
                    style: GoogleFonts.quicksand(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isVerified
                        ? AppColors.primaryMint
                        : AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    doc['status'].toString().toUpperCase(),
                    style: GoogleFonts.outfit(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isVerified
                          ? AppColors.success
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Document Number: ${doc['number']}',
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Validity: ${doc['expiry']}',
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: const Color(0xFF64748B),
              ),
            ),
            if (frontBytes != null || backBytes != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (frontBytes != null)
                    Expanded(
                      child: KycPreviewThumb(
                        label: 'Front Photo',
                        bytes: frontBytes,
                      ),
                    ),
                  if (frontBytes != null && backBytes != null)
                    const SizedBox(width: 10),
                  if (backBytes != null)
                    Expanded(
                      child: KycPreviewThumb(
                        label: 'Back Photo',
                        bytes: backBytes,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Modal bottom sheet form for uploading or updating a rider KYC document.
class KycDocumentFormSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic>? existing;

  const KycDocumentFormSheet({super.key, this.existing});

  @override
  ConsumerState<KycDocumentFormSheet> createState() =>
      _KycDocumentFormSheetState();
}

class _KycDocumentFormSheetState extends ConsumerState<KycDocumentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late String _docType;
  late final TextEditingController _numberCtrl;
  late final TextEditingController _expiryCtrl;
  Uint8List? _frontBytes;
  Uint8List? _backBytes;

  static const _docTypes = [
    'Driving License',
    'Vehicle Bluebook',
    'National ID / Citizenship',
    'Passport',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final initialType = e?['title']?.toString() ?? 'Driving License';
    _docType = _docTypes.contains(initialType) ? initialType : 'Other';
    _numberCtrl = TextEditingController(text: e?['number']?.toString() ?? '');
    _expiryCtrl = TextEditingController(text: e?['expiry']?.toString() ?? '');
    _frontBytes = e?['frontBytes'] as Uint8List?;
    _backBytes = e?['backBytes'] as Uint8List?;
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool isFront}) async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1400,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      if (isFront) {
        _frontBytes = bytes;
      } else {
        _backBytes = bytes;
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(context, <String, dynamic>{
      'title': _docType,
      'number': _numberCtrl.text.trim(),
      'expiry': _expiryCtrl.text.trim().isEmpty
          ? 'Submitted'
          : _expiryCtrl.text.trim(),
      'status': 'Pending',
      'frontBytes': _frontBytes,
      'backBytes': _backBytes,
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBottomSheetHandle(),
              const SizedBox(height: 14),
              Text(
                widget.existing != null
                    ? 'Update KYC Document'
                    : 'Upload KYC Document',
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add document details and upload clear front/back photos.',
                style: GoogleFonts.outfit(
                  fontSize: 12.5,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Document Type',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _docTypes.map((type) {
                  final active = _docType == type;
                  return GestureDetector(
                    onTap: () => setState(() => _docType = type),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              active ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        type,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _numberCtrl,
                decoration: _inputDecoration('Document / License Number'),
                style: GoogleFonts.outfit(fontSize: 13.5),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter document number'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _expiryCtrl,
                decoration: _inputDecoration(
                  'Expiry / Validity (e.g. Valid till Dec 2029)',
                ),
                style: GoogleFonts.outfit(fontSize: 13.5),
              ),
              const SizedBox(height: 14),
              Text(
                'Upload Document Photos',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildPhotoUploadBox(
                      label: 'Front Photo',
                      bytes: _frontBytes,
                      onTap: () => _pickImage(isFront: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPhotoUploadBox(
                      label: 'Back Photo',
                      bytes: _backBytes,
                      onTap: () => _pickImage(isFront: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Submit Document',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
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
  }

  Widget _buildPhotoUploadBox({
    required String label,
    required Uint8List? bytes,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: bytes != null ? AppColors.success : const Color(0xFFCBD5E1),
          ),
        ),
        child: bytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(bytes, fit: BoxFit.cover),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          label,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}
