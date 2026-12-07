import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeSectionConfig {
  final String id;
  final String title;
  final String subtitle;
  final String type; // 'banners' | 'categories' | 'products' | 'offers_banner'
  final bool isVisible;
  final bool isCustom;
  final List<String> productIds;

  const HomeSectionConfig({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.isVisible = true,
    this.isCustom = false,
    this.productIds = const [],
  });

  HomeSectionConfig copyWith({
    String? title,
    String? subtitle,
    bool? isVisible,
    List<String>? productIds,
  }) {
    return HomeSectionConfig(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type,
      isVisible: isVisible ?? this.isVisible,
      isCustom: isCustom,
      productIds: productIds ?? this.productIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'type': type,
        'isVisible': isVisible,
        'isCustom': isCustom,
        'productIds': productIds,
      };

  factory HomeSectionConfig.fromJson(Map<String, dynamic> json) {
    return HomeSectionConfig(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      type: (json['type'] ?? 'products').toString(),
      isVisible: json['isVisible'] != false,
      isCustom: json['isCustom'] == true,
      productIds: (json['productIds'] is List)
          ? (json['productIds'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}

const List<HomeSectionConfig> defaultHomeSections = [
  HomeSectionConfig(
    id: 'banners',
    title: 'Promotional Banners',
    subtitle: 'Top carousel deals & announcements',
    type: 'banners',
  ),
  HomeSectionConfig(
    id: 'categories',
    title: 'Categories',
    subtitle: 'Shop by category horizontal strip',
    type: 'categories',
  ),
  HomeSectionConfig(
    id: 'todays_choice',
    title: "Today's Picks",
    subtitle: 'Featured daily picks for customers',
    type: 'products',
  ),
  HomeSectionConfig(
    id: 'special_deal',
    title: 'Special Deal',
    subtitle: 'Discounted & promotional items',
    type: 'products',
  ),
  HomeSectionConfig(
    id: 'offers_banner',
    title: 'Offers Banner',
    subtitle: 'Mid-page promotional callout banner',
    type: 'offers_banner',
  ),
  HomeSectionConfig(
    id: 'popular_items',
    title: 'Popular Items',
    subtitle: 'Best-selling customer favorites',
    type: 'products',
  ),
  HomeSectionConfig(
    id: 'explore_all',
    title: 'Explore All Products',
    subtitle: 'Full remaining catalog section',
    type: 'products',
  ),
];

class HomeLayoutConfigNotifier extends StateNotifier<List<HomeSectionConfig>> {
  static const _prefsKey = 'admin_home_layout_config_v1';

  HomeLayoutConfigNotifier() : super(defaultHomeSections) {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List && decoded.isNotEmpty) {
        final loaded = decoded
            .whereType<Map>()
            .map((m) => HomeSectionConfig.fromJson(Map<String, dynamic>.from(m)))
            .where((s) => s.id.isNotEmpty)
            .toList();
        if (loaded.isNotEmpty) {
          state = loaded;
        }
      }
    } catch (_) {}
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(state.map((s) => s.toJson()).toList()),
      );
    } catch (_) {}
  }

  void toggleVisibility(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isVisible: !s.isVisible) else s,
    ];
    _saveToPrefs();
  }

  void updateTitle(String id, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(title: trimmed) else s,
    ];
    _saveToPrefs();
  }

  void updateSectionProducts(String id, List<String> productIds) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(productIds: productIds) else s,
    ];
    _saveToPrefs();
  }

  void addCustomSection({
    required String title,
    String subtitle = 'Custom featured products',
    List<String> productIds = const [],
  }) {
    final section = HomeSectionConfig(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Custom featured products' : subtitle.trim(),
      type: 'products',
      isVisible: true,
      isCustom: true,
      productIds: productIds,
    );
    state = [...state, section];
    _saveToPrefs();
  }

  void deleteCustomSection(String id) {
    state = state.where((s) => !(s.isCustom && s.id == id)).toList();
    _saveToPrefs();
  }

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = list;
    _saveToPrefs();
  }

  void resetDefaults() {
    state = defaultHomeSections;
    _saveToPrefs();
  }
}

final homeLayoutConfigProvider =
    StateNotifierProvider<HomeLayoutConfigNotifier, List<HomeSectionConfig>>((ref) {
  return HomeLayoutConfigNotifier();
});
