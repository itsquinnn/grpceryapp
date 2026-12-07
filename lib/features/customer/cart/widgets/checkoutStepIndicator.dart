import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

class CheckoutStepIndicator extends StatelessWidget {
  final int currentStep;
  final ValueChanged<int> onStepTap;

  const CheckoutStepIndicator({
    super.key,
    required this.currentStep,
    required this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['Details', 'Payment', 'Pay Slip'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: List.generate(labels.length * 2 - 1, (idx) {
          if (idx.isOdd) {
            final leftStep = idx ~/ 2;
            final completed = currentStep > leftStep;
            return Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: completed ? AppColors.primary : AppColors.border,
              ),
            );
          }
          final step = idx ~/ 2;
          final isActive = currentStep == step;
          final isCompleted = currentStep > step;
          return GestureDetector(
            onTap: step < currentStep ? () => onStepTap(step) : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: (isActive || isCompleted) ? AppColors.primary : AppColors.divider,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: isCompleted
                      ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                      : Text(
                          '${step + 1}',
                          style: GoogleFonts.outfit(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isActive ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                ),
                const SizedBox(width: 6),
                Text(
                  labels[step],
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: (isActive || isCompleted) ? AppColors.textPrimary : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
