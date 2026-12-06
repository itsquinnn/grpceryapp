import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/customer/widgets/customerTopBar.dart';
import 'package:app/features/customer/cart/screens/checkoutSummaryPage.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/cart/widgets/cartGuestPrompt.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _fetchCartItems();
    });
  }

  Future<void> _fetchCartItems() async {
    if (!ref.read(authRepositoryProvider).isLoggedIn) return;
    await ref.read(cartStateProvider).fetchCartItems();
  }

  final int _deliveryFee = 40;

  void _toggleSelectAll(bool currentAllSelected) {
    ref.read(cartStateProvider).toggleSelectAll(!currentAllSelected);
  }

  void _toggleSelectItem(int index) {
    ref.read(cartStateProvider).toggleSelectItem(index);
  }

  Future<void> _incrementQuantity(int index) async {
    await ref.read(cartStateProvider).incrementQuantity(index);
  }

  Future<void> _decrementQuantity(int index) async {
    await ref.read(cartStateProvider).decrementQuantity(index);
  }

  Future<void> _removeItem(int index) async {
    await ref.read(cartStateProvider).removeItem(index);
  }

  String _formatCurrency(int amount) {
    String result = amount.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
    return 'Rs $result';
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
        appBar: const CustomerAppBar(backgroundColor: Colors.white),
        body: _buildMyCartView(),
      ),
    );
  }

  // --- MY CART TAB ---
  Widget _buildMyCartView() {
    final isLoggedIn = ref.read(authRepositoryProvider).isLoggedIn;
    if (!isLoggedIn) {
      return const GuestCartPromptView();
    }

    return Consumer(
      builder: (context, ref, _) {
        final cartState = ref.watch(cartStateProvider);
        final cartItems = cartState.cartItems;
        final isLoading = cartState.isLoading;

        if (isLoading && cartItems.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF42A769)));
        }

        if (cartItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_basket_rounded,
                    size: 60,
                    color: Color(0xFF42A769),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your cart is empty',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Items you add to your cart will show up here',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        final isAllSelected = cartItems.isNotEmpty && cartItems.every((item) => item['selected'] == true);
        int subtotal = 0;
        int selectedCount = 0;
        for (var item in cartItems) {
          if (item['selected'] == true) {
            subtotal += (item['price'] as int) * (item['quantity'] as int);
            selectedCount++;
          }
        }
        int total = subtotal + (selectedCount == 0 ? 0 : _deliveryFee);

        return Column(
          children: [
            // Minimal Header Bar: My Cart + Select All
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Cart',
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _toggleSelectAll(isAllSelected),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: isAllSelected ? const Color(0xFF185B3A) : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isAllSelected ? const Color(0xFF185B3A) : Colors.grey.shade400,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: isAllSelected ? Colors.white : Colors.transparent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Select all ($selectedCount/${cartItems.length})',
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                itemCount: cartItems.length,
                separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  final isSelected = item['selected'] as bool;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        // Selection Checkbox
                        GestureDetector(
                          onTap: () => _toggleSelectItem(index),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF185B3A) : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF185B3A) : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 12,
                                color: isSelected ? Colors.white : Colors.transparent,
                              ),
                            ),
                          ),
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 64,
                            width: 64,
                            child: Image.network(
                              item['image'] as String,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: const Color(0xFFF8FAFC),
                                child: const Icon(Icons.broken_image_rounded, color: Colors.grey, size: 20),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['title'] as String,
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _removeItem(index),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: Colors.grey.shade400,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['unit'] as String,
                                style: GoogleFonts.outfit(
                                  fontSize: 11.5,
                                  color: const Color(0xFF94A3B8),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatCurrency((item['price'] as int) * (item['quantity'] as int)),
                                    style: GoogleFonts.outfit(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF185B3A),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _decrementQuantity(index),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            child: Icon(
                                              Icons.remove_rounded,
                                              size: 14,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          child: Text(
                                            '${item['quantity']}',
                                            style: GoogleFonts.outfit(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => _incrementQuantity(index),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            child: Icon(
                                              Icons.add_rounded,
                                              size: 14,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                      ),
                      Text(
                        _formatCurrency(subtotal),
                        style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Delivery Fee',
                        style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                      ),
                      Text(
                        _formatCurrency(selectedCount == 0 ? 0 : _deliveryFee),
                        style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                        onPressed: selectedCount > 0
                            ? () {
                                final isLoggedIn = ref.read(authRepositoryProvider).isLoggedIn;
                                if (!isLoggedIn) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const AuthPage()),
                                  );
                                } else {
                                  final selectedItems =
                                      cartItems.where((item) => item['selected'] == true).toList();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CheckoutSummaryPage(
                                        items: selectedItems,
                                        deliveryFee: _deliveryFee,
                                      ),
                                    ),
                                  ).then((value) {
                                    if (value == true) {
                                      _fetchCartItems();
                                    }
                                  });
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF185B3A),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Proceed to Order',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
