import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/auth/providers/authRepository.dart';

/// Repository for Administrative order management and status transitions.
class OrderRepository {
  OrderRepository([AuthRepository? authRepository]);

  /// Fetches store orders with optional status filter, pagination, and sorting.
  Future<List<Map<String, dynamic>>> fetchOrders({
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    var list = AdminMockData.orders.map((o) => Map<String, dynamic>.from(o)).toList();
    if (status != null && status.isNotEmpty && status != 'All') {
      final target = status.toLowerCase();
      list = list.where((o) => (o['status'] ?? '').toString().toLowerCase() == target).toList();
    }
    if (offset >= list.length) return [];
    return list.skip(offset).take(limit).toList();
  }

  /// Updates the status of an existing order (e.g. Processing, Out for Delivery, Delivered, Cancelled).
  Future<bool> updateOrderStatus(dynamic orderId, String newStatus) async {
    for (final order in AdminMockData.orders) {
      if (order['id'].toString() == orderId.toString()) {
        order['status'] = newStatus;
        return true;
      }
    }
    return false;
  }
}

// Retain alias for backward compatibility
typedef AdminOrderRepository = OrderRepository;
