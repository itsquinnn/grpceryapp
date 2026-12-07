import 'dart:typed_data';

class SubmissionRepository {
  static final List<Map<String, dynamic>> _mockSubmissions = [
    {
      'id': 'sub-101',
      'title': 'Organic Wild Himalayan Honey',
      'description': 'Pure raw wildflower honey harvested from mountain hives.',
      'price_paise': 28000,
      'original_price_paise': 35000,
      'unit': '500 g',
      'stock_quantity': 25,
      'product_code': 'DOV-PRD-HONEY1',
      'approval_status': 'approved',
      'is_active': true,
      'pickup_address': 'Baneshwor, Kathmandu',
      'pickup_phone': '+977 9801234567',
      'image_url':
          'https://images.unsplash.com/photo-1587049352847-4a222e784d38?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': 'sub-102',
      'title': 'Fresh Organic Avocados',
      'description': 'Rich and buttery Hass avocados.',
      'price_paise': 24000,
      'original_price_paise': 28000,
      'unit': '2 pcs',
      'stock_quantity': 0,
      'product_code': 'DOV-PRD-AVO102',
      'approval_status': 'approved',
      'is_active': false,
      'pickup_address': 'Thamel, Kathmandu',
      'pickup_phone': '+977 9801234567',
      'image_url':
          'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': 'sub-103',
      'title': 'Handcrafted Almond Cookie Pack',
      'description': 'Baked fresh with whole California almonds.',
      'price_paise': 18000,
      'original_price_paise': 22000,
      'unit': '1 pack',
      'stock_quantity': 20,
      'product_code': 'DOV-PRD-COOKIE3',
      'approval_status': 'pending',
      'is_active': false,
      'pickup_address': 'Koteshwor, Kathmandu',
      'pickup_phone': '+977 9801234567',
      'image_url':
          'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=500&q=80',
    },
    {
      'id': 'sub-104',
      'title': 'Homemade Chili Pickle Jar',
      'description': 'Traditional Nepali spicy chili achar.',
      'price_paise': 15000,
      'original_price_paise': 18000,
      'unit': '300 g',
      'stock_quantity': 12,
      'product_code': 'DOV-PRD-ACHAR4',
      'approval_status': 'not_approved',
      'is_active': false,
      'pickup_address': 'Patan, Lalitpur',
      'pickup_phone': '+977 9801234567',
      'image_url':
          'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=500&q=80',
    },
  ];

  Future<List<Map<String, dynamic>>> fetchProducts(
    Map<String, String> headers,
  ) async {
    return _mockSubmissions;
  }

  Future<List<Map<String, dynamic>>> fetchMySubmissions(
    Map<String, String> headers, {
    String status = 'all',
  }) async {
    if (status == 'all') return _mockSubmissions;
    return _mockSubmissions.where((s) => s['approval_status'] == status).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    return [
      {'id': 'cat-1', 'name': 'Fresh Vegetables', 'label': 'Fresh Vegetables'},
      {'id': 'cat-2', 'name': 'Organic Fruits', 'label': 'Organic Fruits'},
      {'id': 'cat-3', 'name': 'Dairy & Eggs', 'label': 'Dairy & Eggs'},
      {'id': 'cat-4', 'name': 'Bakery & Snacks', 'label': 'Bakery & Snacks'},
    ];
  }

  Future<String?> uploadProductImage(
    Map<String, String> headers,
    Uint8List bytes,
    String fileName,
  ) async {
    return 'https://images.unsplash.com/photo-1587049352847-4a222e784d38?auto=format&fit=crop&w=500&q=80';
  }

  Future<Map<String, dynamic>?> submitProductForApproval(
    Map<String, String> headers,
    Map<String, dynamic> productData,
  ) async {
    final newSub = {
      'id': 'sub-${DateTime.now().millisecondsSinceEpoch}',
      'approval_status': 'pending',
      'is_active': false,
      'product_code': 'AERO-PRD-${DateTime.now().millisecond}',
      ...productData,
    };
    _mockSubmissions.insert(0, newSub);
    return {'product': newSub};
  }

  Future<bool> updateProduct(
    Map<String, String> headers,
    String productId,
    Map<String, dynamic> productData,
  ) async {
    for (final s in _mockSubmissions) {
      if (s['id'] == productId) {
        s.addAll(productData);
      }
    }
    return true;
  }

  Future<bool> processApprovalAction(
    Map<String, String> headers, {
    required String productId,
    required String action,
    String? pickupTime,
    String? adminNotes,
    String? rejectionReason,
  }) async {
    for (final s in _mockSubmissions) {
      if (s['id'] == productId) {
        if (action == 'schedule_pickup') {
          s['approval_status'] = 'scheduled_for_pickup';
          if (pickupTime != null) s['pickup_time'] = pickupTime;
        } else if (action == 'list_in_store') {
          s['approval_status'] = 'listed';
          s['is_active'] = true;
        } else if (action == 'reject') {
          s['approval_status'] = 'rejected';
          s['is_active'] = false;
          if (rejectionReason != null) s['rejection_reason'] = rejectionReason;
        }
      }
    }
    return true;
  }

  Future<bool> deleteProduct(
    Map<String, String> headers,
    String productId,
  ) async {
    _mockSubmissions.removeWhere((s) => s['id'] == productId);
    return true;
  }
}
