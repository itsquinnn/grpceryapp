import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/topBar.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliveryKpiCard.dart';
import 'package:app/features/delivery/profile/screens/riderEmergencyPage.dart';
import 'package:app/features/delivery/profile/screens/riderPayoutPage.dart';

class DeliverHomePage extends ConsumerWidget {
  const DeliverHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashState = ref.watch(deliveryDashboardNotifierProvider);
    final repo = ref.read(deliveryRepositoryProvider);

    if (dashState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF185B3A)),
      );
    }

    final partner = dashState.partner;
    final partnerId = (partner?['id'] ?? 'driver_123').toString();
    final name = (partner?['full_name'] ?? 'Rider').toString();
    final isOnline = dashState.isOnline;
    final isOnLeave = repo.isPartnerOnApprovedLeave(partnerId);
    final completedCount = dashState.completedToday.length;
    final totalEarnings = completedCount * 50;
    final codDue = repo.codDueToOfficeRs;
    final pendingCount = dashState.pendingAssignments.length;
    final activeOrders = dashState.activeOrders;
    final homeOrders = [...dashState.pendingAssignments, ...activeOrders];
    final unread = ref.watch(notificationStateProvider).unreadCount;
    final avatarUrl = (partner?['profile_image'] ?? '').toString();

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(deliveryDashboardNotifierProvider.notifier).loadDashboardData(),
      color: const Color(0xFF185B3A),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),

            // 1. Dovan Brand TopBar (matching Customer TopBar)
            TopBar(
              horizontalPadding: 0,
              verticalPadding: 6,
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
                  onTap: () => ref
                      .read(deliveryDashboardTabIndexProvider.notifier)
                      .state = 3,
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

            const SizedBox(height: 12),

            // 2. Greeting
            Text(
              'Namaste, $name',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.quicksand(
                fontSize: 19.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: const Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 18),

            // 2. New Dispatch Alert Banner (when Admin assigns orders)
            if (pendingCount > 0) ...[
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () =>
                    ref.read(deliveryDashboardTabIndexProvider.notifier).state = 2,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 20,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$pendingCount new ${pendingCount == 1 ? 'order' : 'orders'} assigned by Admin • Tap to review',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Color(0xFFD97706),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 3. Today's Snapshot KPIs
            Row(
              children: [
                Expanded(
                  child: DeliveryKpiCard(
                    label: 'Delivered',
                    value: '$completedCount',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF185B3A),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DeliveryKpiCard(
                    label: 'Earned',
                    value: 'Rs $totalEarnings',
                    icon: Icons.payments_outlined,
                    color: const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DeliveryKpiCard(
                    label: 'COD Due',
                    value: 'Rs $codDue',
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // 4. Quick Actions
            Text(
              'Quick Actions',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionTile(
                    icon: Icons.receipt_long_outlined,
                    iconColor: const Color(0xFF185B3A),
                    bgColor: const Color(0xFFDCFCE7),
                    title: 'Orders',
                    subtitle: '${pendingCount + activeOrders.length} active',
                    onTap: () => ref
                        .read(deliveryDashboardTabIndexProvider.notifier)
                        .state = 2,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildQuickActionTile(
                    icon: Icons.navigation_outlined,
                    iconColor: const Color(0xFF0284C7),
                    bgColor: const Color(0xFFE0F2FE),
                    title: 'GPS Map',
                    subtitle: 'Live route',
                    onTap: () => ref
                        .read(deliveryDashboardTabIndexProvider.notifier)
                        .state = 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionTile(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: const Color(0xFFB45309),
                    bgColor: const Color(0xFFFEF3C7),
                    title: 'COD & Payout',
                    subtitle: 'Rs $codDue due',
                    onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(builder: (_) => const RiderPayoutPage()),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildQuickActionTile(
                    icon: Icons.sos_rounded,
                    iconColor: const Color(0xFFDC2626),
                    bgColor: const Color(0xFFFEE2E2),
                    title: 'Emergency SOS',
                    subtitle: '24/7 dispatch',
                    onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const RiderEmergencyPage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // 5. On Leave Banner OR Orders Preview Section
            if (isOnLeave) ...[
              Text(
                'Leave Status',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.event_busy_outlined,
                            color: Color(0xFFD97706),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'You are On Leave',
                                style: GoogleFonts.quicksand(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF92400E),
                                ),
                              ),
                              Text(
                                'Admin cannot assign new orders while your approved leave is active.',
                                style: GoogleFonts.outfit(
                                  fontSize: 12.5,
                                  color: const Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Orders (${homeOrders.length})',
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => ref
                        .read(deliveryDashboardTabIndexProvider.notifier)
                        .state = 2,
                    child: Text(
                      'View All',
                      style: GoogleFonts.outfit(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF185B3A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (homeOrders.isNotEmpty)
                ...homeOrders.map((ord) => _buildHomeOrderCard(context, ref, ord))
              else
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.moped_rounded,
                          size: 28,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isOnline
                            ? 'No Active Orders Right Now'
                            : 'You are Currently Offline',
                        style: GoogleFonts.quicksand(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isOnline
                            ? 'New orders assigned by Admin will appear here.'
                            : 'Turn on the toggle above to start receiving orders.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 12.5,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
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
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildHomeOrderCard(
    BuildContext context,
    WidgetRef ref,
    dynamic rawOrd,
  ) {
    final ord = Map<String, dynamic>.from(rawOrd as Map);
    final orderId = ord['id']?.toString() ?? '';
    final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
    final customerName = (ord['customer_name'] ?? 'Customer').toString();
    final address =
        (ord['delivery_address'] ?? ord['customer_address'] ?? 'Kathmandu')
            .toString();
    final status = (ord['delivery_status'] ?? ord['status'] ?? 'assigned')
        .toString()
        .replaceAll('_', ' ')
        .toUpperCase();
    final isAssigned = status == 'ASSIGNED';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isAssigned ? const Color(0xFFFDE68A) : const Color(0xFFBBF7D0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #$shortId',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isAssigned
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.outfit(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isAssigned
                        ? const Color(0xFFB45309)
                        : const Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline_rounded,
                  size: 16, color: Color(0xFF64748B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: Color(0xFF64748B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () => ref
                  .read(deliveryDashboardTabIndexProvider.notifier)
                  .state = isAssigned ? 2 : 1,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF185B3A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                isAssigned
                    ? Icons.receipt_long_outlined
                    : Icons.navigation_rounded,
                size: 17,
                color: Colors.white,
              ),
              label: Text(
                isAssigned ? 'Review in Orders' : 'Navigate to Customer',
                style: GoogleFonts.outfit(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
