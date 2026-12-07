import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_status_badge.dart';
import 'package:app/core/widgets/skeletonImage.dart';

/// Extracts normalized reply entries from a review map (supporting both
/// thread-based `replies` lists and legacy `admin_reply` strings).
List<Map<String, dynamic>> extractReviewReplies(Map<String, dynamic> review) {
  final rawReplies = review['replies'];
  if (rawReplies is List && rawReplies.isNotEmpty) {
    return rawReplies.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  final legacyReply = (review['admin_reply'] ?? '').toString().trim();
  if (legacyReply.isNotEmpty) {
    return [
      {
        'id': 'legacy-${review['id']}',
        'sender_role': 'admin',
        'sender_name': 'Dovan Store',
        'message': legacyReply,
        'created_at': 'Replied',
      },
    ];
  }
  return [];
}

/// Returns true when the review thread is open and waiting on a store reply.
bool reviewNeedsReply(Map<String, dynamic> review) {
  if (review['is_locked'] == true) return false;
  final replies = extractReviewReplies(review);
  if (replies.isEmpty) return true;
  final lastRole = (replies.last['sender_role'] ?? 'admin').toString().toLowerCase();
  return lastRole != 'admin';
}

/// Card widget displaying a customer product review, latest reply preview,
/// thread status badge, 3-dots menu, and Reply/View Thread CTA.
class AdminReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  final VoidCallback onOpenThread;
  final VoidCallback onToggleLock;
  final VoidCallback onDelete;

  const AdminReviewCard({
    super.key,
    required this.review,
    required this.onOpenThread,
    required this.onToggleLock,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final productTitle = (review['product_title'] ?? 'Product').toString();
    final productImage = (review['product_image'] ?? '').toString();
    final userName = (review['user_name'] ?? 'Customer').toString();
    final comment = (review['comment'] ?? '').toString();
    final createdAt = (review['created_at'] ?? '').toString();
    final rating = int.tryParse((review['rating'] ?? 5).toString()) ?? 5;
    final replies = extractReviewReplies(review);
    final isLocked = review['is_locked'] == true;
    final lastReply = replies.isNotEmpty ? replies.last : null;
    final lastFromCustomer =
        lastReply != null && (lastReply['sender_role'] ?? '').toString().toLowerCase() == 'customer';

    final String statusLabel;
    final Color statusBg;
    final Color statusColor;
    if (isLocked) {
      statusLabel = 'Closed';
      statusBg = AppColors.divider;
      statusColor = const Color(0xFF64748B);
    } else if (lastFromCustomer) {
      statusLabel = 'Customer Replied';
      statusBg = AppColors.infoSoft;
      statusColor = AppColors.info;
    } else if (replies.isEmpty) {
      statusLabel = 'Needs Reply';
      statusBg = AppColors.warningSoft;
      statusColor = AppColors.warning;
    } else {
      statusLabel = 'Replied';
      statusBg = AppColors.primaryMint;
      statusColor = AppColors.success;
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onOpenThread,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: SkeletonImage(imageUrl: productImage, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          productTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          createdAt.isNotEmpty ? '$userName • $createdAt' : userName,
                          style: GoogleFonts.outfit(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.warningSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                        const SizedBox(width: 3),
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
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 6),
                    constraints: const BoxConstraints(minWidth: 148),
                    icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 19),
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    onSelected: (value) {
                      if (value == 'thread') {
                        onOpenThread();
                      } else if (value == 'lock') {
                        onToggleLock();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        height: 38,
                        value: 'thread',
                        child: Row(
                          children: [
                            const Icon(Icons.forum_outlined, size: 17, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Text('Open Thread', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        height: 38,
                        value: 'lock',
                        child: Row(
                          children: [
                            Icon(
                              isLocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                              size: 17,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isLocked ? 'Reopen Replies' : 'Close Replies',
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        height: 38,
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                            const SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFEF4444),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (comment.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  comment,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: const Color(0xFF334155),
                    height: 1.35,
                  ),
                ),
              ],
              if (lastReply != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: lastFromCustomer ? AppColors.background : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: lastFromCustomer ? AppColors.border : const Color(0xFFBBF7D0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        lastFromCustomer ? Icons.subdirectory_arrow_right_rounded : Icons.storefront_outlined,
                        size: 15,
                        color: lastFromCustomer ? AppColors.info : const Color(0xFF15803D),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${lastFromCustomer ? userName : 'Store'}: ${lastReply['message'] ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: lastFromCustomer ? const Color(0xFF334155) : const Color(0xFF166534),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  AppStatusBadge(
                    label: statusLabel,
                    backgroundColor: statusBg,
                    textColor: statusColor,
                  ),
                  if (replies.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${replies.length} ${replies.length == 1 ? 'reply' : 'replies'}',
                      style: GoogleFonts.outfit(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: onOpenThread,
                    icon: Icon(
                      replies.isEmpty ? Icons.reply_rounded : Icons.forum_outlined,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: Text(
                      replies.isEmpty ? 'Reply' : 'View Thread',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
