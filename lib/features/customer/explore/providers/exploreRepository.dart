import 'dart:convert';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/services/cacheService.dart';

class ExploreRepository {
  List<dynamic> getCachedCategories() {
    return CacheService.get<List>('categories') ?? [];
  }

  Future<List<dynamic>> fetchCategories() async {
    final cached = CacheService.get<List>('categories');

    try {
      final response = await http.get(Uri.parse('${AppConfig.apiUrl}/categories'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['data']?['categories'] ?? data['categories'] ?? [];
        if (list is List) {
          CacheService.set('categories', list);
          return list;
        }
      }
    } catch (_) {}

    return cached ?? (await CacheService.getAsync<List>('categories')) ?? [];
  }

  List<dynamic> getCachedPromotions() {
    return CacheService.get<List>('promotions') ?? [];
  }

  Future<List<dynamic>> fetchPromotions() async {
    final cached = CacheService.get<List>('promotions');
    try {
      final response = await http.get(Uri.parse('${AppConfig.apiUrl}/promotions'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['data']?['promotions'] ?? data['promotions'] ?? [];
        if (list is List) {
          CacheService.set('promotions', list);
          return list;
        }
      }
    } catch (_) {}
    return cached ?? [];
  }

  Future<List<dynamic>> fetchProducts({String? categoryId, String? search}) async {
    final cacheKey = 'products_${categoryId ?? ""}_${search ?? ""}';
    final cached = CacheService.get<List>(cacheKey);

    try {
      String url = '${AppConfig.apiUrl}/products?limit=50';
      if (categoryId != null && categoryId.isNotEmpty) url += '&category_id=$categoryId';
      if (search != null && search.isNotEmpty) url += '&search=$search';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['data']?['products'] ?? data['products'] ?? [];
        if (list is List) {
          CacheService.set(cacheKey, list);
          return list;
        }
      }
    } catch (_) {}
    return cached ?? [];
  }

  Future<Map<String, dynamic>> fetchMyOffers(Map<String, String> headers) async {
    final cached = CacheService.get<Map>('my_offers')?.cast<String, dynamic>();

    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}/promotions/my-offers'),
        headers: headers,
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final fresh = (data['data'] is Map) ? Map<String, dynamic>.from(data['data']) : <String, dynamic>{};
        CacheService.set('my_offers', fresh);
        return fresh;
      }
    } catch (_) {}

    return cached ?? {'active': [], 'used': [], 'expired': []};
  }
}
