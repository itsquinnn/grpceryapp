import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/auth/providers/authRepository.dart';

class FavoritesState extends ChangeNotifier {
  final AuthRepository _authRepository;

  FavoritesState(this._authRepository);

  List<Map<String, dynamic>> _favorites = [
    {
      'product_id': 'prd-1',
      'product': {
        'id': 'prd-1',
        'title': 'Fresh Red Strawberries',
        'name': 'Fresh Red Strawberries',
        'price': '180',
        'original_price': '220',
        'price_paise': 18000,
        'original_price_paise': 22000,
        'unit': '250 g',
        'image': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
        'image_url': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
        'avg_rating': 4.9,
        'review_count': 38,
        'stock_quantity': 45,
      },
    },
  ];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(dynamic productId) {
    if (productId == null) return false;
    final idStr = productId.toString();
    return _favorites.any((f) {
      final prodId = (f['product_id'] ?? f['product']?['id'] ?? f['id'] ?? '').toString();
      return prodId == idStr;
    });
  }

  Future<void> fetchFavorites() async {
    if (!_authRepository.isLoggedIn) {
      _favorites = [];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> toggleFavorite(dynamic productId, [Map<String, dynamic>? productDetails]) async {
    if (productId == null) return false;
    final idStr = productId.toString();
    if (isFavorite(idStr)) {
      return removeFavorite(idStr);
    } else {
      return addFavorite(idStr, productDetails);
    }
  }

  Future<bool> addFavorite(String productId, [Map<String, dynamic>? productDetails]) async {
    if (!_authRepository.isLoggedIn) return false;

    if (!isFavorite(productId)) {
      _favorites = [
        {
          'product_id': productId,
          'product': productDetails ??
              {
                'id': productId,
                'title': 'Favorite Product',
              },
        },
        ..._favorites,
      ];
      notifyListeners();
    }
    return true;
  }

  Future<bool> removeFavorite(String productId) async {
    if (!_authRepository.isLoggedIn) return false;

    _favorites = _favorites.where((f) {
      final prodId = (f['product_id'] ?? f['product']?['id'] ?? f['id'] ?? '').toString();
      return prodId != productId;
    }).toList();
    notifyListeners();
    return true;
  }
}

final favoritesStateProvider = ChangeNotifierProvider<FavoritesState>((ref) {
  return FavoritesState(ref.watch(authRepositoryProvider));
});
