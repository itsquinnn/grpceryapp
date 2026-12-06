import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/customer/profile/screens/personalInfoPage.dart';
import 'package:app/features/customer/profile/screens/settingsPage.dart';
import 'package:app/features/customer/support/screens/helpSupportPage.dart';
import 'package:app/features/delivery/profile/providers/deliveryProfileProviders.dart';
import 'package:app/features/delivery/profile/screens/leaveNotePage.dart';
import 'package:app/features/delivery/profile/screens/riderDocumentsPage.dart';
import 'package:app/features/delivery/profile/screens/riderEmergencyPage.dart';
import 'package:app/features/delivery/profile/screens/riderOrderStatsPage.dart';
import 'package:app/features/delivery/profile/screens/riderPayoutPage.dart';
import 'package:app/features/delivery/profile/screens/riderVehiclePage.dart';

class DeliveryProfilePage extends ConsumerWidget {
  const DeliveryProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log Out?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to sign out of your delivery partner account?',
          style: GoogleFonts.outfit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Log Out',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(authRepositoryProvider).logout();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully!'),
            backgroundColor: Color(0xFF185B3A),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    final profileAsync = ref.watch(deliveryProfileFutureProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        body: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A))),
          error: (err, _) => Center(
            child: Text(
              'Failed to load profile: $err',
              style: GoogleFonts.outfit(color: const Color(0xFF64748B)),
            ),
          ),
          data: (data) {
            final partner = data.partner;
            final name = (partner?['full_name'] ?? user?['name'] ?? 'Delivery Partner').toString();
            final email = (partner?['email'] ?? user?['email'] ?? '').toString();
            final phone = (partner?['phone'] ?? user?['phone'] ?? '').toString();
            final avatarUrl = (partner?['profile_image'] ?? user?['profile_image'] ?? user?['avatar_url'] ?? '').toString();
            final vehicle = (partner?['vehicle_type'] ?? 'Bike').toString().toUpperCase();
            final subtitle = phone.isNotEmpty && email.isNotEmpty
                ? '$phone • $email'
                : (email.isNotEmpty ? email : phone);

            return RefreshIndicator(
              onRefresh: () => ref.refresh(deliveryProfileFutureProvider.future),
              color: const Color(0xFF185B3A),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildHeaderSection(
                      context,
                      ref,
                      name: name,
                      subtitle: subtitle,
                      avatarUrl: avatarUrl,
                      vehicle: vehicle,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 20),
                        Text(
                          'Rider Account',
                          style: GoogleFonts.quicksand(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSettingsGroup([
                          _buildSettingItem(
                            icon: Icons.person_outline_rounded,
                            iconBgColor: const Color(0xFFE8F5E9),
                            iconColor: const Color(0xFF185B3A),
                            title: 'Personal Information',
                            subtitle: 'Name, phone number & account details',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const PersonalInfoPage(isRider: true)),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.two_wheeler_rounded,
                            iconBgColor: Colors.blue.withValues(alpha: 0.14),
                            iconColor: Colors.blue,
                            title: 'Vehicle Details',
                            subtitle: 'Verified $vehicle • Active for deliveries',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => RiderVehiclePage(
                                    initialVehicleType: vehicle,
                                  ),
                                ),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.receipt_long_outlined,
                            iconBgColor: const Color(0xFFDCFCE7),
                            iconColor: const Color(0xFF16A34A),
                            title: 'Order Details',
                            subtitle: 'Total orders by overall, month, year & dates',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const RiderOrderStatsPage()),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.event_busy_outlined,
                            iconBgColor: const Color(0xFFFEF3C7),
                            iconColor: const Color(0xFFD97706),
                            title: 'Leave Note',
                            subtitle: 'Apply for leave • From date to date',
                            onTap: () {
                              final partnerId = (partner?['id'] ?? 'driver_123').toString();
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => LeaveNotePage(
                                    partnerId: partnerId,
                                    partnerName: name,
                                  ),
                                ),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.badge_outlined,
                            iconBgColor: const Color(0xFFE0F2FE),
                            iconColor: const Color(0xFF0284C7),
                            title: 'Documents & License',
                            subtitle: 'Driving license, bluebook & ID status',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const RiderDocumentsPage()),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.account_balance_wallet_outlined,
                            iconBgColor: const Color(0xFFDCFCE7),
                            iconColor: const Color(0xFF16A34A),
                            title: 'Payout & COD Cash',
                            subtitle: 'eSewa / Bank account & cash settlement',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const RiderPayoutPage()),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.sos_rounded,
                            iconBgColor: const Color(0xFFFEE2E2),
                            iconColor: const Color(0xFFDC2626),
                            title: 'Emergency & SOS',
                            subtitle: 'Dispatch SOS, emergency contact & helplines',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const RiderEmergencyPage()),
                              );
                            },
                            showDivider: false,
                          ),
                        ]),
                        const SizedBox(height: 16),
                        _buildSettingsGroup([
                          _buildSettingItem(
                            icon: Icons.headset_mic_outlined,
                            iconBgColor: Colors.blue.withValues(alpha: 0.15),
                            iconColor: Colors.blue,
                            title: 'Help & Support',
                            subtitle: 'FAQs, rider support & help center',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const HelpSupportPage()),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.settings_outlined,
                            iconBgColor: Colors.grey.withValues(alpha: 0.2),
                            iconColor: Colors.grey.shade700,
                            title: 'Settings',
                            subtitle: 'Manage app preferences',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const SettingsPage()),
                              );
                            },
                          ),
                          _buildSettingItem(
                            icon: Icons.logout,
                            iconBgColor: Colors.red.withValues(alpha: 0.15),
                            iconColor: Colors.red,
                            title: 'Log Out',
                            subtitle: 'Sign out of your delivery account',
                            onTap: () => _confirmLogout(context, ref),
                            showDivider: false,
                          ),
                        ]),
                        const SizedBox(height: 20),
                        const Center(
                          child: Text(
                            'App Version 1.0.0',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ]),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required String subtitle,
    required String avatarUrl,
    required String vehicle,
  }) {
    final scale = MediaQuery.of(context).size.width / 400;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Action Bar (matches Customer Profile)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * scale,
                vertical: 8 * scale,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(builder: (_) => const NotificationsPage()),
                      );
                    },
                    child: Consumer(
                      builder: (context, ref, _) {
                        final unread = ref.watch(notificationStateProvider).unreadCount;
                        return Stack(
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
                                right: -2,
                                top: -2,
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
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Profile Info Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 28 * scale,
                        backgroundColor: const Color(0xFFE8F5E9),
                        backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl.isEmpty
                            ? Icon(
                                Icons.person,
                                size: 30 * scale,
                                color: const Color(0xFF3BA772),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(4 * scale),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B3D2F),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2 * scale,
                            ),
                          ),
                          child: Icon(
                            Icons.verified_rounded,
                            size: 10 * scale,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 12 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1B3D2F),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2 * scale),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 11 * scale,
                            color: Colors.grey.shade600,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 5 * scale),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(14 * scale),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.two_wheeler_rounded, size: 13 * scale, color: const Color(0xFF1B3D2F)),
                        SizedBox(width: 4 * scale),
                        Text(
                          vehicle,
                          style: TextStyle(
                            fontSize: 10.5 * scale,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1B3D2F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18 * scale),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    return BounceButton(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
              ],
            ),
          ),
          if (showDivider)
            Padding(
              padding: const EdgeInsets.only(left: 50, right: 12),
              child: Divider(height: 1, color: Colors.grey.shade100),
            ),
        ],
      ),
    );
  }
}
