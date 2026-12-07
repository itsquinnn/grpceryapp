import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

/// Displays a dialog prompting the admin for a rejection reason.
/// Returns the entered reason string if confirmed, or null if cancelled.
Future<String?> showSubmissionRejectDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => const _SubmissionRejectDialog(),
  );
}

class _SubmissionRejectDialog extends StatefulWidget {
  const _SubmissionRejectDialog();

  @override
  State<_SubmissionRejectDialog> createState() => _SubmissionRejectDialogState();
}

class _SubmissionRejectDialogState extends State<_SubmissionRejectDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Reject Submission',
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Specify the reason for rejection to notify the seller:',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            style: GoogleFonts.outfit(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'e.g. Incomplete packaging details or quality mismatch',
              hintStyle: GoogleFonts.outfit(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.outfit(color: const Color(0xFF64748B)),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _reasonController.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE11D48),
            foregroundColor: Colors.white,
          ),
          child: Text(
            'Reject',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
