import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

class AuthRepository {
  Map<String, dynamic>? currentUser = {
    'id': '1ff6c3d4-23f8-4868-826a-0d0964d8009b',
    'role': 'customer',
    'email': 'customer@dovan.com',
    'username': 'dovan_shopper',
    'name': 'Valued Customer',
    'phone': '+977 9801234567',
    'profile_image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=120&q=80',
  };
  String? sessionToken = 'mock_dovan_session_token_12345';
  final ValueNotifier<Map<String, dynamic>?> authStateNotifier = ValueNotifier<Map<String, dynamic>?>(null);

  Map<String, String> get authHeaders => {
        'Content-Type': 'application/json',
        if (sessionToken != null) 'Authorization': 'Bearer $sessionToken',
      };

  Map<String, String> get multipartAuthHeaders => {
        if (sessionToken != null) 'Authorization': 'Bearer $sessionToken',
      };

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userStr = prefs.getString('current_user');
      final storedToken = prefs.getString('session_token');
      if (userStr != null) {
        currentUser = jsonDecode(userStr);
      }
      if (storedToken != null) {
        sessionToken = storedToken;
      }
      authStateNotifier.value = currentUser;
    } catch (_) {
      authStateNotifier.value = currentUser;
    }
  }

  Future<Map<String, dynamic>?> syncCurrentUser() async {
    return currentUser;
  }

  Future<bool> login(String email, String password) async {
    return true;
  }

  Future<bool> signUp(String email, String password, String name, {String? username}) async {
    currentUser = {
      'id': 'user_${DateTime.now().millisecondsSinceEpoch}',
      'role': 'customer',
      'email': email,
      'username': username ?? email.split('@').first,
      'name': name,
    };
    sessionToken = 'mock_session_${DateTime.now().millisecondsSinceEpoch}';
    authStateNotifier.value = currentUser;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_token', sessionToken!);
    await prefs.setString('current_user', jsonEncode(currentUser));
    return true;
  }

  Future<void> resendOTP(String email) async {}

  Future<bool> checkOTPIsValid(String email, String otp) async {
    return true;
  }

  Future<bool> verifyOTPForSignup(String email, String otp, String phone, String name, String password, {String? referralCode, String? username}) async {
    return signUp(email, password, name, username: username);
  }

  Future<bool> verifyOTPForLogin(String email, String otp) async {
    final emLower = email.trim().toLowerCase();

    if (emLower.contains('admin') || emLower.contains('cherry') || emLower.contains('dovan@123')) {
      currentUser = {
        'id': '1ff6c3d4-23f8-4868-826a-0d0964d8009b',
        'role': 'admin',
        'email': 'admin@dovan.com',
        'username': 'admin',
        'name': 'Dovan Administrator',
        'profile_image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=120&q=80',
      };
    } else if (emLower.contains('driver') || emLower.contains('delivery')) {
      currentUser = {
        'id': 'driver_123',
        'role': 'delivery_man',
        'email': 'driver@dovan.com',
        'username': 'driver_bikash',
        'name': 'Bikash Shrestha',
        'profile_image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=120&q=80',
      };
    } else {
      currentUser = {
        'id': 'cust_${DateTime.now().millisecondsSinceEpoch}',
        'role': 'customer',
        'email': email,
        'username': email.split('@').first,
        'name': 'Valued Customer',
        'profile_image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=120&q=80',
      };
    }

    sessionToken = 'mock_session_${DateTime.now().millisecondsSinceEpoch}';
    authStateNotifier.value = currentUser;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_token', sessionToken!);
    await prefs.setString('current_user', jsonEncode(currentUser));
    return true;
  }

  Future<bool> quickLoginAsRole(String role) async {
    if (role == 'admin') {
      return verifyOTPForLogin('admin@dovan.com', '123456');
    } else if (role == 'delivery' || role == 'delivery_man') {
      return verifyOTPForLogin('driver@dovan.com', '123456');
    }
    return verifyOTPForLogin('customer@dovan.com', '123456');
  }

  Future<bool> loginWithOAuth(dynamic provider) async {
    throw Exception('OAuth not supported');
  }

  Future<bool> sendPasswordResetOTP(String email) async {
    return true;
  }

  Future<bool> verifyOTPAndUpdatePassword(String email, String otp, String newPassword) async {
    return verifyOTPForLogin(email, otp);
  }

  Future<void> logout() async {
    currentUser = null;
    sessionToken = null;
    authStateNotifier.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    await prefs.remove('session_token');
  }

  bool get isLoggedIn => currentUser != null && sessionToken != null;
}
