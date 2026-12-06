import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/features/customer/profile/screens/savedAddressesPage.dart';
import 'package:app/features/customer/home/screens/locationPickerPage.dart';
import 'package:app/features/customer/cart/screens/orderSuccessPage.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/cart/providers/cartProviders.dart';
import 'package:app/core/di/injection.dart';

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

  final double _taxAndFeesRate = 0.05;
  bool get _isProcessing => ref.read(checkoutSummaryIsProcessingProvider);
  bool get _hasValidAddress => ref.read(checkoutSummaryHasValidAddressProvider);
  Map<String, dynamic> get _selectedAddress => ref.read(checkoutSummarySelectedAddressProvider);
  String get _selectedPaymentMethod => ref.read(checkoutSummarySelectedPaymentMethodProvider);

  final List<Map<String, dynamic>> _paymentMethods = const [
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

    final stepTitles = ['Delivery Details', 'Payment Method', 'Order Pay Slip'];
    final ctaLabels = ['Continue to Payment', 'Review Pay Slip', 'Place Order'];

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
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 19),
              onPressed: _handleBack,
            ),
            title: Text(
              stepTitles[_currentStep],
              style: GoogleFonts.outfit(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              _buildStepIndicator(),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: _currentStep == 0
                      ? _buildDeliveryStep()
                      : _currentStep == 1
                          ? _buildPaymentStep()
                          : _buildPaySlipStep(subtotal, taxAndFees, total),
                ),
              ),
              // Sticky Minimal Bottom Bar
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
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
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: _isProcessing ? null : _goToNextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF185B3A),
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

  Widget _buildStepIndicator() {
    const labels = ['Details', 'Payment', 'Pay Slip'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: List.generate(labels.length * 2 - 1, (idx) {
          if (idx.isOdd) {
            final leftStep = idx ~/ 2;
            final completed = _currentStep > leftStep;
            return Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: completed ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
              ),
            );
          }
          final step = idx ~/ 2;
          final isActive = _currentStep == step;
          final isCompleted = _currentStep > step;
          return GestureDetector(
            onTap: step < _currentStep ? () => setState(() => _currentStep = step) : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: (isActive || isCompleted) ? const Color(0xFF185B3A) : const Color(0xFFF1F5F9),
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
                    color: (isActive || isCompleted) ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── STEP 1: CUSTOMER & DELIVERY DETAILS ──
  Widget _buildDeliveryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Information',
          style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 10),
        _buildMinimalField(
          controller: _nameController,
          label: 'Full Name',
          hint: 'Enter recipient name',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 10),
        _buildMinimalField(
          controller: _phoneController,
          label: 'Phone Number',
          hint: '+977 98XXXXXXXX',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 22),

        // Delivery Location
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Delivery Location',
              style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
            ),
            GestureDetector(
              onTap: _pickAddressOnMap,
              child: Row(
                children: [
                  const Icon(Icons.add_location_alt_outlined, size: 15, color: Color(0xFF185B3A)),
                  const SizedBox(width: 4),
                  Text(
                    'Pin on Map',
                    style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF185B3A)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _chooseAddress,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _hasValidAddress ? const Color(0xFFE2E8F0) : Colors.orange.shade300,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: Color(0xFF185B3A), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (_selectedAddress['label'] ?? 'Delivery Address').toString(),
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (_selectedAddress['address'] ??
                                '${_selectedAddress['street'] ?? ''} ${_selectedAddress['details'] ?? ''}'.trim())
                            .toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Change',
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF185B3A),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _buildMinimalField(
          controller: _noteController,
          label: 'Delivery Note (Optional)',
          hint: 'Landmark, gate code, or instructions',
          icon: Icons.notes_rounded,
        ),
      ],
    );
  }

  // ── STEP 2: PAYMENT METHOD ──
  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Payment Method',
          style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        ..._paymentMethods.asMap().entries.map((entry) {
          final idx = entry.key;
          final method = entry.value;
          final isSelected = _selectedPaymentMethod == method['name'];
          return Column(
            children: [
              InkWell(
                onTap: () {
                  ref.read(checkoutSummarySelectedPaymentMethodProvider.notifier).state =
                      method['name'] as String;
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        size: 21,
                        color: isSelected ? const Color(0xFF185B3A) : const Color(0xFF64748B),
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
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              method['subtitle'] as String,
                              style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                        size: 20,
                        color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFCBD5E1),
                      ),
                    ],
                  ),
                ),
              ),
              if (idx < _paymentMethods.length - 1)
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ],
          );
        }),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF1F5F9)),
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
                '${_nameController.text.trim()} • ${(_selectedAddress['address'] ?? '').toString()}',
                style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── STEP 3: PAY SLIP ──
  Widget _buildPaySlipStep(int subtotal, int taxAndFees, int total) {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pay Slip Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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
                      color: const Color(0xFF0F172A),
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
                child: Divider(height: 1, color: Color(0xFFE2E8F0)),
              ),
              _buildSlipMeta('Customer', '${_nameController.text.trim()} (${_phoneController.text.trim()})'),
              const SizedBox(height: 4),
              _buildSlipMeta('Address', (_selectedAddress['address'] ?? '').toString()),
              const SizedBox(height: 4),
              _buildSlipMeta('Payment', _selectedPaymentMethod),
              if (_noteController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                _buildSlipMeta('Note', _noteController.text.trim()),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Itemized Products
        Text(
          'Items (${_summaryItems.length})',
          style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
        ),
        const SizedBox(height: 6),
        ..._summaryItems.asMap().entries.map((entry) {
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
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${_formatCurrency(price)} × $qty',
                            style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _decrementQuantity(idx),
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
                          onTap: () => _incrementQuantity(idx),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add_circle_outline_rounded, size: 18, color: Color(0xFF185B3A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 68,
                      child: Text(
                        _formatCurrency(price * qty),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.outfit(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
            ],
          );
        }),
        const SizedBox(height: 14),

        // Bill Breakdown
        _buildBillRow('Subtotal', _formatCurrency(subtotal)),
        const SizedBox(height: 6),
        _buildBillRow('Delivery Fee', _formatCurrency(widget.deliveryFee)),
        const SizedBox(height: 6),
        _buildBillRow('Tax & Service (5%)', _formatCurrency(taxAndFees)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
        _buildBillRow('Total Payable', _formatCurrency(total), isTotal: true),
      ],
    );
  }

  Widget _buildMinimalField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
        hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF185B3A), width: 1.5),
        ),
      ),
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
            style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w500, color: const Color(0xFF0F172A)),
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
            color: isTotal ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: isTotal ? 16 : 13.5,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isTotal ? const Color(0xFF185B3A) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
