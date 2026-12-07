import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── CheckoutSummaryPage Providers ──
final checkoutSummaryItemsProvider =
    StateProvider.autoDispose<List<Map<String, dynamic>>?>((ref) => null);

final checkoutSummaryIsProcessingProvider =
    StateProvider.autoDispose<bool>((ref) => false);

final checkoutSummaryHasValidAddressProvider =
    StateProvider.autoDispose<bool>((ref) => false);

final checkoutSummarySelectedAddressProvider =
    StateProvider.autoDispose<Map<String, dynamic>>((ref) => {
          'label': 'Home',
          'name': 'Customer',
          'phone': '',
          'address': 'Tap to select or add delivery address',
        });

final checkoutSummarySelectedPaymentMethodProvider =
    StateProvider.autoDispose<String>((ref) => 'Cash on Delivery');
