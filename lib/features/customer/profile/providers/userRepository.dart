import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserRepository {
  static final Map<String, dynamic> _mockProfile = {
    'id': '1ff6c3d4-23f8-4868-826a-0d0964d8009b',
    'name': 'Cherry Admin',
    'username': 'cherry',
    'email': 'admin@dovan.com',
    'phone': '+977 9801234567',
    'gender': 'Male',
    'role': 'admin',
    'profile_image':
        'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=120&q=80',
  };

  static final List<Map<String, dynamic>> _mockAddresses = [
    {
      'id': 'addr-1',
      'label': 'Home',
      'name': 'Cherry Admin',
      'street': 'Baneshwor, Kathmandu',
      'details': 'House #42, Main Road',
      'phone': '+977 9801234567',
      'is_default': true,
      'latitude': 27.6915,
      'longitude': 85.3420,
    },
    {
      'id': 'addr-2',
      'label': 'Work',
      'name': 'Cherry Admin',
      'street': 'Thamel, Kathmandu',
      'details': 'Dovan Tech Hub, Floor 3',
      'phone': '+977 9801234567',
      'is_default': false,
      'latitude': 27.7172,
      'longitude': 85.3240,
    },
  ];

  static final Map<String, dynamic> _mockStats = {
    'points': 450,
    'totalOrders': 12,
    'tier': 'Gold Member',
    'pointsLastUpdatedAt': DateTime.now().toIso8601String(),
  };

  Future<Map<String, dynamic>> fetchMyProfile(Map<String, String> headers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('current_user');
      if (raw != null) {
        final stored = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        return {..._mockProfile, ...stored};
      }
    } catch (_) {}
    return _mockProfile;
  }

  Future<bool> updateProfile(
    Map<String, String> headers,
    Map<String, dynamic> updates,
  ) async {
    _mockProfile.addAll(updates);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('current_user');
      if (raw != null) {
        final stored = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        stored.addAll(updates);
        await prefs.setString('current_user', jsonEncode(stored));
      }
    } catch (_) {}
    return true;
  }

  Future<String?> uploadAvatar(
    Map<String, String> headers,
    List<int> bytes,
    String filename,
  ) async {
    return _mockProfile['profile_image']?.toString();
  }

  List<Map<String, dynamic>> getInMemoryAddresses() => _mockAddresses;

  Future<bool> hasAddressCache() async => _mockAddresses.isNotEmpty;

  Future<List<Map<String, dynamic>>> getCachedAddresses() async => _mockAddresses;

  Future<List<Map<String, dynamic>>> fetchAddresses(
    Map<String, String> headers,
  ) async =>
      _mockAddresses;

  Future<Map<String, dynamic>?> getSelectedAddress() async {
    if (_mockAddresses.isEmpty) return null;
    return _mockAddresses.firstWhere(
      (a) => a['is_default'] == true,
      orElse: () => _mockAddresses.first,
    );
  }

  Future<bool> setSelectedAddress(Map<String, dynamic> addr) async {
    for (final a in _mockAddresses) {
      a['is_default'] = (a['id'] == addr['id']);
    }
    return true;
  }

  Future<bool> saveAddress(
    Map<String, String> headers,
    Map<String, dynamic> addressData,
  ) async {
    if (addressData['is_default'] == true) {
      for (final a in _mockAddresses) {
        a['is_default'] = false;
      }
    }
    _mockAddresses.insert(0, {
      'id': 'addr_${DateTime.now().millisecondsSinceEpoch}',
      ...addressData,
    });
    return true;
  }

  Future<bool> addAddress(
    Map<String, String> headers,
    Map<String, dynamic> addressData,
  ) async {
    return saveAddress(headers, addressData);
  }

  Future<bool> updateAddress(
    Map<String, String> headers,
    String addressId,
    Map<String, dynamic> updates,
  ) async {
    final idx = _mockAddresses.indexWhere((a) => a['id'] == addressId);
    if (idx == -1) return false;
    _mockAddresses[idx] = {
      ..._mockAddresses[idx],
      ...updates,
    };
    return true;
  }

  Future<bool> deleteAddress(
    Map<String, String> headers,
    String addressId,
  ) async {
    _mockAddresses.removeWhere((a) => a['id'] == addressId);
    return true;
  }

  Future<Map<String, dynamic>?> getCachedStats() async {
    return Map<String, dynamic>.from(_mockStats);
  }

  Future<Map<String, dynamic>> fetchStats(Map<String, String> headers) async {
    return Map<String, dynamic>.from(_mockStats);
  }
}
