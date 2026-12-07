import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

class SubmissionSummaryBar extends StatelessWidget {
  final int approvedCount;
  final int pendingCount;
  final int notApprovedCount;
  final int outOfStockCount;

  const SubmissionSummaryBar({
    super.key,
    required this.approvedCount,
    required this.pendingCount,
    required this.notApprovedCount,
    required this.outOfStockCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              SubmissionSummaryItem(
                label: 'Approved',
                value: '$approvedCount',
                color: const Color(0xFF15803D),
              ),
              Container(width: 1, height: 24, color: AppColors.divider),
              SubmissionSummaryItem(
                label: 'Pending',
                value: '$pendingCount',
                color: const Color(0xFFB45309),
              ),
              Container(width: 1, height: 24, color: AppColors.divider),
              SubmissionSummaryItem(
                label: 'Not Approved',
                value: '$notApprovedCount',
                color: const Color(0xFFB91C1C),
              ),
              Container(width: 1, height: 24, color: AppColors.divider),
              SubmissionSummaryItem(
                label: 'Out of Stock',
                value: '$outOfStockCount',
                color: const Color(0xFF64748B),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}

class SubmissionSummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const SubmissionSummaryItem({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}

class SubmissionStatusTab extends StatelessWidget {
  final String statusKey;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const SubmissionStatusTab({
    super.key,
    required this.statusKey,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}
