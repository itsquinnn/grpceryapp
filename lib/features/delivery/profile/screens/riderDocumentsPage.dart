import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/profile/widgets/kyc_document_card.dart';
import 'package:app/features/delivery/profile/widgets/kyc_document_sheets.dart';

class RiderDocumentsPage extends ConsumerStatefulWidget {
  const RiderDocumentsPage({super.key});

  @override
  ConsumerState<RiderDocumentsPage> createState() => _RiderDocumentsPageState();
}

class _RiderDocumentsPageState extends ConsumerState<RiderDocumentsPage> {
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
      builder: (_) => KycDocumentFormSheet(existing: existing),
    );
    if (result != null && mounted) {
      setState(() {
        if (editIndex != null) {
          _docs[editIndex] = result;
        } else {
          _docs.insert(0, result);
        }
      });
      AppToast.success(
        context,
        '${result['title']} submitted for KYC verification',
      );
    }
  }

  Future<void> _confirmDeleteDocument(int idx) async {
    final title = _docs[idx]['title'].toString();
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete $title?',
      message: 'Are you sure you want to remove this KYC document?',
      confirmLabel: 'Delete',
      confirmColor: AppColors.danger,
    );
    if (confirm && mounted) {
      setState(() => _docs.removeAt(idx));
      AppToast.success(context, '$title deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Documents & KYC',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddDocumentSheet(),
        backgroundColor: AppColors.primary,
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
          return KycDocumentCard(
            doc: doc,
            onView: () => showKycDocumentViewSheet(context, doc),
            onEdit: () => _openAddDocumentSheet(editIndex: idx),
            onDelete: () => _confirmDeleteDocument(idx),
          );
        },
      ),
    );
  }
}
