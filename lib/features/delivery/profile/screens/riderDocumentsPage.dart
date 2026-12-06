import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/core/widgets/toast.dart';

class RiderDocumentsPage extends StatefulWidget {
  const RiderDocumentsPage({super.key});

  @override
  State<RiderDocumentsPage> createState() => _RiderDocumentsPageState();
}

class _RiderDocumentsPageState extends State<RiderDocumentsPage> {
  final List<Map<String, dynamic>> _docs = [
    {
      'title': 'Driving License',
      'number': '04-06-00984122',
      'expiry': 'Valid till Dec 2029',
      'status': 'Verified',
      'frontBytes': null,
      'backBytes': null,
    },
    {
      'title': 'Vehicle Bluebook',
      'number': 'Ba 92 Pa 4418',
      'expiry': 'Renewed FY 2082/83',
      'status': 'Verified',
      'frontBytes': null,
      'backBytes': null,
    },
    {
      'title': 'National ID / Citizenship',
      'number': '27-01-74-09123',
      'expiry': 'On file',
      'status': 'Verified',
      'frontBytes': null,
      'backBytes': null,
    },
  ];

  Future<void> _openAddDocumentSheet({int? editIndex}) async {
    final existing = editIndex != null ? _docs[editIndex] : null;
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _KycDocumentFormSheet(existing: existing),
    );
    if (result != null && mounted) {
      setState(() {
        if (editIndex != null) {
          _docs[editIndex] = result;
        } else {
          _docs.insert(0, result);
        }
      });
      AppToast.success(context, '${result['title']} submitted for KYC verification');
    }
  }

  void _viewDocument(Map<String, dynamic> doc) {
    final Uint8List? frontBytes = doc['frontBytes'] as Uint8List?;
    final Uint8List? backBytes = doc['backBytes'] as Uint8List?;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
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
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: doc['status'] == 'Verified'
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      doc['status'].toString().toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: doc['status'] == 'Verified'
                            ? const Color(0xFF16A34A)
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
                style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
              ),
              if (frontBytes != null || backBytes != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (frontBytes != null)
                      Expanded(child: _buildPreviewThumb('Front Photo', frontBytes)),
                    if (frontBytes != null && backBytes != null)
                      const SizedBox(width: 10),
                    if (backBytes != null)
                      Expanded(child: _buildPreviewThumb('Back Photo', backBytes)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteDocument(int idx) async {
    final title = _docs[idx]['title'].toString();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete $title?',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: Text(
          'Are you sure you want to remove this KYC document?',
          style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      setState(() => _docs.removeAt(idx));
      AppToast.success(context, '$title deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Documents & KYC',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddDocumentSheet(),
        backgroundColor: const Color(0xFF185B3A),
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: _docs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, idx) {
          final doc = _docs[idx];
          final isVerified = doc['status'] == 'Verified';
          final Uint8List? frontBytes = doc['frontBytes'] as Uint8List?;
          final Uint8List? backBytes = doc['backBytes'] as Uint8List?;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isVerified ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        doc['title'] == 'Driving License'
                            ? Icons.badge_outlined
                            : doc['title'] == 'Vehicle Bluebook'
                                ? Icons.two_wheeler_rounded
                                : Icons.credit_card_outlined,
                        color: isVerified ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc['title'].toString(),
                            style: GoogleFonts.outfit(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${doc['number']} • ${doc['expiry']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: 12.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 20, color: Color(0xFF64748B)),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (value) {
                        if (value == 'view') {
                          _viewDocument(doc);
                        } else if (value == 'edit') {
                          _openAddDocumentSheet(editIndex: idx);
                        } else if (value == 'delete') {
                          _confirmDeleteDocument(idx);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              const Icon(Icons.visibility_outlined, size: 18, color: Color(0xFF0F172A)),
                              const SizedBox(width: 8),
                              Text('View', style: GoogleFonts.outfit(fontSize: 13.5)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF0F172A)),
                              const SizedBox(width: 8),
                              Text('Edit', style: GoogleFonts.outfit(fontSize: 13.5)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                              const SizedBox(width: 8),
                              Text(
                                'Delete',
                                style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFFDC2626)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (frontBytes != null || backBytes != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (frontBytes != null)
                        Expanded(child: _buildPreviewThumb('Front', frontBytes)),
                      if (frontBytes != null && backBytes != null)
                        const SizedBox(width: 10),
                      if (backBytes != null)
                        Expanded(child: _buildPreviewThumb('Back', backBytes)),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isVerified ? 'KYC Approved by Admin' : 'Under Admin Review',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isVerified ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        doc['status'].toString().toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isVerified ? const Color(0xFF16A34A) : const Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreviewThumb(String label, Uint8List bytes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            bytes,
            height: 76,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF64748B)),
        ),
      ],
    );
  }
}

class _KycDocumentFormSheet extends StatefulWidget {
  final Map<String, dynamic>? existing;

  const _KycDocumentFormSheet({this.existing});

  @override
  State<_KycDocumentFormSheet> createState() => _KycDocumentFormSheetState();
}

class _KycDocumentFormSheetState extends State<_KycDocumentFormSheet> {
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
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.existing != null ? 'Update KYC Document' : 'Upload KYC Document',
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add document details and upload clear front/back photos.',
                style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),

              Text(
                'Document Type',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: active ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        type,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : const Color(0xFF475569),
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
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter document number' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _expiryCtrl,
                decoration: _inputDecoration('Expiry / Validity (e.g. Valid till Dec 2029)'),
                style: GoogleFonts.outfit(fontSize: 13.5),
              ),
              const SizedBox(height: 14),

              Text(
                'Upload Document Photos',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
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
                    backgroundColor: const Color(0xFF185B3A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: bytes != null ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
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
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          label,
                          style: GoogleFonts.outfit(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF185B3A), size: 24),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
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
      hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF185B3A)),
      ),
    );
  }
}
