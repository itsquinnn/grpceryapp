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
        'customer_name': 'Ramesh Thapa',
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

  static int _totalAccumulatedRs = 2450;
  static int _codDueToOfficeRs = 540;
  static final List<Map<String, String>> _payoutHistory = [
    {
      'title': 'Weekly Payout • Nov 24–30',
      'subtitle': 'Credited via eSewa • 1 Dec 2026',
      'amount': '+Rs 2,450',
      'type': 'payout',
    },
    {
      'title': 'Weekly Payout • Nov 17–23',
      'subtitle': 'Credited via eSewa • 24 Nov 2026',
      'amount': '+Rs 1,950',
      'type': 'payout',
    },
  ];

  int get totalAccumulatedRs => _totalAccumulatedRs;
  int get codDueToOfficeRs => _codDueToOfficeRs;
  List<Map<String, String>> get payoutHistory =>
      List<Map<String, String>>.from(_payoutHistory);

  int _parseOrderAmountRs(Map<String, dynamic> ord) {
    final totalPaise = ord['total_paise'];
    if (totalPaise is num && totalPaise > 0) return (totalPaise / 100).round();
    final raw = (ord['total_price'] ?? '').toString();
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  Future<bool> performAction(String orderId, String action, {String? notes}) async {
    if (action == 'deliver') {
      _totalAccumulatedRs += 50;
      final active = (_mockDashboard['activeOrders'] as List?) ?? [];
      final matched = active.cast<Map<String, dynamic>>().where(
            (o) => o['id']?.toString() == orderId,
          );
      final ord = matched.isNotEmpty ? matched.first : <String, dynamic>{};
      final payment = (ord['payment_method'] ?? 'cash').toString().toLowerCase();
      if (!payment.contains('esewa')) {
        final codRs = _parseOrderAmountRs(ord);
        if (codRs > 0) {
          _codDueToOfficeRs += codRs;
          final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
          _payoutHistory.insert(0, {
            'title': 'COD Collected • Order #$shortId',
            'subtitle': 'Added to Office COD payable',
            'amount': '+Rs $codRs',
            'type': 'cod_collected',
          });
        }
      }
    }
    return true;
  }

  Future<void> settleCodWithOffice() async {
    if (_codDueToOfficeRs <= 0) return;
    final settled = _codDueToOfficeRs;
    _codDueToOfficeRs = 0;
    _payoutHistory.insert(0, {
      'title': 'COD Paid at Office',
      'subtitle': 'Settled today • Verified',
      'amount': 'Rs $settled',
      'type': 'cod',
    });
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

  static final List<Map<String, dynamic>> _leaveRequests = [
    {
      'id': 'leave-demo-1',
      'partner_id': 'driver_123',
      'partner_name': 'Bikash Shrestha',
      'from_date': '2026-11-18T00:00:00.000',
      'to_date': '2026-11-19T00:00:00.000',
      'reason': 'Family wedding ceremony in Pokhara',
      'status': 'approved',
      'approved_by': 'Dovan Admin',
      'created_at': '2026-11-15T09:30:00.000',
    },
    {
      'id': 'leave-demo-2',
      'partner_id': 'driver_123',
      'partner_name': 'Bikash Shrestha',
      'from_date': '2026-11-02T00:00:00.000',
      'to_date': '2026-11-02T00:00:00.000',
      'reason': 'Bike servicing and medical checkup',
      'status': 'approved',
      'approved_by': 'Dovan Admin',
      'created_at': '2026-10-30T11:00:00.000',
    },
  ];

  Future<List<Map<String, dynamic>>> fetchLeaveRequests({String? partnerId}) async {
    if (partnerId == null) return List<Map<String, dynamic>>.from(_leaveRequests);
    return _leaveRequests
        .where((l) => l['partner_id'] == partnerId)
        .map((l) => Map<String, dynamic>.from(l))
        .toList();
  }

  Future<Map<String, dynamic>> submitLeaveRequest({
    required String partnerId,
    required String partnerName,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) async {
    final entry = <String, dynamic>{
      'id': 'leave-${DateTime.now().millisecondsSinceEpoch}',
      'partner_id': partnerId,
      'partner_name': partnerName,
      'from_date': fromDate.toIso8601String(),
      'to_date': toDate.toIso8601String(),
      'reason': reason,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    };
    _leaveRequests.insert(0, entry);
    return entry;
  }

  Future<bool> updateLeaveStatus(String leaveId, String status) async {
    final idx = _leaveRequests.indexWhere((l) => l['id'] == leaveId);
    if (idx == -1) return false;
    _leaveRequests[idx]['status'] = status;
    return true;
  }

  bool isPartnerOnApprovedLeave(String partnerId, [DateTime? date]) {
    final target = date ?? DateTime.now();
    final day = DateTime(target.year, target.month, target.day);
    return _leaveRequests.any((l) {
      final pid = l['partner_id']?.toString() ?? '';
      final matchesPartner = pid == partnerId ||
          (partnerId == 'dp-1' && pid == 'driver_123') ||
          (partnerId == 'driver_123' && pid == 'dp-1');
      if (!matchesPartner || l['status'] != 'approved') return false;
      final from = DateTime.tryParse(l['from_date']?.toString() ?? '');
      final to = DateTime.tryParse(l['to_date']?.toString() ?? '');
      if (from == null || to == null) return false;
      final fromDay = DateTime(from.year, from.month, from.day);
      final toDay = DateTime(to.year, to.month, to.day);
      return !day.isBefore(fromDay) && !day.isAfter(toDay);
    });
  }

  Future<bool> assignDeliveryPartner(String orderId, String partnerId) async {
    if (isPartnerOnApprovedLeave(partnerId)) {
      return false;
    }
    return true;
  }

  Future<List<Map<String, dynamic>>> fetchAvailableDeliveryPartners() async {
    return [
      {
        'id': 'dp-1',
        'full_name': 'Bikash Shrestha',
        'phone': '+977 9801234567',
        'status': isPartnerOnApprovedLeave('dp-1') ? 'on_leave' : 'online',
        'on_leave': isPartnerOnApprovedLeave('dp-1'),
        'rating': 4.9,
      },
      {
        'id': 'dp-2',
        'full_name': 'Suman Thapa',
        'phone': '+977 9801112233',
        'status': isPartnerOnApprovedLeave('dp-2') ? 'on_leave' : 'online',
        'on_leave': isPartnerOnApprovedLeave('dp-2'),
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
