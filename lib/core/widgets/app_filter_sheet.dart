import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

class AppFilterOption {
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  const AppFilterOption({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
  });
}

/// Reusable bottom sheet selector for status / type / category filtering.
Future<void> showAppFilterSheet(
  BuildContext context, {
  required String title,
  required String selectedKey,
  required List<AppFilterOption> options,
  required ValueChanged<String> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (modalCtx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBottomSheetHandle(),
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.quicksand(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ...options.map((opt) {
              final isSelected = selectedKey == opt.key;
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: opt.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(opt.icon, color: opt.color, size: 19),
                ),
                title: Text(
                  opt.label,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20)
                    : null,
                onTap: () {
                  onSelected(opt.key);
                  Navigator.pop(modalCtx);
                },
              );
            }),
          ],
        ),
      ),
    ),
  );
}
