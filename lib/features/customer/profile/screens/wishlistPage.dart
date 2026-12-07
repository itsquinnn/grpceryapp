import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/customer/favorites/providers/favoritesState.dart';
import 'package:app/features/customer/home/widgets/homeProductCard.dart';
import 'package:app/features/customer/screens/mainPage.dart';

class WishlistPage extends ConsumerStatefulWidget {
  const WishlistPage({super.key});

  @override
  ConsumerState<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends ConsumerState<WishlistPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(favoritesStateProvider).fetchFavorites();
      }
    });
  }

  Future<void> _fetchFavorites() async {
    await ref.read(favoritesStateProvider).fetchFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final favState = ref.watch(favoritesStateProvider);
    final rawFavorites = favState.favorites;
    final isLoading = favState.isLoading;
    final favorites = rawFavorites.where((f) {
      final prod = f['product'] is Map ? f['product'] : f;
      return prod is Map && (prod['title'] != null || prod['name'] != null);
    }).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'My Wishlist',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
          actions: [
            if (favorites.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${favorites.length} ${favorites.length == 1 ? 'item' : 'items'}',
                    style: GoogleFonts.outfit(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: isLoading && favorites.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : favorites.isEmpty
                ? AppEmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Your wishlist is empty',
                    subtitle:
                        'Save products you like and find them easily whenever you shop.',
                    actionLabel: 'Browse Products',
                    onAction: () {
                      ref.read(customerMainTabIndexProvider.notifier).state = 0;
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  )
                : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _fetchFavorites,
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final fav = favorites[index];
                        final prod = Map<String, dynamic>.from(
                          (fav['product'] is Map ? fav['product'] : fav) as Map,
                        );
                        return HomeGridProductCard(product: prod);
                      },
                    ),
                  ),
      ),
    );
  }
}
