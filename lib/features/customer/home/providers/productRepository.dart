import 'dart:async';

class ProductRepository {
  static final List<Map<String, dynamic>> _mockCategories = [
    {
      'id': 'cat-1',
      'name': 'Fresh Vegetables',
      'label': 'Fresh Vegetables',
      'image': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=300&q=80',
      'image_url': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=300&q=80',
      'color_hex': '185B3A',
      'subcategories': [
        {'id': 'sub-11', 'name': 'Leafy Greens', 'slug': 'leafy_greens'},
        {'id': 'sub-12', 'name': 'Root Vegetables', 'slug': 'root_vegetables'},
        {'id': 'sub-13', 'name': 'Exotics & Organic', 'slug': 'exotics'},
      ],
    },
    {
      'id': 'cat-2',
      'name': 'Organic Fruits',
      'label': 'Organic Fruits',
      'image': 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=300&q=80',
      'image_url': 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=300&q=80',
      'color_hex': 'D97706',
      'subcategories': [
        {'id': 'sub-21', 'name': 'Citrus & Berries', 'slug': 'citrus_berries'},
        {'id': 'sub-22', 'name': 'Tropical Fruits', 'slug': 'tropical_fruits'},
        {'id': 'sub-23', 'name': 'Apples & Pears', 'slug': 'apples_pears'},
      ],
    },
    {
      'id': 'cat-3',
      'name': 'Dairy & Eggs',
      'label': 'Dairy & Eggs',
      'image': 'https://images.unsplash.com/photo-1628088062854-d1870b4553da?auto=format&fit=crop&w=300&q=80',
      'image_url': 'https://images.unsplash.com/photo-1628088062854-d1870b4553da?auto=format&fit=crop&w=300&q=80',
      'color_hex': '0284C7',
      'subcategories': [
        {'id': 'sub-31', 'name': 'Milk & Cream', 'slug': 'milk_cream'},
        {'id': 'sub-32', 'name': 'Butter & Cheese', 'slug': 'butter_cheese'},
        {'id': 'sub-33', 'name': 'Farm Fresh Eggs', 'slug': 'farm_eggs'},
      ],
    },
    {
      'id': 'cat-4',
      'name': 'Bakery & Snacks',
      'label': 'Bakery & Snacks',
      'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=300&q=80',
      'image_url': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=300&q=80',
      'color_hex': 'E11D48',
      'subcategories': [
        {'id': 'sub-41', 'name': 'Artisanal Breads', 'slug': 'breads'},
        {'id': 'sub-42', 'name': 'Cookies & Biscuits', 'slug': 'cookies'},
        {'id': 'sub-43', 'name': 'Nuts & Seeds', 'slug': 'nuts_seeds'},
      ],
    },
    {
      'id': 'cat-5',
      'name': 'Beverages & Juices',
      'label': 'Beverages & Juices',
      'image': 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=300&q=80',
      'image_url': 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=300&q=80',
      'color_hex': '059669',
      'subcategories': [
        {'id': 'sub-51', 'name': 'Cold Pressed Juices', 'slug': 'pressed_juices'},
        {'id': 'sub-52', 'name': 'Organic Teas & Coffee', 'slug': 'teas_coffee'},
      ],
    },
  ];

  static final List<Map<String, dynamic>> _mockHomeDeals = [
    {
      'id': 'deal-1',
      'title': 'Fresh Organic Harvest',
      'subtitle': 'Up to 25% OFF on Farm Veggies',
      'image_url': 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=800&q=80',
      'code': 'ORGANIC25',
    },
    {
      'id': 'deal-2',
      'title': 'Weekend Fresh Fruit Festival',
      'subtitle': 'Flat 20% OFF on Exotic Fruits',
      'image_url': 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=800&q=80',
      'code': 'FRUIT20',
    },
    {
      'id': 'deal-3',
      'title': 'Dovan Express Delivery Pass',
      'subtitle': 'Free 15-Minute Delivery on All Orders',
      'image_url': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80',
      'code': 'EXPRESSPASS',
    },
  ];

  static final List<Map<String, dynamic>> _mockProducts = [
    {
      'id': 'prd-1',
      'title': 'Fresh Red Strawberries',
      'name': 'Fresh Red Strawberries',
      'price': '180',
      'original_price': '220',
      'price_paise': 18000,
      'original_price_paise': 22000,
      'unit': '250 g',
      'category_id': 'cat-2',
      'subcategory_id': 'sub-21',
      'image': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': true,
      'is_special_deal': true,
      'is_popular': true,
      'avg_rating': 4.9,
      'review_count': 38,
      'stock_quantity': 45,
      'description': 'Hand-picked organic red strawberries direct from high-altitude farm orchards.',
    },
    {
      'id': 'prd-2',
      'title': 'Organic Whole Farm Milk',
      'name': 'Organic Whole Farm Milk',
      'price': '90',
      'original_price': '110',
      'price_paise': 9000,
      'original_price_paise': 11000,
      'unit': '1 L',
      'category_id': 'cat-3',
      'subcategory_id': 'sub-31',
      'image': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': true,
      'is_special_deal': false,
      'is_popular': true,
      'avg_rating': 4.8,
      'review_count': 64,
      'stock_quantity': 80,
      'description': 'Pure, pasteurized farm fresh whole milk packed with protein and vitamins.',
    },
    {
      'id': 'prd-3',
      'title': 'Fresh Hass Avocados',
      'name': 'Fresh Hass Avocados',
      'price': '240',
      'original_price': '290',
      'price_paise': 24000,
      'original_price_paise': 29000,
      'unit': '2 pcs',
      'category_id': 'cat-2',
      'subcategory_id': 'sub-22',
      'image': 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': true,
      'is_special_deal': true,
      'is_popular': true,
      'avg_rating': 4.9,
      'review_count': 42,
      'stock_quantity': 30,
      'description': 'Creamy, rich Hass avocados packed with healthy heart fats.',
    },
    {
      'id': 'prd-4',
      'title': 'Farm Fresh Eggs (Brown)',
      'name': 'Farm Fresh Eggs (Brown)',
      'price': '160',
      'original_price': '190',
      'price_paise': 16000,
      'original_price_paise': 19000,
      'unit': '12 pcs',
      'category_id': 'cat-3',
      'subcategory_id': 'sub-33',
      'image': 'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': false,
      'is_special_deal': true,
      'is_popular': true,
      'avg_rating': 4.7,
      'review_count': 55,
      'stock_quantity': 60,
      'description': 'Free-range brown eggs delivered daily from local eco-farms.',
    },
    {
      'id': 'prd-5',
      'title': 'Artisanal Sourdough Bread',
      'name': 'Artisanal Sourdough Bread',
      'price': '150',
      'original_price': '180',
      'price_paise': 15000,
      'original_price_paise': 18000,
      'unit': '400 g',
      'category_id': 'cat-4',
      'subcategory_id': 'sub-41',
      'image': 'https://images.unsplash.com/photo-1589367920969-ab8e050bbb04?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1589367920969-ab8e050bbb04?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': false,
      'is_special_deal': false,
      'is_popular': true,
      'avg_rating': 4.8,
      'review_count': 29,
      'stock_quantity': 25,
      'description': 'Slow-fermented sourdough bread with a crispy crust and soft texture.',
    },
    {
      'id': 'prd-6',
      'title': 'Cold Pressed Orange Juice',
      'name': 'Cold Pressed Orange Juice',
      'price': '120',
      'original_price': '150',
      'price_paise': 12000,
      'original_price_paise': 15000,
      'unit': '500 ml',
      'category_id': 'cat-5',
      'subcategory_id': 'sub-51',
      'image': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=500&q=80',
      'image_url': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=500&q=80',
      'is_todays_choice': true,
      'is_special_deal': true,
      'is_popular': true,
      'avg_rating': 4.9,
      'review_count': 47,
      'stock_quantity': 40,
      'description': '100% pure squeezed Valencia oranges with zero added sugar or preservatives.',
    },
  ];

  List<dynamic> getCachedCategories() => _mockCategories;
  List<dynamic> getCachedHomeDeals() => _mockHomeDeals;
  List<dynamic> getCachedTodaysChoice() => _mockProducts.where((p) => p['is_todays_choice'] == true).toList();
  List<dynamic> getCachedSpecialDeals() => _mockProducts.where((p) => p['is_special_deal'] == true).toList();
  List<dynamic> getCachedPopularItems() => _mockProducts.where((p) => p['is_popular'] == true).toList();

  Future<List<dynamic>> fetchCategoriesHome() async => _mockCategories;
  Future<List<dynamic>> fetchHomeDeals() async => _mockHomeDeals;
  Future<List<dynamic>> fetchPromotions() async => _mockHomeDeals;
  Future<List<dynamic>> fetchTodaysChoice() async => getCachedTodaysChoice();
  Future<List<dynamic>> fetchSpecialDeals() async => getCachedSpecialDeals();
  Future<List<dynamic>> fetchPopularItems() async => getCachedPopularItems();
  Future<List<dynamic>> fetchOtherItems() async => _mockProducts;
  Future<List<dynamic>> fetchProducts() async => _mockProducts;
  Future<List<dynamic>> fetchCategories() async => _mockCategories;

  Future<Map<String, dynamic>> fetchProductDetailsData(String id) async {
    return {
      'similarItems': _mockProducts.take(3).toList(),
      'youMightAlsoLike': _mockProducts.skip(2).take(3).toList(),
    };
  }

  Future<List<dynamic>> searchProducts(String query, String categoryId) async {
    final q = query.toLowerCase();
    return _mockProducts.where((p) {
      final nameMatches = q.isEmpty || p['title'].toString().toLowerCase().contains(q);
      final catMatches = categoryId.isEmpty || p['category_id'] == categoryId;
      return nameMatches && catMatches;
    }).toList();
  }

  Future<List<dynamic>> fetchProductsByCategory(String categoryId) async {
    return _mockProducts.where((p) => p['category_id'] == categoryId).toList();
  }

  Future<List<dynamic>> fetchCampaignProducts({
    String? categoryId,
    List<String>? productIds,
    bool isRandom = false,
  }) async {
    return _mockProducts;
  }
}
