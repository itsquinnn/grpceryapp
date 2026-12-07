import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/widgets/topBar.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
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
import 'package:app/features/admin/dashboard/widgets/admin_dashboard_cards.dart';
import 'package:app/features/admin/dashboard/widgets/pendingOrderCard.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> with SingleTickerProviderStateMixin {
  late final AnimationController _skeletonController;
  late final Animation<Color?> _skeletonAnimation;

  String _getUserRole(dynamic u) {
    final r = (u['role'] ?? 'customer').toString().toLowerCase();
    if (r == 'delivery_man' || r.contains('delivery')) return 'delivery_man';
    if (r == 'admin') return 'admin';
    return 'customer';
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

    Future.microtask(_fetchAllData);
  }

  @override
  void dispose() {
    _skeletonController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    if (!mounted) return;
    ref.read(adminDashboardProvider.notifier).setAllData(
          users: List<Map<String, dynamic>>.from(AdminMockData.users),
          categories: List<Map<String, dynamic>>.from(AdminMockData.categories),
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

  void _pushAndRefresh(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ).then((_) => _fetchAllData());
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(adminDashboardProvider);
    final users = dashState.users;
    final allUsersCount = users.length;
    final customersCount = users.where((u) => _getUserRole(u) == 'customer').length;
    final deliverymanCount = users.where((u) => _getUserRole(u) == 'delivery_man').length;
    final pendingOrdersList = dashState.orders.where((o) {
      return (o['status'] ?? '').toString().toLowerCase() == 'pending';
    }).toList();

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
                        MaterialPageRoute(builder: (_) => const NotificationsPage()),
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
                        backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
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
                      const SizedBox(height: 16),

                      // Accounts Directory KPI Row
                      Row(
                        children: [
                          Expanded(
                            child: AdminAccountStatCard(
                              title: 'Users',
                              count: allUsersCount,
                              icon: Icons.groups_rounded,
                              accentColor: const Color(0xFF4F46E5),
                              onTap: () => _pushAndRefresh(const UsersPage(initialFilter: 'All')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminAccountStatCard(
                              title: 'Customers',
                              count: customersCount,
                              icon: Icons.shopping_bag_rounded,
                              accentColor: const Color(0xFF185B3A),
                              onTap: () => _pushAndRefresh(const UsersPage(initialFilter: 'Customers')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminAccountStatCard(
                              title: 'Riders',
                              count: deliverymanCount,
                              icon: Icons.two_wheeler_rounded,
                              accentColor: const Color(0xFFD97706),
                              onTap: () => _pushAndRefresh(const UsersPage(initialFilter: 'Deliveryman')),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Management Section
                      Text(
                        'Management',
                        style: GoogleFonts.quicksand(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AdminManagementCard(
                              title: 'Tickets',
                              subtitle: 'Support alerts',
                              count: dashState.tickets.length,
                              svgXml: ticketSvg,
                              accentColor: const Color(0xFFD97706),
                              onTap: () => _pushAndRefresh(const TicketsPage()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminManagementCard(
                              title: 'Categories',
                              subtitle: 'Product groups',
                              count: dashState.categories.length,
                              svgXml: categorySvg,
                              accentColor: const Color(0xFF16A34A),
                              onTap: () => _pushAndRefresh(const CategoriesPage()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AdminManagementCard(
                              title: 'Promotions',
                              subtitle: 'Deals & offers',
                              count: dashState.promotions.length,
                              svgXml: promoSvg,
                              accentColor: const Color(0xFFEA580C),
                              onTap: () => _pushAndRefresh(const PromotionsPage()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AdminManagementCard(
                              title: 'Approvals',
                              subtitle: 'Product reviews',
                              count: dashState.approvals.length,
                              svgXml: approvalSvg,
                              accentColor: const Color(0xFF0284C7),
                              onTap: () => _pushAndRefresh(const ProductReviewPage()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AdminManagementCard(
                              title: 'Reviews',
                              subtitle: 'Ratings & replies',
                              count: AdminMockData.reviews.length,
                              svgXml: reviewSvg,
                              accentColor: const Color(0xFF7C3AED),
                              onTap: () => _pushAndRefresh(const AdminReviewsPage()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(child: SizedBox.shrink()),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Pending Orders Section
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
                                  color: pendingOrdersList.isNotEmpty
                                      ? const Color(0xFFFEF3C7)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: pendingOrdersList.isNotEmpty
                                        ? const Color(0xFFFDE68A)
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Text(
                                  '${pendingOrdersList.length}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: pendingOrdersList.isNotEmpty
                                        ? const Color(0xFFB45309)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _pushAndRefresh(const OrdersPage()),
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

                      if (dashState.isLoading)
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
}
