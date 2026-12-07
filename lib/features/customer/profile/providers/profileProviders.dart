import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// ── Settings ──
final settingsPushNotificationsProvider = StateProvider.autoDispose<bool>((ref) => true);

// ── Payment Methods ──
final paymentMethodsSelectedProvider =
    StateProvider.autoDispose<String>((ref) => 'Cash on Delivery');

// ── Add Address ──
final addAddressLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);

// ── Saved Addresses ──
final savedAddressesListProvider =
    StateProvider.autoDispose<List<Map<String, dynamic>>>((ref) => []);
final savedAddressesLoadingProvider = StateProvider.autoDispose<bool>((ref) => true);

// ── Personal Info & Edit Profile ──
final personalInfoStateProvider =
    StateProvider.autoDispose<Map<String, dynamic>>((ref) => {});
final editProfileStateProvider =
    StateProvider.autoDispose<Map<String, dynamic>>((ref) => {});
final editProfileLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);
final editProfileAvatarProvider = StateProvider.autoDispose<XFile?>((ref) => null);
