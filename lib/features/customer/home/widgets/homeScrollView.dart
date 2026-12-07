import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/skeletonLoader.dart';
import 'package:app/features/customer/home/providers/homeLayoutConfigProvider.dart';
import 'package:app/features/customer/home/widgets/homeBannerCarousel.dart';
import 'package:app/features/customer/home/widgets/homeCategoriesSection.dart';
import 'package:app/features/customer/home/widgets/homeEmptyCatalogState.dart';
import 'package:app/features/customer/home/widgets/homeOffersBanner.dart';
import 'package:app/features/customer/home/widgets/homeSectionWithSeeMore.dart';
import 'package:app/features/customer/screens/mainPage.dart';

/// The scrollable home catalog content, driven dynamically by [homeLayoutConfigProvider].
class HomeScrollView extends ConsumerWidget {
  final List<dynamic> categories;
  final List<dynamic> promotions;
  final List<dynamic> todaysChoice;
  final List<dynamic> specialDeals;
  final List<dynamic> popularItems;
  final List<dynamic> otherProducts;
  final bool isLoading;
  final bool isCatalogEmpty;
  final String? userLocation;
  final bool isLocationSheetOpen;
  final GlobalKey searchBarKey;
  final PageController pageController;
  final int currentBannerIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onLocationTap;
  final VoidCallback onOpenSearch;
  final Widget? searchBar;
  final Future<void> Function()? onRefresh;

  const HomeScrollView({
    super.key,
    required this.categories,
    required this.promotions,
    required this.todaysChoice,
    required this.specialDeals,
    required this.popularItems,
    required this.otherProducts,
    required this.isLoading,
    required this.isCatalogEmpty,
    required this.userLocation,
    required this.isLocationSheetOpen,
    required this.searchBarKey,
    required this.pageController,
    required this.currentBannerIndex,
    required this.onPageChanged,
    required this.onLocationTap,
    required this.onOpenSearch,
    this.searchBar,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: RefreshIndicator(
        onRefresh: onRefresh ?? () async {},
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: onLocationTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFF42A769),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Delivering to',
                                style: TextStyle(color: Colors.grey, fontSize: 10),
                              ),
                              Text(
                                userLocation ?? 'Set Location',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        AnimatedRotation(
                          turns: isLocationSheetOpen ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (searchBar != null)
                Padding(
                  key: searchBarKey,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: searchBar,
                ),
              if (isLoading &&
                  categories.isEmpty &&
                  promotions.isEmpty &&
                  todaysChoice.isEmpty &&
                  specialDeals.isEmpty &&
                  popularItems.isEmpty &&
                  otherProducts.isEmpty) ...[
                const HomeCatalogSkeleton(),
              ] else if (isCatalogEmpty) ...[
                const HomeEmptyCatalogState(),
              ] else ...[
                const SizedBox(height: 10),
                ...ref.watch(homeLayoutConfigProvider).where((s) => s.isVisible).expand<Widget>((section) {
                  switch (section.id) {
                    case 'banners':
                      if (promotions.isEmpty) return [];
                      return [
                        HomeBannerCarousel(
                          promotions: promotions,
                          currentBannerIndex: currentBannerIndex,
                          pageController: pageController,
                          onPageChanged: onPageChanged,
                          isLoading: false,
                        ),
                        const SizedBox(height: 8),
                      ];
                    case 'categories':
                      return [
                        HomeCategoriesSection(
                          categories: categories,
                          isLoading: isLoading,
                          onCategoryTap: (index) => onOpenSearch(),
                          onViewAll: () => ref.read(customerMainTabIndexProvider.notifier).state = 1,
                        ),
                      ];
                    case 'todays_choice':
                      if (todaysChoice.isEmpty) return [];
                      return [
                        const SizedBox(height: 10),
                        HomeSectionWithSeeMore(
                          title: section.title,
                          products: todaysChoice,
                        ),
                      ];
                    case 'special_deal':
                      if (specialDeals.isEmpty) return [];
                      return [
                        const SizedBox(height: 10),
                        HomeSectionWithSeeMore(
                          title: section.title,
                          products: specialDeals,
                        ),
                      ];
                    case 'offers_banner':
                      return [
                        const SizedBox(height: 12),
                        const HomeOffersBanner(),
                      ];
                    case 'popular_items':
                      if (popularItems.isEmpty) return [];
                      return [
                        const SizedBox(height: 8),
                        HomeSectionWithSeeMore(
                          title: section.title,
                          products: popularItems,
                        ),
                      ];
                    case 'explore_all':
                      if (otherProducts.isEmpty) return [];
                      return [
                        const SizedBox(height: 8),
                        HomeSectionWithSeeMore(
                          title: section.title,
                          products: otherProducts,
                        ),
                      ];
                    default:
                      if (!section.isCustom) return [];
                      final allPool = [
                        ...todaysChoice,
                        ...specialDeals,
                        ...popularItems,
                        ...otherProducts,
                      ];
                      final seen = <String>{};
                      final uniquePool = <dynamic>[];
                      for (final p in allPool) {
                        final id = (p is Map ? p['id'] : null)?.toString() ?? '';
                        if (id.isNotEmpty && seen.add(id)) {
                          uniquePool.add(p);
                        }
                      }
                      final customProducts = section.productIds.isEmpty
                          ? uniquePool
                          : uniquePool
                              .where((p) => section.productIds.contains((p['id'] ?? '').toString()))
                              .toList();
                      if (customProducts.isEmpty) return [];
                      return [
                        const SizedBox(height: 10),
                        HomeSectionWithSeeMore(
                          title: section.title,
                          products: customProducts,
                        ),
                      ];
                  }
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
