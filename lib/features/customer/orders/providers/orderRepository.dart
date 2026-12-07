import 'package:app/features/auth/providers/authRepository.dart';

class OrderRepository {
  OrderRepository([AuthRepository? authRepository]);

  static final List<Map<String, dynamic>> _mockCurrentOrders = [
    {
      'id': 'DOV-88219',
      'store': 'Dovan Supermarket',
      'status': 'On the way',
      'total_paise': 48000,
      'delivery_slot': 'Standard Delivery (15 mins)',
      'payment_method': 'Cash on Delivery',
      'created_at': DateTime.now().subtract(const Duration(minutes: 18)).toIso8601String(),
      'order_items': [
        {
          'id': 'oi-1',
          'title_snapshot': 'Fresh Red Strawberries',
          'unit_snapshot': '250 g',
          'quantity': 2,
          'price_paise_snapshot': 18000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
        },
        {
          'id': 'oi-2',
          'title_snapshot': 'Cold Pressed Orange Juice',
          'unit_snapshot': '500 ml',
          'quantity': 1,
          'price_paise_snapshot': 12000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=500&q=80',
        },
      ],
    },
  ];

  static final List<Map<String, dynamic>> _mockPreviousOrders = [
    {
      'id': 'DOV-71029',
      'store': 'Dovan Organic Store',
      'status': 'Delivered',
      'total_paise': 64000,
      'delivery_slot': 'Morning Slot (9 AM)',
      'payment_method': 'Online Payment',
      'created_at': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      'order_items': [
        {
          'id': 'oi-3',
          'title_snapshot': 'Fresh Hass Avocados',
          'unit_snapshot': '2 pcs',
          'quantity': 2,
          'price_paise_snapshot': 24000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=80',
        },
        {
          'id': 'oi-4',
          'title_snapshot': 'Farm Fresh Eggs (Brown)',
          'unit_snapshot': '12 pcs',
          'quantity': 1,
          'price_paise_snapshot': 16000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441?auto=format&fit=crop&w=500&q=80',
        },
      ],
    },
    {
      'id': 'DOV-70984',
      'store': 'Dovan Supermarket',
      'status': 'Delivered',
      'total_paise': 48000,
      'delivery_slot': 'Standard (25–35 mins)',
      'payment_method': 'Cash on Delivery',
      'created_at': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
      'order_items': [
        {
          'id': 'oi-5',
          'title_snapshot': 'Fresh Red Strawberries',
          'unit_snapshot': '250 g',
          'quantity': 2,
          'price_paise_snapshot': 18000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
        },
        {
          'id': 'oi-6',
          'title_snapshot': 'Organic Whole Farm Milk',
          'unit_snapshot': '1 L',
          'quantity': 1,
          'price_paise_snapshot': 12000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=500&q=80',
        },
      ],
    },
    {
      'id': 'DOV-70812',
      'store': 'Dovan Bakery & Fresh',
      'status': 'Cancelled',
      'total_paise': 24000,
      'delivery_slot': 'Evening Slot (5 PM – 8 PM)',
      'payment_method': 'eSewa / Khalti Wallet',
      'created_at': DateTime.now().subtract(const Duration(days: 9)).toIso8601String(),
      'order_items': [
        {
          'id': 'oi-7',
          'title_snapshot': 'Artisanal Sourdough Loaf',
          'unit_snapshot': '450 g',
          'quantity': 1,
          'price_paise_snapshot': 24000,
          'image_url_snapshot': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=500&q=80',
        },
      ],
    },
  ];

  Future<void> cancelOrder(String orderId) async {
    _mockCurrentOrders.removeWhere((o) => o['id'] == orderId);
  }

  Future<void> placeOrder({
    String? addressId,
    required String deliverySlot,
    required String paymentMethod,
    int slotFeePaise = 0,
    double? userLatitude,
    double? userLongitude,
    String? deviceLocationAddress,
    String? destinationAddress,
    double? destinationLatitude,
    double? destinationLongitude,
    List<Map<String, dynamic>>? items,
  }) async {
    final orderId = 'DOV-${10000 + DateTime.now().millisecond}';
    _mockCurrentOrders.insert(0, {
      'id': orderId,
      'store': 'Dovan Express Store',
      'status': 'Pending',
      'total_paise': 52000,
      'delivery_slot': deliverySlot,
      'payment_method': paymentMethod,
      'created_at': DateTime.now().toIso8601String(),
      'order_items': items ??
          [
            {
              'id': 'oi-new',
              'title_snapshot': 'Grocery Items Order',
              'unit_snapshot': '1 pack',
              'quantity': 1,
              'price_paise_snapshot': 52000,
              'image_url_snapshot': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=500&q=80',
            }
          ],
    });
  }

  Future<Map<String, dynamic>?> fetchOrderById(String orderId) async {
    final current = _mockCurrentOrders.firstWhere((o) => o['id'] == orderId, orElse: () => {});
    if (current.isNotEmpty) return current;
    final prev = _mockPreviousOrders.firstWhere((o) => o['id'] == orderId, orElse: () => {});
    if (prev.isNotEmpty) return prev;
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchCurrentOrders(String userId) async {
    return _mockCurrentOrders;
  }

  Future<List<Map<String, dynamic>>> fetchPreviousOrders(String userId) async {
    return _mockPreviousOrders;
  }
}
