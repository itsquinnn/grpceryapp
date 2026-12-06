import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationState extends ChangeNotifier {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 'notif-1',
      'title': 'Order #DOV-88219 Out for Delivery',
      'body': 'Your order has been picked up by rider Bikash and is on the way!',
      'created_at': '5 mins ago',
      'is_read': false,
    },
    {
      'id': 'notif-2',
      'title': 'Product Submission Approved!',
      'body': 'Your item "Organic Wild Himalayan Honey" has been approved and listed live in the store!',
      'created_at': '1 hour ago',
      'is_read': false,
    },
  ];

  int _unreadCount = 2;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  void fetchUnreadCount() {
    _unreadCount = _notifications.where((n) => n['is_read'] == false).length;
    notifyListeners();
  }

  void setUnreadCount(int count) {
    _unreadCount = count < 0 ? 0 : count;
    notifyListeners();
  }

  void decrement() {
    if (_unreadCount > 0) {
      _unreadCount--;
      notifyListeners();
    }
  }

  void markAllRead() => markAllAsRead();

  void markAllAsRead() {
    for (final n in _notifications) {
      n['is_read'] = true;
    }
    _unreadCount = 0;
    notifyListeners();
  }
}

final notificationStateProvider = ChangeNotifierProvider<NotificationState>((ref) {
  return NotificationState();
});
