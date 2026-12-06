import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/screens/deliverhome.dart';
import 'package:app/features/delivery/orders/screens/deliveryNavigationPage.dart';
import 'package:app/features/delivery/profile/screens/deliveryProfilePage.dart';
import 'package:app/features/delivery/shifts/screens/ordersdelivery.dart';

class DeliveryDashboardPage extends ConsumerStatefulWidget {
  const DeliveryDashboardPage({super.key});

  @override
  ConsumerState<DeliveryDashboardPage> createState() =>
      _DeliveryDashboardPageState();
}

class _DeliveryDashboardPageState extends ConsumerState<DeliveryDashboardPage> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Auto-refresh orders every 12 seconds for new admin assignments
    _refreshTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (mounted && ref.read(deliveryDashboardTabIndexProvider) == 0) {
        ref.read(deliveryDashboardNotifierProvider.notifier).loadOrdersOnly();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTabIndex = ref.watch(deliveryDashboardTabIndexProvider);
    final dashState = ref.watch(deliveryDashboardNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: currentTabIndex,
        children: [
          // Tab 0: Home
          const DeliverHomePage(),
          // Tab 1: Live Navigation Map (mounted only when active to avoid background map/API rebuilds)
          currentTabIndex == 1
              ? _buildMapShortcutTab(dashState)
              : const SizedBox.shrink(),
          // Tab 2: Orders
          const DeliveryShiftsPage(),
          // Tab 3: Profile
          const DeliveryProfilePage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: BottomNavigationBar(
          currentIndex: currentTabIndex,
          onTap: (idx) =>
              ref.read(deliveryDashboardTabIndexProvider.notifier).state = idx,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF185B3A),
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle:
              GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle:
              GoogleFonts.outfit(fontWeight: FontWeight.w500, fontSize: 11),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded, size: 26),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.navigation_outlined),
              activeIcon: Icon(Icons.navigation_rounded, size: 26),
              label: 'GPS Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded, size: 26),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded, size: 26),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // Map Shortcut Tab (If active order exists, launch GPS navigation directly, else show Hub map)
  Widget _buildMapShortcutTab(DeliveryDashboardState dashState) {
    if (dashState.activeOrders.isNotEmpty) {
      return DeliveryNavigationPage(
        order: dashState.activeOrders.first,
        isEmbeddedTab: true,
        onOrderUpdated: () {
          ref.read(deliveryDashboardNotifierProvider.notifier).loadOrdersOnly();
          ref.read(deliveryDashboardTabIndexProvider.notifier).state = 0;
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'GPS Navigation',
          style: GoogleFonts.outfit(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.navigation_rounded,
                  color: Color(0xFF16A34A),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No Active Delivery to Navigate',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Accept an assigned order from the Orders tab to launch live turn-by-turn GPS navigation.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: const Color(0xFF64748B),
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref
                    .read(deliveryDashboardTabIndexProvider.notifier)
                    .state = 2,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185B3A),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'View Orders',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
