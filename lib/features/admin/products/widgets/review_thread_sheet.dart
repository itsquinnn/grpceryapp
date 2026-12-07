import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/features/admin/products/widgets/admin_review_card.dart';

/// Bottom sheet displaying a review thread with pinned customer review,
/// message bubbles, quick replies, and Close/Reopen Thread toggle.
Future<void> showReviewThreadSheet(
  BuildContext context, {
  required Map<String, dynamic> Function() getCurrentReview,
  required Future<void> Function(Map<String, dynamic> review, String text) onAddReply,
  required Future<void> Function(Map<String, dynamic> review) onToggleLock,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReviewThreadSheetBody(
      getCurrentReview: getCurrentReview,
      onAddReply: onAddReply,
      onToggleLock: onToggleLock,
    ),
  );
}

class _ReviewThreadSheetBody extends StatefulWidget {
  final Map<String, dynamic> Function() getCurrentReview;
  final Future<void> Function(Map<String, dynamic> review, String text) onAddReply;
  final Future<void> Function(Map<String, dynamic> review) onToggleLock;

  const _ReviewThreadSheetBody({
    required this.getCurrentReview,
    required this.onAddReply,
    required this.onToggleLock,
  });

  @override
  State<_ReviewThreadSheetBody> createState() => _ReviewThreadSheetBodyState();
}

class _ReviewThreadSheetBodyState extends State<_ReviewThreadSheetBody> {
  static const _quickReplies = [
    'Thank you for your feedback!',
    'Sorry for the inconvenience. We will improve this.',
    'Glad you loved it! Hope to serve you again soon.',
  ];

  final TextEditingController _replyCtrl = TextEditingController();

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentReview = widget.getCurrentReview();
    final replies = extractReviewReplies(currentReview);
    final isLocked = currentReview['is_locked'] == true;
    final rating = int.tryParse((currentReview['rating'] ?? 5).toString()) ?? 5;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const AppBottomSheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Review Thread',
                            style: GoogleFonts.quicksand(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            (currentReview['product_title'] ?? 'Product').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await widget.onToggleLock(currentReview);
                        if (mounted) setState(() {});
                      },
                      icon: Icon(
                        isLocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                        size: 16,
                        color: isLocked ? AppColors.primary : const Color(0xFF64748B),
                      ),
                      label: Text(
                        isLocked ? 'Reopen' : 'Close Thread',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isLocked ? AppColors.primary : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Original Review Pinned Card
                    Container(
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
                              Expanded(
                                child: Text(
                                  (currentReview['user_name'] ?? 'Customer').toString(),
                                  style: GoogleFonts.outfit(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.warningSoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                                    const SizedBox(width: 2),
                                    Text(
                                      '$rating.0',
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.warning,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (currentReview['comment'] ?? '').toString(),
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: const Color(0xFF334155),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (replies.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            'No replies yet. Send the first store response below.',
                            style: GoogleFonts.outfit(fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      ...replies.map((rep) {
                        final isAdmin = (rep['sender_role'] ?? 'admin').toString().toLowerCase() == 'admin';
                        final senderName =
                            (rep['sender_name'] ?? (isAdmin ? 'Dovan Store' : 'Customer')).toString();
                        final msg = (rep['message'] ?? '').toString();
                        final time = (rep['created_at'] ?? '').toString();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Align(
                            alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isAdmin ? const Color(0xFFF0FDF4) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isAdmin ? const Color(0xFFBBF7D0) : AppColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        isAdmin ? 'Store Reply' : senderName,
                                        style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isAdmin ? const Color(0xFF15803D) : AppColors.info,
                                        ),
                                      ),
                                      if (time.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          '• $time',
                                          style: GoogleFonts.outfit(fontSize: 10.5, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    msg,
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      color: const Color(0xFF1E293B),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              if (isLocked)
                Container(
                  width: double.infinity,
                  color: AppColors.background,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF64748B)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'This review thread is closed. Replies are disabled.',
                          style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await widget.onToggleLock(currentReview);
                          if (mounted) setState(() {});
                        },
                        child: Text(
                          'Reopen',
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 30,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _quickReplies.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () {
                              _replyCtrl.text = _quickReplies[i];
                              _replyCtrl.selection = TextSelection.fromPosition(
                                TextPosition(offset: _replyCtrl.text.length),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.divider,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _quickReplies[i],
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _replyCtrl,
                              minLines: 1,
                              maxLines: 3,
                              style: GoogleFonts.outfit(fontSize: 13.5, color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Write a reply...',
                                hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
                                filled: true,
                                fillColor: AppColors.background,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () async {
                                final text = _replyCtrl.text.trim();
                                if (text.isEmpty) return;
                                _replyCtrl.clear();
                                await widget.onAddReply(currentReview, text);
                                if (mounted) setState(() {});
                              },
                              child: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
