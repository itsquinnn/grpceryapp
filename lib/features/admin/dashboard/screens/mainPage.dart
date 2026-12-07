import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/widgets/app_bottom_nav.dart';
import 'package:app/features/admin/dashboard/providers/dashboardProviders.dart';
import 'package:app/features/admin/dashboard/screens/dashboardPage.dart';
import 'package:app/features/admin/products/screens/productsPage.dart';
import 'package:app/features/admin/orders/screens/ordersPage.dart';
import 'package:app/features/admin/promotions/screens/homeDealsPage.dart';
import 'package:app/features/admin/profile/screens/adminProfilePage.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  static const List<Widget> _pages = [
    DashboardPage(),
    ProductsPage(),
    OrdersPage(),
    HomeDealsPage(),
    AdminProfilePage(),
  ];

  static const List<AppNavItem> _navItems = [
    AppNavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    AppNavItem(icon: Icons.inventory_2_rounded, label: 'Products'),
    AppNavItem(icon: Icons.local_shipping_rounded, label: 'Orders'),
    AppNavItem(icon: Icons.campaign_rounded, label: 'Deals'),
    AppNavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(adminMainTabIndexProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        items: _navItems,
        onTap: (index) {
          ref.read(adminMainTabIndexProvider.notifier).state = index;
        },
      ),
    );
  }
}
