import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/admin/users/providers/adminUserProviders.dart';
import 'package:app/features/admin/users/widgets/user_activity_views.dart';
import 'package:app/features/admin/users/widgets/user_broadcast_sheet.dart';

class UserActivityPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> user;
  final String initialCategory;
  final List<dynamic>? initialOrders;
  final List<dynamic>? initialPointsLedger;
  final List<dynamic>? initialCart;
  final List<dynamic>? initialNotifications;
  final List<dynamic>? initialAddresses;
  final List<dynamic>? initialReviews;
  final List<dynamic>? initialFavorites;
  final Map<String, dynamic>? initialStats;

  const UserActivityPage({
    super.key,
    required this.user,
    this.initialCategory = 'orders',
    this.initialOrders,
    this.initialPointsLedger,
    this.initialCart,
    this.initialNotifications,
    this.initialAddresses,
    this.initialReviews,
    this.initialFavorites,
    this.initialStats,
  });

  @override
  ConsumerState<UserActivityPage> createState() => _UserActivityPageState();
}

class _UserActivityPageState extends ConsumerState<UserActivityPage> with SingleTickerProviderStateMixin {
  late AnimationController _skeletonController;
  late Animation<Color?> _skeletonAnimation;

  String get _selectedCategory => ref.read(adminUserActivityProvider).selectedCategory ?? widget.initialCategory;
  bool get _isLoading => ref.read(adminUserActivityProvider).isLoading;

  List<dynamic> get _orders => ref.read(adminUserActivityProvider).orders ?? widget.initialOrders ?? [];
  List<dynamic> get _pointsLedger => ref.read(adminUserActivityProvider).pointsLedger ?? widget.initialPointsLedger ?? [];
  List<dynamic> get _cart => ref.read(adminUserActivityProvider).cart ?? widget.initialCart ?? [];
  List<dynamic> get _notifications => ref.read(adminUserActivityProvider).notifications ?? widget.initialNotifications ?? [];
  List<dynamic> get _addresses => ref.read(adminUserActivityProvider).addresses ?? widget.initialAddresses ?? [];
  List<dynamic> get _reviews => ref.read(adminUserActivityProvider).reviews ?? widget.initialReviews ?? [];
  List<dynamic> get _favorites => ref.read(adminUserActivityProvider).favorites ?? widget.initialFavorites ?? [];
  Map<String, dynamic> get _stats => ref.read(adminUserActivityProvider).stats ?? widget.initialStats ?? {};

  @override
  void initState() {
    super.initState();
    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _skeletonAnimation = ColorTween(
      begin: AppColors.divider,
      end: AppColors.border,
    ).animate(_skeletonController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchUserActivity();
    });
  }

  @override
  void dispose() {
    _skeletonController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserActivity() async {
    final userId = widget.user['id'];
    ref.read(adminUserActivityProvider.notifier).setLoading(true);
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/users/$userId/activity'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        ref.read(adminUserActivityProvider.notifier).setActivityData(
              orders: data['orders'] ?? [],
              pointsLedger: data['points_ledger'] ?? [],
              cart: data['cart'] ?? [],
              notifications: data['notifications'] ?? [],
              addresses: data['addresses'] ?? [],
              reviews: data['reviews'] ?? [],
              favorites: data['favorites'] ?? [],
              stats: Map<String, dynamic>.from(data['stats'] ?? {}),
            );
      }
    } catch (e) {
      debugPrint('Error fetching activity: $e');
    } finally {
      if (mounted) ref.read(adminUserActivityProvider.notifier).setLoading(false);
    }
  }

  void _openAdjustPointsSheet() {
    showAdjustPointsSheet(
      context,
      userId: widget.user['id'],
      currentPointsBalance: _stats['points_balance'],
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
      onUpdated: _fetchUserActivity,
    );
  }

  void _openNotificationComposer() {
    showUserNotificationSheet(
      context,
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
      user: widget.user,
      onSent: _fetchUserActivity,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adminUserActivityProvider);
    final name = (widget.user['name'] ?? widget.user['username'] ?? 'User').toString();

    final categoryMeta = {
      'orders': {
        'title': 'Orders & Purchases',
        'subtitle': _orders.isEmpty ? 'No orders placed yet' : '${_orders.length} order(s) placed',
      },
      'points': {
        'title': 'Points & Rewards',
        'subtitle': '${_stats['points_balance'] ?? 0} Pts balance',
      },
      'cart': {
        'title': 'Active Shopping Cart',
        'subtitle': _cart.isEmpty ? 'Cart is currently empty' : '${_cart.length} item(s) pending',
      },
      'notifications': {
        'title': 'Push Notifications',
        'subtitle': _notifications.isEmpty ? 'No notifications logged' : '${_notifications.length} message(s) sent',
      },
      'addresses': {
        'title': 'Delivery Addresses',
        'subtitle': _addresses.isEmpty ? 'No addresses saved' : '${_addresses.length} saved address(es)',
      },
      'reviews': {
        'title': 'Product Reviews',
        'subtitle': _reviews.isEmpty ? 'No reviews written' : '${_reviews.length} written review(s)',
      },
      'favorites': {
        'title': 'Saved Wishlist',
        'subtitle': _favorites.isEmpty ? 'No wishlist items' : '${_favorites.length} saved product(s)',
      },
    };

    final currentMeta = categoryMeta[_selectedCategory] ?? categoryMeta['orders']!;
    final subtitleText = _isLoading ? 'Loading records...' : currentMeta['subtitle']!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 16),
                ),
              ),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                currentMeta['title']!,
                style: GoogleFonts.outfit(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              Text(
                _isLoading ? name : '$name • $subtitleText',
                style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            if (_selectedCategory == 'points')
              IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded, size: 22, color: AppColors.warning),
                tooltip: 'Adjust Points',
                onPressed: _openAdjustPointsSheet,
              ),
            if (_selectedCategory == 'notifications')
              IconButton(
                icon: const Icon(Icons.add_comment_outlined, size: 20, color: AppColors.info),
                tooltip: 'Compose Notification',
                onPressed: _openNotificationComposer,
              ),
            PopupMenuButton<String>(
              icon: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.textSecondary),
              ),
              tooltip: 'Switch Activity Category',
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (catKey) {
                HapticFeedback.selectionClick();
                ref.read(adminUserActivityProvider.notifier).setSelectedCategory(catKey);
              },
              itemBuilder: (_) => [
                _buildCategoryMenuItem('orders', 'Orders', _orders.length, Icons.shopping_bag_outlined, AppColors.primary),
                _buildCategoryMenuItem('points', 'Points & Rewards', _pointsLedger.length, Icons.stars_rounded, AppColors.warning),
                _buildCategoryMenuItem('cart', 'Shopping Cart', _cart.length, Icons.shopping_cart_outlined, AppColors.info),
                _buildCategoryMenuItem('notifications', 'Push Notifications', _notifications.length, Icons.notifications_active_outlined, const Color(0xFF7C3AED)),
                _buildCategoryMenuItem('addresses', 'Delivery Addresses', _addresses.length, Icons.location_on_outlined, const Color(0xFF059669)),
                _buildCategoryMenuItem('reviews', 'Reviews & Ratings', _reviews.length, Icons.rate_review_outlined, const Color(0xFFEA580C)),
                _buildCategoryMenuItem('favorites', 'Saved Wishlist', _favorites.length, Icons.favorite_outline_rounded, const Color(0xFFE11D48)),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF64748B)),
              tooltip: 'Refresh',
              onPressed: _fetchUserActivity,
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: _buildCategoryView(),
      ),
    );
  }

  PopupMenuItem<String> _buildCategoryMenuItem(
    String key,
    String label,
    int count,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedCategory == key;
    return PopupMenuItem<String>(
      value: key,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? color.withValues(alpha: 0.15) : AppColors.divider,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? color : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryView() {
    if (_isLoading) return UserActivitySkeletonList(animation: _skeletonAnimation);
    switch (_selectedCategory) {
      case 'points':
        return UserPointsActivityView(
          pointsBalance: _stats['points_balance'],
          pointsLedger: _pointsLedger,
          onAdjustPoints: _openAdjustPointsSheet,
        );
      case 'cart':
        return UserCartActivityView(cart: _cart);
      case 'notifications':
        return UserNotificationsActivityView(
          notifications: _notifications,
          onCompose: _openNotificationComposer,
        );
      case 'addresses':
        return UserAddressesActivityView(addresses: _addresses);
      case 'reviews':
        return UserReviewsActivityView(reviews: _reviews);
      case 'favorites':
        return UserFavoritesActivityView(favorites: _favorites);
      case 'orders':
      default:
        return UserOrdersActivityView(orders: _orders);
    }
  }
}
