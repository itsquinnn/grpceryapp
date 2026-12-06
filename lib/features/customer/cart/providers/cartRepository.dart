import 'package:app/features/auth/providers/authRepository.dart';

class CartRepository {
  CartRepository([AuthRepository? authRepository]);

  static final List<Map<String, dynamic>> _mockCart = [
    {
      'id': 'cart-1',
      'product_id': 'prd-1',
      'title': 'Fresh Red Strawberries',
      'image_url': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
      'price_paise': 18000,
      'unit': '250 g',
      'quantity': 2,
    },
    {
      'id': 'cart-2',
      'product_id': 'prd-3',
      'title': 'Fresh Hass Avocados',
      'image_url': 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=80',
      'price_paise': 24000,
      'unit': '2 pcs',
      'quantity': 1,
    },
  ];

  Future<List<dynamic>> fetchCartItems(String userId) async {
    return _mockCart;
  }

  Future<void> updateQuantity(String cartItemId, int newQuantity) async {
    for (final item in _mockCart) {
      if (item['id'] == cartItemId) {
        item['quantity'] = newQuantity;
      }
    }
  }

  Future<void> removeItem(String cartItemId) async {
    _mockCart.removeWhere((item) => item['id'] == cartItemId);
  }

  Future<bool> addToCart(String userId, String productId, int quantity) async {
    _mockCart.add({
      'id': 'cart_${DateTime.now().millisecondsSinceEpoch}',
      'product_id': productId,
      'title': 'Fresh Product Item',
      'image_url': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=500&q=80',
      'price_paise': 12000,
      'unit': '1 kg',
      'quantity': quantity,
    });
    return true;
  }
}
