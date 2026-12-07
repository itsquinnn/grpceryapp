import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/cart/providers/cartProviders.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/cart/screens/orderSuccessPage.dart';
import 'package:app/features/customer/cart/widgets/checkoutDeliveryStep.dart';
import 'package:app/features/customer/cart/widgets/checkoutPaySlipStep.dart';
import 'package:app/features/customer/cart/widgets/checkoutPaymentStep.dart';
import 'package:app/features/customer/cart/widgets/checkoutStepIndicator.dart';
import 'package:app/features/customer/home/screens/locationPickerPage.dart';
import 'package:app/features/customer/profile/screens/savedAddressesPage.dart';

class CheckoutSummaryPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> items;
  final int deliveryFee;

  const CheckoutSummaryPage({
    super.key,
    required this.items,
    required this.deliveryFee,
  });

  @override
  ConsumerState<CheckoutSummaryPage> createState() => _CheckoutSummaryPageState();
}

class _CheckoutSummaryPageState extends ConsumerState<CheckoutSummaryPage> {
  int _currentStep = 0; // 0: Delivery Details, 1: Payment Method, 2: Pay Slip

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  List<Map<String, dynamic>> get _summaryItems =>
      ref.read(checkoutSummaryItemsProvider) ??
      widget.items.map((item) => Map<String, dynamic>.from(item)).toList();

  static const double _taxAndFeesRate = 0.05;
  bool get _isProcessing => ref.read(checkoutSummaryIsProcessingProvider);
  bool get _hasValidAddress => ref.read(checkoutSummaryHasValidAddressProvider);
  Map<String, dynamic> get _selectedAddress => ref.read(checkoutSummarySelectedAddressProvider);
  String get _selectedPaymentMethod => ref.read(checkoutSummarySelectedPaymentMethodProvider);

  static const List<Map<String, dynamic>> _paymentMethods = [
    {
      'name': 'Cash on Delivery',
      'subtitle': 'Pay with cash upon package delivery',
      'icon': Icons.payments_outlined,
    },
    {
      'name': 'eSewa / Khalti Wallet',
      'subtitle': 'Instant digital wallet payment',
      'icon': Icons.account_balance_wallet_outlined,
    },
    {
      'name': 'Debit / Credit Card',
      'subtitle': 'Visa, Mastercard & UnionPay',
      'icon': Icons.credit_card_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(checkoutSummaryItemsProvider.notifier).state =
          widget.items.map((item) => Map<String, dynamic>.from(item)).toList();
      _loadUserAddress();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _syncCustomerFields(Map<String, dynamic> address) {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (_nameController.text.isEmpty) {
      _nameController.text = (address['name'] ?? user?['name'] ?? 'Customer').toString();
    }
    if (_phoneController.text.isEmpty) {
      _phoneController.text = (address['phone'] ?? user?['phone'] ?? '').toString();
    }
  }

  Future<void> _loadUserAddress() async {
    try {
      final userRepo = ref.read(userRepositoryProvider);
      final authRepo = ref.read(authRepositoryProvider);

      final saved = await userRepo.getSelectedAddress();
      if (saved != null && mounted) {
        final addrStr = (saved['address'] ?? '${saved['street'] ?? ''} ${saved['details'] ?? ''}'.trim()).toString();
        if (addrStr.isNotEmpty) {
          final merged = {...saved, 'address': addrStr};
          ref.read(checkoutSummarySelectedAddressProvider.notifier).state = merged;
          ref.read(checkoutSummaryHasValidAddressProvider.notifier).state = true;
          _syncCustomerFields(merged);
          return;
        }
      }

      final cached = await userRepo.getCachedAddresses();
      final list = cached.isNotEmpty
          ? cached
          : (authRepo.isLoggedIn ? await userRepo.fetchAddresses(authRepo.authHeaders) : []);

      if (list.isNotEmpty && mounted) {
        final def = list.firstWhere((a) => a['is_default'] == true, orElse: () => list.first);
        final fullAddr = '${def['street'] ?? ''} ${def['details'] ?? ''}'.trim();
        final merged = {
          'id': def['id'],
          'label': def['label'] ?? 'Home',
          'name': def['name'] ?? authRepo.currentUser?['name'] ?? 'Customer',
          'phone': def['phone'] ?? authRepo.currentUser?['phone'] ?? '',
          'address': fullAddr.isNotEmpty ? fullAddr : 'Delivery Address',
          'latitude': def['latitude'],
          'longitude': def['longitude'],
        };
        ref.read(checkoutSummarySelectedAddressProvider.notifier).state = merged;
        ref.read(checkoutSummaryHasValidAddressProvider.notifier).state = true;
        _syncCustomerFields(merged);
      }
    } catch (e) {
      debugPrint('[CheckoutSummaryPage] Error loading address: $e');
    }
  }

  Future<void> _chooseAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedAddressesPage(isSelecting: true)),
    );
    if (result != null && result is Map<String, dynamic>) {
      final full = (result['address'] ?? '${result['street'] ?? ''} ${result['details'] ?? ''}'.trim()).toString();
      final merged = {...result, 'address': full.isNotEmpty ? full : 'Delivery Address'};
      ref.read(checkoutSummarySelectedAddressProvider.notifier).state = merged;
      ref.read(checkoutSummaryHasValidAddressProvider.notifier).state = true;
      _syncCustomerFields(merged);
    } else {
      await _loadUserAddress();
    }
  }

  Future<void> _pickAddressOnMap() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LocationPickerPage(isAddingNewAddress: true)),
    );
    await _loadUserAddress();
  }

  void _incrementQuantity(int index) {
    final items = _summaryItems.map((item) => Map<String, dynamic>.from(item)).toList();
    items[index]['quantity'] = (items[index]['quantity'] as int) + 1;
    ref.read(checkoutSummaryItemsProvider.notifier).state = items;
  }

  void _decrementQuantity(int index) {
    final items = _summaryItems.map((item) => Map<String, dynamic>.from(item)).toList();
    if ((items[index]['quantity'] as int) > 1) {
      items[index]['quantity'] = (items[index]['quantity'] as int) - 1;
      ref.read(checkoutSummaryItemsProvider.notifier).state = items;
    }
  }

  String _formatCurrency(int amount) {
    final result = amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return 'Rs $result';
  }

  void _goToNextStep() {
    if (_currentStep == 0) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your name'), backgroundColor: Colors.orange),
        );
        return;
      }
      if (!_hasValidAddress) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a delivery address'), backgroundColor: Colors.orange),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      setState(() => _currentStep = 2);
    } else {
      _placeOrder();
    }
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _placeOrder() async {
    if (!ref.read(authRepositoryProvider).isLoggedIn || _summaryItems.isEmpty) return;

    ref.read(checkoutSummaryIsProcessingProvider.notifier).state = true;
    try {
      double userLat = 27.7172;
      double userLng = 85.3240;
      String deviceAddress = 'Current Device GPS Location';

      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
          final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 3),
          );
          userLat = pos.latitude;
          userLng = pos.longitude;
          deviceAddress = 'GPS: ${userLat.toStringAsFixed(4)}, ${userLng.toStringAsFixed(4)}';
        }
      } catch (_) {}

      final destLat = (_selectedAddress['latitude'] as num?)?.toDouble() ?? 27.7025;
      final destLng = (_selectedAddress['longitude'] as num?)?.toDouble() ?? 85.3120;
      final destAddress = _selectedAddress['address']?.toString() ?? 'Delivery Address';

      await ref.read(customerOrderRepositoryProvider).placeOrder(
            addressId: _selectedAddress['id']?.toString(),
            deliverySlot: 'Standard Delivery',
            paymentMethod: _selectedPaymentMethod,
            slotFeePaise: 0,
            userLatitude: userLat,
            userLongitude: userLng,
            deviceLocationAddress: deviceAddress,
            destinationAddress: destAddress,
            destinationLatitude: destLat,
            destinationLongitude: destLng,
            items: _summaryItems,
          );
      ref.read(cartStateProvider).cartItems = [];

      Map<String, dynamic>? latestOrder;
      try {
        final userId = ref.read(authRepositoryProvider).currentUser?['id']?.toString() ?? '';
        if (userId.isNotEmpty) {
          final currentOrders = await ref.read(customerOrderRepositoryProvider).fetchCurrentOrders(userId);
          if (currentOrders.isNotEmpty) {
            latestOrder = currentOrders.first;
          }
        }
      } catch (_) {}

      int subtotal = 0;
      int totalItems = 0;
      for (final item in _summaryItems) {
        final qty = item['quantity'] as int;
        subtotal += (item['price'] as int) * qty;
        totalItems += qty;
      }
      final taxAndFees = (subtotal * _taxAndFeesRate).round();
      final total = subtotal + widget.deliveryFee + taxAndFees;
      final orderId = (latestOrder?['id'] ?? 'DOV-${10000 + DateTime.now().millisecond}').toString();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessPage(
            orderId: orderId,
            customerName: _nameController.text.trim(),
            customerPhone: _phoneController.text.trim(),
            deliveryAddress: destAddress,
            paymentMethod: _selectedPaymentMethod,
            totalFormatted: _formatCurrency(total),
            itemCount: totalItems,
            order: latestOrder,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error placing order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) ref.read(checkoutSummaryIsProcessingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(checkoutSummaryItemsProvider);
    ref.watch(checkoutSummaryIsProcessingProvider);
    ref.watch(checkoutSummaryHasValidAddressProvider);
    ref.watch(checkoutSummarySelectedAddressProvider);
    ref.watch(checkoutSummarySelectedPaymentMethodProvider);

    int subtotal = 0;
    for (final item in _summaryItems) {
      subtotal += (item['price'] as int) * (item['quantity'] as int);
    }
    final taxAndFees = (subtotal * _taxAndFeesRate).round();
    final total = subtotal + widget.deliveryFee + taxAndFees;

    const stepTitles = ['Delivery Details', 'Payment Method', 'Order Pay Slip'];
    const ctaLabels = ['Continue to Payment', 'Review Pay Slip', 'Place Order'];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: _currentStep == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 19),
              onPressed: _handleBack,
            ),
            title: Text(
              stepTitles[_currentStep],
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              CheckoutStepIndicator(
                currentStep: _currentStep,
                onStepTap: (step) => setState(() => _currentStep = step),
              ),
              const Divider(height: 1, color: AppColors.divider),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: _currentStep == 0
                      ? CheckoutDeliveryStep(
                          nameController: _nameController,
                          phoneController: _phoneController,
                          noteController: _noteController,
                          hasValidAddress: _hasValidAddress,
                          selectedAddress: _selectedAddress,
                          onChooseAddress: _chooseAddress,
                          onPickAddressOnMap: _pickAddressOnMap,
                        )
                      : _currentStep == 1
                          ? CheckoutPaymentStep(
                              paymentMethods: _paymentMethods,
                              selectedPaymentMethod: _selectedPaymentMethod,
                              customerName: _nameController.text.trim(),
                              deliveryAddress: (_selectedAddress['address'] ?? '').toString(),
                              onSelectMethod: (method) {
                                ref.read(checkoutSummarySelectedPaymentMethodProvider.notifier).state = method;
                              },
                            )
                          : CheckoutPaySlipStep(
                              customerName: _nameController.text.trim(),
                              customerPhone: _phoneController.text.trim(),
                              address: (_selectedAddress['address'] ?? '').toString(),
                              paymentMethod: _selectedPaymentMethod,
                              deliveryNote: _noteController.text.trim(),
                              summaryItems: _summaryItems,
                              subtotal: subtotal,
                              deliveryFee: widget.deliveryFee,
                              taxAndFees: taxAndFees,
                              total: total,
                              onIncrement: _incrementQuantity,
                              onDecrement: _decrementQuantity,
                              formatCurrency: _formatCurrency,
                            ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
                          ),
                          Text(
                            _formatCurrency(total),
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: _isProcessing ? null : _goToNextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                ctaLabels[_currentStep],
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
