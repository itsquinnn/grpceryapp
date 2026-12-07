import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/topBar.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliver_home_widgets.dart';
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
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final partner = dashState.partner;
    final partnerId = (partner?['id'] ?? 'driver_123').toString();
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
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),

            // 1. Dovan Brand TopBar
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
                    backgroundColor: AppColors.primaryMint,
                    backgroundImage:
                        avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                    child: avatarUrl.isEmpty
                        ? const Icon(
                            Icons.person_rounded,
                            size: 17,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 2. New Dispatch Alert Banner
            if (pendingCount > 0) ...[
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => ref
                    .read(deliveryDashboardTabIndexProvider.notifier)
                    .state = 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                        color: AppColors.warning,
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
                        color: AppColors.warning,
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
                    color: AppColors.primary,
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
                    color: AppColors.warning,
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
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DeliverQuickActionTile(
                    icon: Icons.receipt_long_outlined,
                    iconColor: AppColors.primary,
                    bgColor: AppColors.primaryMint,
                    title: 'Orders',
                    subtitle: '${pendingCount + activeOrders.length} active',
                    onTap: () => ref
                        .read(deliveryDashboardTabIndexProvider.notifier)
                        .state = 2,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DeliverQuickActionTile(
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
                  child: DeliverQuickActionTile(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: const Color(0xFFB45309),
                    bgColor: AppColors.warningSoft,
                    title: 'COD & Payout',
                    subtitle: 'Rs $codDue due',
                    onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const RiderPayoutPage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DeliverQuickActionTile(
                    icon: Icons.sos_rounded,
                    iconColor: AppColors.danger,
                    bgColor: AppColors.dangerSoft,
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
            if (isOnLeave)
              const DeliverHomeLeaveBanner()
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Orders (${homeOrders.length})',
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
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
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (homeOrders.isNotEmpty)
                ...homeOrders.map((rawOrd) {
                  final ord = Map<String, dynamic>.from(rawOrd as Map);
                  final status =
                      (ord['delivery_status'] ?? ord['status'] ?? 'assigned')
                          .toString()
                          .replaceAll('_', ' ')
                          .toUpperCase();
                  final isAssigned = status == 'ASSIGNED';
                  return DeliverHomeOrderCard(
                    order: ord,
                    onActionTap: () => ref
                        .read(deliveryDashboardTabIndexProvider.notifier)
                        .state = isAssigned ? 2 : 1,
                  );
                })
              else
                DeliverHomeEmptyCard(isOnline: isOnline),
            ],
          ],
        ),
      ),
    );
  }
}
