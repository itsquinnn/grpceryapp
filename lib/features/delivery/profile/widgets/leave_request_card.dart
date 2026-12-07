import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

/// Card displaying a single rider leave request with date range, day count, reason, and status badge.
class LeaveRequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final String Function(DateTime) formatDate;

  const LeaveRequestCard({
    super.key,
    required this.request,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final status = (request['status'] ?? 'pending').toString();
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';
    final from = DateTime.tryParse(request['from_date']?.toString() ?? '');
    final to = DateTime.tryParse(request['to_date']?.toString() ?? '');
    final range = (from != null && to != null)
        ? (formatDate(from) == formatDate(to)
            ? formatDate(from)
            : '${formatDate(from)} → ${formatDate(to)}')
        : '';
    final days = (from != null && to != null)
        ? to.difference(from).inDays + 1
        : 1;

    final approvedBy = (request['approved_by'] ?? 'Dovan Admin').toString();
    final footerLabel = isApproved
        ? 'Approved by $approvedBy'
        : isRejected
            ? 'Rejected by $approvedBy'
            : 'Waiting for Admin approval';

    final statusColor = isApproved
        ? AppColors.success
        : isRejected
            ? AppColors.danger
            : const Color(0xFFB45309);
    final statusBg = isApproved
        ? AppColors.primaryMint
        : isRejected
            ? AppColors.dangerSoft
            : AppColors.warningSoft;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        range,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$days ${days == 1 ? 'day' : 'days'}',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (request['reason'] ?? '').toString(),
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      isApproved
                          ? Icons.verified_user_outlined
                          : isRejected
                              ? Icons.cancel_outlined
                              : Icons.schedule_rounded,
                      size: 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        footerLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
