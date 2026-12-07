import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

/// Filter controls for RiderOrderStatsPage supporting Overall, Year, Month, and Date Range modes.
class RiderOrderStatsFilterBar extends StatelessWidget {
  final int filterMode;
  final int selectedYear;
  final String fromDateLabel;
  final String toDateLabel;
  final String monthLabel;
  final ValueChanged<int> onModeChanged;
  final VoidCallback onPrevYear;
  final VoidCallback? onNextYear;
  final VoidCallback onPrevMonth;
  final VoidCallback? onNextMonth;
  final VoidCallback onPickFromDate;
  final VoidCallback onPickToDate;

  const RiderOrderStatsFilterBar({
    super.key,
    required this.filterMode,
    required this.selectedYear,
    required this.fromDateLabel,
    required this.toDateLabel,
    required this.monthLabel,
    required this.onModeChanged,
    required this.onPrevYear,
    required this.onNextYear,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onPickFromDate,
    required this.onPickToDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildFilterChip(0, 'Overall'),
                _buildFilterChip(1, 'Year'),
                _buildFilterChip(2, 'Month'),
                _buildFilterChip(3, 'Dates'),
              ],
            ),
          ),
          if (filterMode == 1) ...[
            const SizedBox(height: 12),
            _buildStepperBar(
              label: 'Year: $selectedYear',
              onPrev: onPrevYear,
              onNext: onNextYear,
            ),
          ] else if (filterMode == 2) ...[
            const SizedBox(height: 12),
            _buildStepperBar(
              label: '$monthLabel $selectedYear',
              onPrev: onPrevMonth,
              onNext: onNextMonth,
            ),
          ] else if (filterMode == 3) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDateButton(
                    label: 'From Date',
                    value: fromDateLabel,
                    onTap: onPickFromDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDateButton(
                    label: 'To Date',
                    value: toDateLabel,
                    onTap: onPickToDate,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip(int mode, String label) {
    final active = filterMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => onModeChanged(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepperBar({
    required String label,
    required VoidCallback onPrev,
    required VoidCallback? onNext,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textPrimary,
            ),
            visualDensity: VisualDensity.compact,
          ),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.chevron_right_rounded,
              color: onNext != null
                  ? AppColors.textPrimary
                  : const Color(0xFFCBD5E1),
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13.5,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
