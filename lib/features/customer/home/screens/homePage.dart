import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/customer/home/providers/homeProviders.dart';
import 'package:app/features/customer/home/widgets/homeLocationBottomSheet.dart';
import 'package:app/features/customer/home/widgets/homeScrollView.dart';
import 'package:app/features/customer/home/widgets/homeSearchBox.dart';
import 'package:app/features/customer/home/widgets/homeSearchComponent.dart';
import 'package:app/features/customer/home/widgets/homeUsernamePromptDialog.dart';
import 'package:app/features/customer/widgets/customerTopBar.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _searchAnimationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _searchAnimation = CurvedAnimation(
    parent: _searchAnimationController,
    curve: Curves.easeInOutCubic,
    reverseCurve: Curves.easeInOutCubic,
  );
  final TextEditingController _homeSearchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final GlobalKey _searchBarKey = GlobalKey();
  double _searchStartY = 110.0;

  final PageController _pageController = PageController(viewportFraction: 1.0);
  Timer? _timer;
  VoidCallback? _authListener;

  HomeCatalogState get _catalog => ref.watch(homeCatalogProvider);
  List<dynamic> get _categories => _catalog.categories;
  List<dynamic> get _promotions => _catalog.promotions;
  List<dynamic> get _todaysChoice => _catalog.todaysChoice;
  List<dynamic> get _specialDeals => _catalog.specialDeals;
  List<dynamic> get _popularItems => _catalog.popularItems;
  List<dynamic> get _otherProducts => _catalog.otherProducts;
  String? get _userLocation => _catalog.userLocation;
  bool get _isLocationSheetOpen => _catalog.isLocationSheetOpen;
  bool get _isLoading => _catalog.isLoading;
  bool get _isSearchOpen => _catalog.isSearchOpen;
  int get _searchCategoryIndex => _catalog.searchCategoryIndex;
  int get _currentBannerIndex => _catalog.currentBannerIndex;

  bool get _isCatalogEmpty =>
      !_isLoading &&
      _categories.isEmpty &&
      _promotions.isEmpty &&
      _todaysChoice.isEmpty &&
      _specialDeals.isEmpty &&
      _popularItems.isEmpty &&
      _otherProducts.isEmpty;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
    _fetchData();
    _loadUserLocation();
    Future.delayed(const Duration(milliseconds: 800), _checkAndPromptUsername);

    final authNotifier = ref.read(authRepositoryProvider).authStateNotifier;
    _authListener = () {
      if (mounted) {
        _fetchData();
        _loadUserLocation();
        _checkAndPromptUsername();
      }
    };
    authNotifier.addListener(_authListener!);
  }

  @override
  void dispose() {
    if (_authListener != null) {
      ref.read(authRepositoryProvider).authStateNotifier.removeListener(_authListener!);
    }
    _searchAnimationController.dispose();
    _homeSearchController.dispose();
    _searchFocusNode.dispose();
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    final userRepo = ref.read(userRepositoryProvider);
    final authRepo = ref.read(authRepositoryProvider);

    if (authRepo.isLoggedIn) {
      userRepo.getCachedAddresses().ignore();
    }

    final prefs = await SharedPreferences.getInstance();
    String? loc = prefs.getString('user_location');
    if ((loc == null || loc.isEmpty) && authRepo.isLoggedIn) {
      try {
        final cached = await userRepo.getCachedAddresses();
        final addresses = cached.isNotEmpty
            ? cached
            : await userRepo.fetchAddresses(authRepo.authHeaders);
        if (addresses.isNotEmpty) {
          final defaultAddr = addresses.firstWhere(
            (a) => a['is_default'] == true,
            orElse: () => addresses.first,
          );
          loc = '${defaultAddr['street'] ?? ''}';
          if (loc.isNotEmpty) {
            await prefs.setString('user_location', loc);
          }
        }
      } catch (e) {
        debugPrint('Error preloading user location: $e');
      }
    }
    if (mounted) {
      ref.read(homeCatalogProvider.notifier).setUserLocation(loc);
    }
  }

  Future<void> _checkAndPromptUsername() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) return;

    try {
      final userRepo = ref.read(userRepositoryProvider);
      final profile = await userRepo.fetchMyProfile(authRepo.authHeaders);
      final currentUsername = profile['username']?.toString() ?? '';

      if (currentUsername.isEmpty || currentUsername.startsWith('user_')) {
        if (!mounted) return;
        showHomeUsernamePromptDialog(context, ref, initialUsername: currentUsername);
      }
    } catch (e) {
      debugPrint('[HomePage] Error checking username: $e');
    }
  }

  Future<void> _fetchData() async {
    final repo = ref.read(productRepositoryProvider);
    final notifier = ref.read(homeCatalogProvider.notifier);

    try {
      final results = await Future.wait([
        repo.fetchCategoriesHome(),
        repo.fetchHomeDeals(),
        repo.fetchTodaysChoice(),
        repo.fetchSpecialDeals(),
        repo.fetchPopularItems(),
        repo.fetchOtherItems(),
        repo.fetchProducts(),
      ]).timeout(const Duration(seconds: 4));

      final categories = results[0];
      final promos = results[1];
      var todaysChoice = results[2];
      var specialDeals = results[3];
      var popularItems = results[4];
      var otherProducts = results[5];
      final allProducts = results[6];

      if (todaysChoice.isEmpty && allProducts.isNotEmpty) {
        todaysChoice = allProducts.take(6).toList();
      }
      if (specialDeals.isEmpty && allProducts.isNotEmpty) {
        specialDeals = allProducts.length > 3 ? allProducts.sublist(1).take(6).toList() : allProducts;
      }
      if (popularItems.isEmpty && allProducts.isNotEmpty) {
        popularItems = allProducts.length > 4 ? allProducts.sublist(2).take(6).toList() : allProducts;
      }
      if (otherProducts.isEmpty && allProducts.isNotEmpty) {
        otherProducts = allProducts;
      }

      if (mounted) {
        notifier.setCategories(categories);
        notifier.setPromotions(promos);
        notifier.setTodaysChoice(todaysChoice);
        notifier.setSpecialDeals(specialDeals);
        notifier.setPopularItems(popularItems);
        notifier.setOtherProducts(otherProducts);
      }
    } catch (e) {
      debugPrint('[HomePage] Error fetching home data: $e');
    } finally {
      if (mounted) {
        notifier.setLoading(false);
      }
    }
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_pageController.hasClients && _promotions.isNotEmpty) {
        int nextPage = _currentBannerIndex + 1;
        if (nextPage >= _promotions.length) nextPage = 0;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _openSearch({int categoryIndex = 0}) {
    _searchStartY = 4.0;
    ref.read(homeCatalogProvider.notifier).setSearchOpen(true, categoryIndex: categoryIndex);
    _searchAnimationController.forward().then((_) {
      if (mounted && _isSearchOpen) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _closeSearch() {
    _searchFocusNode.unfocus();
    _homeSearchController.clear();
    _searchAnimationController.reverse().then((_) {
      if (mounted) {
        ref.read(homeCatalogProvider.notifier).setSearchOpen(false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSearchOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _isSearchOpen) _closeSearch();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _searchAnimation,
                    builder: (context, _) {
                      return Opacity(
                        opacity: (1.0 - _searchAnimation.value).clamp(0.0, 1.0),
                        child: IgnorePointer(
                          ignoring: _isSearchOpen,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomerTopBar(onSearchTap: _openSearch),
                              Expanded(
                                child: HomeScrollView(
                                  categories: _categories,
                                  promotions: _promotions,
                                  todaysChoice: _todaysChoice,
                                  specialDeals: _specialDeals,
                                  popularItems: _popularItems,
                                  otherProducts: _otherProducts,
                                  isLoading: _isLoading,
                                  isCatalogEmpty: _isCatalogEmpty,
                                  userLocation: _userLocation,
                                  isLocationSheetOpen: _isLocationSheetOpen,
                                  searchBarKey: _searchBarKey,
                                  pageController: _pageController,
                                  currentBannerIndex: _currentBannerIndex,
                                  onPageChanged: (index) {
                                    ref.read(homeCatalogProvider.notifier).setCurrentBannerIndex(index);
                                  },
                                  onLocationTap: () => showHomeLocationBottomSheet(
                                    context: context,
                                    ref: ref,
                                    currentUserLocation: _userLocation,
                                    onReloadLocation: _loadUserLocation,
                                  ),
                                  onOpenSearch: _openSearch,
                                  onRefresh: _fetchData,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned.fill(
                  top: 54.0,
                  child: AnimatedBuilder(
                    animation: _searchAnimation,
                    builder: (context, _) {
                      if (_searchAnimation.value == 0.0 && !_isSearchOpen) {
                        return const SizedBox.shrink();
                      }
                      return Opacity(
                        opacity: _searchAnimation.value.clamp(0.0, 1.0),
                        child: IgnorePointer(
                          ignoring: !_isSearchOpen,
                          child: HomeSearchComponent(
                            searchController: _homeSearchController,
                            initialCategoryIndex: _searchCategoryIndex,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _searchAnimation,
                    builder: (context, _) {
                      if (_searchAnimation.value == 0.0 && !_isSearchOpen) {
                        return const SizedBox.shrink();
                      }

                      final yOffset = (_searchStartY - 4.0) * (1.0 - _searchAnimation.value);
                      return Transform.translate(
                        offset: Offset(0, yOffset),
                        child: Container(
                          color: const Color(0xFFF8F9FA),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: Row(
                            children: [
                              ClipRect(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _searchAnimation.value,
                                  child: Opacity(
                                    opacity: _searchAnimation.value,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8.0),
                                      child: IconButton(
                                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                                        onPressed: _closeSearch,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: HomeSearchBox(
                                  isFloating: true,
                                  controller: _homeSearchController,
                                  focusNode: _searchFocusNode,
                                  isSearchOpen: _isSearchOpen,
                                  onTap: () {
                                    if (!_isSearchOpen) _openSearch();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
