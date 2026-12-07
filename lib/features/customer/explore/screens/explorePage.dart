import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/features/customer/explore/providers/exploreProviders.dart';
import 'package:app/features/customer/home/screens/searchPage.dart';
import 'package:app/features/customer/widgets/customerTopBar.dart';

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  List<dynamic> get _categories => ref.read(exploreCategoriesProvider);
  String get _searchQuery => ref.read(exploreSearchQueryProvider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final repo = ref.read(exploreRepositoryProvider);
      var cats = repo.getCachedCategories();
      if (cats.isEmpty) {
        try {
          cats = ref.read(productRepositoryProvider).getCachedCategories();
        } catch (_) {}
      }
      ref.read(exploreCategoriesProvider.notifier).state = cats;
      _fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> get _filteredCategories {
    if (_searchQuery.trim().isEmpty) return _categories;
    final q = _searchQuery.trim().toLowerCase();
    return _categories.where((cat) {
      final name = (cat['label'] ?? cat['name'] ?? '').toString().toLowerCase();
      return name.contains(q);
    }).toList();
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await ref.read(exploreRepositoryProvider).fetchCategories();
      if (mounted && categories.isNotEmpty) {
        ref.read(exploreCategoriesProvider.notifier).state = categories;
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
  }

  IconData _getCategoryIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('fruit') || n.contains('veg')) return Icons.eco_rounded;
    if (n.contains('dairy') || n.contains('milk') || n.contains('egg') || n.contains('breakfast')) {
      return Icons.egg_outlined;
    }
    if (n.contains('beverage') || n.contains('drink') || n.contains('tea') || n.contains('coffee') || n.contains('juice')) {
      return Icons.local_cafe_outlined;
    }
    if (n.contains('bakery') || n.contains('bread') || n.contains('snack') || n.contains('cookie')) {
      return Icons.bakery_dining_outlined;
    }
    if (n.contains('organic') || n.contains('farm') || n.contains('honey') || n.contains('ghee')) {
      return Icons.spa_rounded;
    }
    return Icons.grid_view_rounded;
  }

  Color _getCategoryColor(String name, String? hex) {
    final n = name.toLowerCase();
    Color fallback = AppColors.primary;
    if (n.contains('fruit') || n.contains('veg')) {
      fallback = AppColors.primary;
    } else if (n.contains('dairy') || n.contains('milk') || n.contains('egg')) {
      fallback = AppColors.warning;
    } else if (n.contains('beverage') || n.contains('drink')) {
      fallback = const Color(0xFF0284C7);
    } else if (n.contains('bakery') || n.contains('snack')) {
      fallback = const Color(0xFFE11D48);
    } else if (n.contains('organic')) {
      fallback = const Color(0xFF059669);
    }
    return parseHexColor(hex, fallback: fallback);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(exploreCategoriesProvider);
    ref.watch(exploreSearchQueryProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: CustomerAppBar(
          onSearchTap: () {
            setState(() {
              _isSearchVisible = !_isSearchVisible;
              if (!_isSearchVisible) {
                _searchController.clear();
                ref.read(exploreSearchQueryProvider.notifier).state = '';
              }
            });
          },
        ),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _fetchCategories,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      if (_isSearchVisible) ...[
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  autofocus: true,
                                  onChanged: (val) => ref.read(exploreSearchQueryProvider.notifier).state = val,
                                  style: GoogleFonts.outfit(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Search categories or items...',
                                    hintStyle: GoogleFonts.outfit(
                                      color: AppColors.textMuted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(exploreSearchQueryProvider.notifier).state = '';
                                  setState(() => _isSearchVisible = false);
                                },
                              ),
                              const SizedBox(width: 4),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Text(
                            'Explore Categories',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.eco, color: AppColors.primary, size: 16),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Select a category to browse',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (_categories.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.category_outlined,
                              size: 28,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No categories found',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Categories will appear here once added in the catalog.',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_filteredCategories.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 44,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No categories found for "$_searchQuery"',
                            style: GoogleFonts.outfit(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              ref.read(exploreSearchQueryProvider.notifier).state = '';
                            },
                            child: Text(
                              'Clear search',
                              style: GoogleFonts.outfit(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList.separated(
                    itemCount: _filteredCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final cat = _filteredCategories[index];
                      final label = cat['label'] ?? cat['name'] ?? 'Category';
                      final image = cat['image'] ?? cat['image_url'];
                      final colorHex = cat['color_hex']?.toString();
                      final themeColor = _getCategoryColor(label, colorHex);
                      final iconData = _getCategoryIcon(label);
                      final hasImage = image != null && image.toString().trim().isNotEmpty;

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.divider, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.025),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SearchPage(initialCategoryIndex: index),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: themeColor.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: themeColor.withValues(alpha: 0.2),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: hasImage
                                        ? Image.network(
                                            image.toString(),
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Icon(
                                              iconData,
                                              color: themeColor,
                                              size: 24,
                                            ),
                                          )
                                        : Icon(iconData, color: themeColor, size: 24),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        label,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Tap to browse products',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: const Color(0xFF64748B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: themeColor.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View all',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: themeColor,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 14,
                                        color: themeColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
    );
  }
}
