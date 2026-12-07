import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/orders/screens/orderTrackingPage.dart';
import 'package:app/features/customer/screens/mainPage.dart';

class OrderSuccessPage extends ConsumerWidget {
  final String orderId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String deliverySlot;
  final String paymentMethod;
  final String totalFormatted;
  final int itemCount;
  final Map<String, dynamic>? order;

  const OrderSuccessPage({
    super.key,
    required this.orderId,
    this.customerName = 'Customer',
    this.customerPhone = '',
    String? deliveryAddress,
    String? selectedAddress,
    String? deliverySlot,
    String? selectedSlot,
    required this.paymentMethod,
    String? totalFormatted,
    int? totalAmount,
    this.itemCount = 1,
    this.order,
  })  : deliveryAddress = deliveryAddress ?? selectedAddress ?? 'Delivery Address',
        deliverySlot = deliverySlot ?? selectedSlot ?? 'Standard Delivery',
        totalFormatted = totalFormatted ?? (totalAmount != null ? 'Rs $totalAmount' : 'Rs 0');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            ref.read(customerMainTabIndexProvider.notifier).state = 0;
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Color(0xFFECFDF5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Order Placed Successfully',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Thank you, $customerName. Your groceries are being prepared.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 13.5,
                              color: const Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Order ID', '#$orderId'),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Customer', '$customerName${customerPhone.isNotEmpty ? ' • $customerPhone' : ''}'),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Delivery Address', deliveryAddress),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Payment Method', paymentMethod),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Items', '$itemCount ${itemCount == 1 ? 'item' : 'items'}'),
                          const Divider(height: 1, color: AppColors.divider),
                          _buildDetailRow('Total Payable', totalFormatted, isBold: true),
                          const Divider(height: 1, color: AppColors.divider),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (order != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderTrackingPage(order: order!),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.my_location_rounded, color: Colors.white, size: 18),
                        label: Text(
                          'Track Order Live',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(customerMainTabIndexProvider.notifier).state = 0;
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Continue Shopping',
                        style: GoogleFonts.outfit(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.outfit(
                fontSize: isBold ? 15 : 13.5,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
