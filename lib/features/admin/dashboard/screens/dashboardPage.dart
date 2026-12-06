import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/widgets/topBar.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/admin/users/screens/editAccountPage.dart';
import 'package:app/features/admin/products/screens/categoriesPage.dart';
import 'package:app/features/admin/orders/screens/ordersPage.dart';
import 'package:app/features/admin/users/screens/usersPage.dart';
import 'package:app/features/admin/tickets/screens/ticketsPage.dart';
import 'package:app/features/admin/promotions/screens/promotionsPage.dart';
import 'package:app/features/admin/products/screens/adminReviewsPage.dart';
import 'package:app/features/admin/products/screens/productReviewPage.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/dashboard/providers/dashboardProviders.dart';
import 'package:app/features/admin/dashboard/widgets/adminDashboardPendingOrdersSkeleton.dart';
import 'package:app/features/admin/dashboard/widgets/adminDashboardSvgConstants.dart';
import 'package:app/features/admin/dashboard/widgets/pendingOrderCard.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> with SingleTickerProviderStateMixin {
  late final AnimationController _skeletonController;
  late final Animation<Color?> _skeletonAnimation;

  bool get _isLoading => ref.read(adminDashboardProvider).isLoading;
  List<dynamic> get _users => ref.read(adminDashboardProvider).users;
  List<dynamic> get _categories => ref.read(adminDashboardProvider).categories;
  List<dynamic> get _orders => ref.read(adminDashboardProvider).orders;
  List<dynamic> get _tickets => ref.read(adminDashboardProvider).tickets;
  List<dynamic> get _promotions => ref.read(adminDashboardProvider).promotions;
  List<dynamic> get _approvals => ref.read(adminDashboardProvider).approvals;

  String _getUserRole(dynamic u) {
    final r = (u['role'] ?? 'customer').toString().toLowerCase();
    if (r == 'delivery_man' || r.contains('delivery')) return 'delivery_man';
    if (r == 'admin') return 'admin';
    return 'customer';
  }

  int get _allUsersCount => _users.length;
  int get _customersCount => _users.where((u) => _getUserRole(u) == 'customer').length;
  int get _deliverymanCount => _users.where((u) => _getUserRole(u) == 'delivery_man').length;

  List<dynamic> get _pendingOrders {
    return _orders.where((o) {
      final status = (o['status'] ?? '').toString().toLowerCase();
      return status == 'pending';
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _skeletonAnimation = ColorTween(
      begin: const Color(0xFFF1F5F9),
      end: const Color(0xFFE2E8F0),
    ).animate(_skeletonController);

    Future.microtask(() => _fetchAllData());
  }

  @override
  void dispose() {
    _skeletonController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    if (!mounted) return;
    final notifier = ref.read(adminDashboardProvider.notifier);
    notifier.setAllData(
      users: List<Map<String, dynamic>>.from(AdminMockData.users),
      categories: List<Map<String, dynamic>>.from(AdminMockData.categories),
      subcategories: List<Map<String, dynamic>>.from(AdminMockData.subcategories),
      orders: List<Map<String, dynamic>>.from(AdminMockData.orders),
      tickets: List<Map<String, dynamic>>.from(AdminMockData.tickets),
      promotions: List<Map<String, dynamic>>.from(AdminMockData.promotions),
      approvals: List<Map<String, dynamic>>.from(AdminMockData.approvals),
      isLoading: false,
    );
  }

  Future<void> _updateOrderStatus(dynamic orderId, String newStatus) async {
    HapticFeedback.mediumImpact();
    for (final order in AdminMockData.orders) {
      if (order['id'].toString() == orderId.toString()) {
        order['status'] = newStatus;
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order #$orderId marked as $newStatus'),
          backgroundColor: const Color(0xFF185B3A),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _fetchAllData();
    }
  }

  void _showAdminProfileSheet() {
    final user = ref.read(authRepositoryProvider).currentUser ?? {};
    final name = (user['name'] ?? user['username'] ?? 'Dovan Administrator').toString();
    final email = (user['email'] ?? 'admin@dovan.com').toString();
    final avatar = user['profile_image'] ?? user['avatar_url'];
    final hasAvatar = avatar != null && avatar.toString().isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF185B3A).withValues(alpha: 0.1),
                border: Border.all(color: const Color(0xFF185B3A), width: 1.5),
              ),
              child: ClipOval(
                child: hasAvatar
                    ? Image.network(
                        avatar.toString(),
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 36,
                          color: Color(0xFF185B3A),
                        ),
                      )
                    : const Icon(
                        Icons.admin_panel_settings_rounded,
                        size: 36,
                        color: Color(0xFF185B3A),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              email,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Administrator Role',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF185B3A),
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditAccountPage(
                      user: user,
                      initialName: name,
                      initialGender: user['gender'],
                      role: user['role'] ?? 'admin',
                      status: user['status'] ?? 'active',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text('Edit Account Details', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F172A),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await ref.read(authRepositoryProvider).logout();
                },
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: Text('Log Out Admin', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE11D48),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adminDashboardProvider);
    final pendingOrdersList = _pendingOrders;
    final unread = ref.watch(notificationStateProvider).unreadCount;
    final user = ref.watch(authRepositoryProvider).currentUser;
    final avatarUrl = (user?['profile_image'] ?? user?['avatar_url'] ?? '').toString();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Column(
          children: [
            Container(
              color: const Color(0xFFF8FAFC),
              child: SafeArea(
                bottom: false,
                child: TopBar(
                  horizontalPadding: 20,
                  verticalPadding: 14,
                  customActions: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsPage(),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/ic_bell.svg',
                              width: 18.5,
                              height: 18.5,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF4A4A4A),
                                BlendMode.srcIn,
                              ),
                            ),
                            if (unread > 0)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF44336),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => ref.read(adminMainTabIndexProvider.notifier).state = 4,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: const Color(0xFFDCFCE7),
                        backgroundImage:
                            avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                size: 17,
                                color: Color(0xFF185B3A),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF185B3A),
                onRefresh: _fetchAllData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Store Overview',
                          style: GoogleFonts.quicksand(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Accounts, management & live order dispatch',
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── ACCOUNTS DIRECTORY KPI ROW: Users, Customers, Deliverymen ──
                Row(
                  children: [
                    Expanded(
                      child: _buildAccountStatCard(
                        title: 'Users',
                        count: _allUsersCount,
                        icon: Icons.groups_rounded,
                        accentColor: const Color(0xFF4F46E5),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UsersPage(initialFilter: 'All'),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildAccountStatCard(
                        title: 'Customers',
                        count: _customersCount,
                        icon: Icons.shopping_bag_rounded,
                        accentColor: const Color(0xFF185B3A),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UsersPage(initialFilter: 'Customers'),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildAccountStatCard(
                        title: 'Riders',
                        count: _deliverymanCount,
                        icon: Icons.two_wheeler_rounded,
                        accentColor: const Color(0xFFD97706),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UsersPage(initialFilter: 'Deliveryman'),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── MANAGEMENT SECTION ──
                Text(
                  'Management',
                  style: GoogleFonts.quicksand(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),

                // Management 2x2 Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildManagementCard(
                        title: 'Tickets',
                        subtitle: 'Support alerts',
                        count: _tickets.length,
                        svgXml: ticketSvg,
                        accentColor: const Color(0xFFD97706),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TicketsPage(),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildManagementCard(
                        title: 'Categories',
                        subtitle: 'Product groups',
                        count: _categories.length,
                        svgXml: categorySvg,
                        accentColor: const Color(0xFF16A34A),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CategoriesPage(),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildManagementCard(
                        title: 'Promotions',
                        subtitle: 'Deals & offers',
                        count: _promotions.length,
                        svgXml: promoSvg,
                        accentColor: const Color(0xFFEA580C),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PromotionsPage(),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildManagementCard(
                        title: 'Approvals',
                        subtitle: 'Product reviews',
                        count: _approvals.length,
                        svgXml: approvalSvg,
                        accentColor: const Color(0xFF0284C7),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProductReviewPage(),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildManagementCard(
                        title: 'Reviews',
                        subtitle: 'Ratings & replies',
                        count: AdminMockData.reviews.length,
                        svgXml: reviewSvg,
                        accentColor: const Color(0xFF7C3AED),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AdminReviewsPage(),
                            ),
                          ).then((_) => _fetchAllData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 22),

                // ── PENDING ORDERS SECTION ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Pending Orders',
                          style: GoogleFonts.quicksand(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: pendingOrdersList.isNotEmpty ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: pendingOrdersList.isNotEmpty ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            '${pendingOrdersList.length}',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: pendingOrdersList.isNotEmpty ? const Color(0xFFB45309) : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OrdersPage(),
                          ),
                        ).then((_) => _fetchAllData());
                      },
                      child: Text(
                        'View All Orders →',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF185B3A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Pending Orders List / Skeleton / Empty State
                if (_isLoading)
                  AdminDashboardPendingOrdersSkeleton(
                    skeletonAnimation: _skeletonAnimation,
                  )
                else if (pendingOrdersList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 32,
                            color: Color(0xFF16A34A),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No Pending Orders',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'All customer orders are packed, dispatched, or completed!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 12.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pendingOrdersList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = pendingOrdersList[index] as Map<String, dynamic>;
                      return AdminPendingOrderCard(
                        order: order,
                        onUpdateStatus: _updateOrderStatus,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              '$count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 18,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementCard({
    required String title,
    required String subtitle,
    required int count,
    required String svgXml,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SvgPicture.string(
                    svgXml,
                    width: 18,
                    height: 18,
                    colorFilter: ColorFilter.mode(accentColor, BlendMode.srcIn),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 11.5,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Retain alias for backward compatibility
typedef AdminDashboardPage = DashboardPage;
