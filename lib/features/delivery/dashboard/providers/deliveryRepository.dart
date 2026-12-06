import 'package:app/features/auth/providers/authRepository.dart';

class DeliveryRepository {
  DeliveryRepository([AuthRepository? authRepository]);

  static final Map<String, dynamic> _mockDashboard = {
    'stats': {
      'completedDeliveries': 14,
      'todayEarnings': 2400,
      'shiftHours': '6.5 hrs',
      'rating': 4.9,
      'isOnline': true,
    },
    'activeOrders': [
      {
        'id': 'DOV-88219',
        'store': 'Dovan Supermarket',
        'status': 'Out for Delivery',
        'customer_name': 'Valued Customer',
        'customer_phone': '+977 9801234567',
        'delivery_address': 'House #42, Baneshwor, Kathmandu',
        'total_price': 'Rs 480',
        'item_count': 3,
      },
    ],
  };

  Future<Map<String, dynamic>> fetchDashboardData() async {
    return _mockDashboard;
  }

  Future<bool> toggleOnlineStatus(bool isOnline) async {
    (_mockDashboard['stats'] as Map)['isOnline'] = isOnline;
    return true;
  }

  Future<bool> performOrderAction(String orderId, String action) async {
    return true;
  }

  Future<bool> performAction(String orderId, String action, {String? notes}) async {
    return true;
  }

  static final List<Map<String, dynamic>> _mockShifts = [
    {
      'id': 'shift-1',
      'status': 'active',
      'clock_in_at': DateTime.now().subtract(const Duration(hours: 2, minutes: 15)).toIso8601String(),
      'clock_out_at': null,
      'total_minutes': 135,
    },
    {
      'id': 'shift-2',
      'status': 'completed',
      'clock_in_at': DateTime.now().subtract(const Duration(days: 1, hours: 6)).toIso8601String(),
      'clock_out_at': DateTime.now().subtract(const Duration(days: 1, hours: 1, minutes: 30)).toIso8601String(),
      'total_minutes': 270,
    },
    {
      'id': 'shift-3',
      'status': 'completed',
      'clock_in_at': DateTime.now().subtract(const Duration(days: 2, hours: 8)).toIso8601String(),
      'clock_out_at': DateTime.now().subtract(const Duration(days: 2, hours: 3)).toIso8601String(),
      'total_minutes': 300,
    },
  ];

  Future<bool> assignDeliveryPartner(String orderId, String partnerId) async {
    return true;
  }

  Future<List<Map<String, dynamic>>> fetchAvailableDeliveryPartners() async {
    return [
      {
        'id': 'dp-1',
        'full_name': 'Bikash Shrestha',
        'phone': '+977 9801234567',
        'status': 'online',
        'rating': 4.9,
      },
      {
        'id': 'dp-2',
        'full_name': 'Suman Thapa',
        'phone': '+977 9801112233',
        'status': 'online',
        'rating': 4.8,
      },
    ];
  }

  Future<Map<String, dynamic>?> fetchProfile() async {
    return {
      'partner': {
        'id': 'driver_123',
        'full_name': 'Bikash Shrestha',
        'email': 'driver@dovan.com',
        'phone': '+977 9801234567',
        'vehicle_type': 'bike',
        'status': 'online',
        'completed_deliveries_count': 148,
        'total_earned_paise': 245000,
        'rating': 4.9,
        'profile_image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=120&q=80',
      },
      'active_shift': {
        'id': 'shift-1',
        'hours': '6.5',
      },
    };
  }

  Future<Map<String, dynamic>?> fetchReviews() async {
    return {
      'overall_rating': 4.9,
      'reviews': [
        {
          'id': 'rev-1',
          'customer_name': 'Aarav Sharma',
          'rating': 5,
          'comment': 'Super fast delivery! Delivered in under 12 minutes.',
          'review_text': 'Super fast delivery! Delivered in under 12 minutes.',
          'created_at': '2 hours ago',
        },
        {
          'id': 'rev-2',
          'customer_name': 'Priya Adhikari',
          'rating': 5,
          'comment': 'Very polite rider and handled fresh fruits carefully.',
          'review_text': 'Very polite rider and handled fresh fruits carefully.',
          'created_at': 'Yesterday',
        },
      ],
    };
  }

  Future<Map<String, dynamic>?> fetchLeaderboard() async {
    return {
      'leaderboard': [
        {
          'rank': 1,
          'id': 'driver_123',
          'full_name': 'Bikash Shrestha',
          'completed_deliveries_count': 148,
          'rating': 4.9,
          'is_me': true,
        },
        {
          'rank': 2,
          'id': 'dp-2',
          'full_name': 'Suman Thapa',
          'completed_deliveries_count': 132,
          'rating': 4.8,
          'is_me': false,
        },
        {
          'rank': 3,
          'id': 'dp-3',
          'full_name': 'Roshan Gurung',
          'completed_deliveries_count': 119,
          'rating': 4.7,
          'is_me': false,
        },
      ],
      'my_rank': {
        'rank': 1,
        'full_name': 'Bikash Shrestha',
        'completed_deliveries_count': 148,
        'rating': 4.9,
      },
      'total_riders': 10,
    };
  }

  Future<bool> updateStatus(String status, {double? lat, double? lng}) async {
    return true;
  }

  Future<Map<String, dynamic>?> fetchOrders() async {
    return {
      'pending_assignments': [
        {
          'id': 'DOV-88225',
          'store': 'Dovan Supermarket',
          'status': 'assigned',
          'customer_name': 'Sita Karki',
          'customer_phone': '+977 9841223344',
          'delivery_address': 'Patan Durbar Square, Lalitpur',
          'total_price': 'Rs 720',
          'item_count': 5,
        },
      ],
      'active_orders': _mockDashboard['activeOrders'],
      'completed_today': [
        {
          'id': 'DOV-88210',
          'store': 'Dovan Supermarket',
          'status': 'delivered',
          'customer_name': 'Aarav Sharma',
          'customer_phone': '+977 9809876543',
          'delivery_address': 'Lazimpat, Kathmandu',
          'total_price': 'Rs 540',
          'item_count': 4,
        },
      ],
    };
  }

  Future<Map<String, dynamic>?> fetchShifts() async {
    final totalMins = _mockShifts.fold<int>(
      0,
      (sum, s) => sum + ((s['total_minutes'] as num?)?.toInt() ?? 0),
    );
    return {
      'shifts': List<Map<String, dynamic>>.from(_mockShifts),
      'total_hours': double.parse((totalMins / 60).toStringAsFixed(1)),
    };
  }

  Future<bool> clockIn() async {
    _mockShifts.insert(0, {
      'id': 'shift_${DateTime.now().millisecondsSinceEpoch}',
      'status': 'active',
      'clock_in_at': DateTime.now().toIso8601String(),
      'clock_out_at': null,
      'total_minutes': 0,
    });
    return true;
  }

  Future<bool> clockOut() async {
    final now = DateTime.now();
    for (final shift in _mockShifts) {
      if (shift['status'] == 'active') {
        shift['status'] = 'completed';
        shift['clock_out_at'] = now.toIso8601String();
        final inTime = DateTime.tryParse(shift['clock_in_at']?.toString() ?? '');
        if (inTime != null) {
          shift['total_minutes'] = now.difference(inTime).inMinutes;
        }
      }
    }
    return true;
  }
}
