import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

class CheckoutPaymentStep extends StatelessWidget {
  final List<Map<String, dynamic>> paymentMethods;
  final String selectedPaymentMethod;
  final String customerName;
  final String deliveryAddress;
  final ValueChanged<String> onSelectMethod;

  const CheckoutPaymentStep({
    super.key,
    required this.paymentMethods,
    required this.selectedPaymentMethod,
    required this.customerName,
    required this.deliveryAddress,
    required this.onSelectMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Payment Method',
          style: GoogleFonts.outfit(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...paymentMethods.asMap().entries.map((entry) {
          final idx = entry.key;
          final method = entry.value;
          final isSelected = selectedPaymentMethod == method['name'];
          return Column(
            children: [
              InkWell(
                onTap: () => onSelectMethod(method['name'] as String),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        size: 21,
                        color: isSelected ? AppColors.primary : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name'] as String,
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              method['subtitle'] as String,
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                        size: 20,
                        color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
                      ),
                    ],
                  ),
                ),
              ),
              if (idx < paymentMethods.length - 1)
                const Divider(height: 1, color: AppColors.divider),
            ],
          );
        }),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delivering to',
                style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
              ),
              const SizedBox(height: 2),
              Text(
                '$customerName • $deliveryAddress',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
