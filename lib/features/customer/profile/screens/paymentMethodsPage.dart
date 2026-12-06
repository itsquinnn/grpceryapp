import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/features/customer/profile/providers/profileProviders.dart';

class PaymentMethodsPage extends ConsumerStatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  ConsumerState<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends ConsumerState<PaymentMethodsPage> {
  String get _selectedMethod => ref.watch(paymentMethodsSelectedProvider);

  final List<Map<String, dynamic>> _methods = const [
    {
      'id': '1',
      'name': 'Cash on Delivery',
      'subtitle': 'Pay with cash upon package delivery',
      'icon_name': 'payments',
    },
    {
      'id': '2',
      'name': 'Debit / Credit Card',
      'subtitle': 'Visa, Mastercard & UnionPay accepted',
      'icon_name': 'credit_card',
    },
    {
      'id': '3',
      'name': 'eSewa / Khalti Wallet',
      'subtitle': 'Instant digital wallet payment',
      'icon_name': 'account_balance_wallet',
    },
  ];

  IconData _resolveIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'credit_card':
      case 'card':
        return Icons.credit_card_outlined;
      case 'account_balance_wallet':
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'payments':
      case 'cash':
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Payment Methods',
            style: GoogleFonts.outfit(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'Preferred Payment Method',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Choose your default option for faster checkout.',
              style: GoogleFonts.outfit(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ...List.generate(_methods.length, (index) {
              final item = _methods[index];
              final name = item['name'] as String;
              final subtitle = item['subtitle'] as String;
              final isSelected = _selectedMethod == name;
              final iconName = item['icon_name'] as String? ?? 'payments';

              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      ref.read(paymentMethodsSelectedProvider.notifier).state = name;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Default payment set to $name',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                          ),
                          backgroundColor: const Color(0xFF185B3A),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Icon(
                            _resolveIcon(iconName),
                            color: isSelected ? const Color(0xFF185B3A) : const Color(0xFF64748B),
                            size: 21,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 6),
                                      Text(
                                        '• Default',
                                        style: GoogleFonts.outfit(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF185B3A),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            size: 20,
                            color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFCBD5E1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ],
              );
            }),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, color: Color(0xFF185B3A), size: 17),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'All transactions are encrypted and verified via authorized payment gateways.',
                    style: GoogleFonts.outfit(
                      fontSize: 11.5,
                      color: const Color(0xFF94A3B8),
                      height: 1.4,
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
