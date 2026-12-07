import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';

class CheckoutPaySlipStep extends StatelessWidget {
  final String customerName;
  final String customerPhone;
  final String address;
  final String paymentMethod;
  final String deliveryNote;
  final List<Map<String, dynamic>> summaryItems;
  final int subtotal;
  final int deliveryFee;
  final int taxAndFees;
  final int total;
  final ValueChanged<int> onIncrement;
  final ValueChanged<int> onDecrement;
  final String Function(int) formatCurrency;

  const CheckoutPaySlipStep({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.paymentMethod,
    required this.deliveryNote,
    required this.summaryItems,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxAndFees,
    required this.total,
    required this.onIncrement,
    required this.onDecrement,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dovan Pay Slip',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: AppColors.border),
              ),
              _buildSlipMeta('Customer', '$customerName ($customerPhone)'),
              const SizedBox(height: 4),
              _buildSlipMeta('Address', address),
              const SizedBox(height: 4),
              _buildSlipMeta('Payment', paymentMethod),
              if (deliveryNote.isNotEmpty) ...[
                const SizedBox(height: 4),
                _buildSlipMeta('Note', deliveryNote),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Items (${summaryItems.length})',
          style: GoogleFonts.outfit(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        ...summaryItems.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final qty = item['quantity'] as int;
          final price = item['price'] as int;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (item['title'] ?? 'Item').toString(),
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${formatCurrency(price)} × $qty',
                            style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => onDecrement(idx),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.remove_circle_outline_rounded, size: 18, color: Color(0xFF64748B)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '$qty',
                            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => onIncrement(idx),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add_circle_outline_rounded, size: 18, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 68,
                      child: Text(
                        formatCurrency(price * qty),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.outfit(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
            ],
          );
        }),
        const SizedBox(height: 14),
        _buildBillRow('Subtotal', formatCurrency(subtotal)),
        const SizedBox(height: 6),
        _buildBillRow('Delivery Fee', formatCurrency(deliveryFee)),
        const SizedBox(height: 6),
        _buildBillRow('Tax & Service (5%)', formatCurrency(taxAndFees)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1, color: AppColors.border),
        ),
        _buildBillRow('Total Payable', formatCurrency(total), isTotal: true),
      ],
    );
  }

  Widget _buildSlipMeta(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBillRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppColors.textPrimary : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: isTotal ? 16 : 13.5,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
