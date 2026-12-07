import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_settings_group.dart';
import 'package:app/features/admin/products/screens/adminReviewsPage.dart';
import 'package:app/features/admin/products/screens/categoriesPage.dart';
import 'package:app/features/admin/profile/screens/broadcastNotificationPage.dart';
import 'package:app/features/admin/profile/screens/customerHomeConfigPage.dart';
import 'package:app/features/admin/promotions/screens/promotionsPage.dart';
import 'package:app/features/admin/tickets/screens/ticketsPage.dart';
import 'package:app/features/admin/users/screens/usersPage.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/customer/profile/screens/personalInfoPage.dart';
import 'package:app/features/customer/profile/screens/settingsPage.dart';
import 'package:app/features/customer/support/screens/helpSupportPage.dart';

class AdminProfilePage extends ConsumerWidget {
  const AdminProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Log Out?',
      message: 'Are you sure you want to sign out of your admin account?',
      confirmLabel: 'Log Out',
    );
    if (confirm) {
      await ref.read(authRepositoryProvider).logout();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, CupertinoPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    final name = (user?['name'] ?? user?['full_name'] ?? user?['username'] ?? 'Dovan Administrator').toString();
    final email = (user?['email'] ?? 'admin@dovan.com').toString();
    final phone = (user?['phone'] ?? '').toString();
    final avatarUrl = (user?['profile_image'] ?? user?['avatar_url'] ?? '').toString();
    final subtitle = phone.isNotEmpty && email.isNotEmpty
        ? '$phone • $email'
        : (email.isNotEmpty ? email : phone);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        body: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeaderSection(
                context,
                ref,
                name: name,
                subtitle: subtitle,
                avatarUrl: avatarUrl,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 20),
                  Text(
                    'Admin Account',
                    style: GoogleFonts.quicksand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppSettingsGroup(
                    children: [
                      AppSettingTile(
                        icon: Icons.person_outline_rounded,
                        iconBgColor: AppColors.primarySoft,
                        iconColor: AppColors.primary,
                        title: 'Personal Information',
                        subtitle: 'Name, phone number & account details',
                        onTap: () => _push(context, const PersonalInfoPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.category_outlined,
                        iconBgColor: Colors.blue.withValues(alpha: 0.14),
                        iconColor: Colors.blue,
                        title: 'Categories',
                        subtitle: 'Manage store categories, images & colors',
                        onTap: () => _push(context, const CategoriesPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.local_offer_outlined,
                        iconBgColor: AppColors.warningSoft,
                        iconColor: AppColors.warning,
                        title: 'Promotions & Offers',
                        subtitle: 'Create promo codes & discount campaigns',
                        onTap: () => _push(context, const PromotionsPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.support_agent_outlined,
                        iconBgColor: const Color(0xFFE0F2FE),
                        iconColor: const Color(0xFF0284C7),
                        title: 'Support Tickets',
                        subtitle: 'Review and resolve customer support issues',
                        onTap: () => _push(context, const TicketsPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.rate_review_outlined,
                        iconBgColor: const Color(0xFFF3E8FF),
                        iconColor: const Color(0xFF7C3AED),
                        title: 'Customer Reviews',
                        subtitle: 'View ratings & reply to customer feedback',
                        onTap: () => _push(context, const AdminReviewsPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.group_outlined,
                        iconBgColor: AppColors.primaryMint,
                        iconColor: AppColors.success,
                        title: 'Registered Users',
                        subtitle: 'Manage admins, customers & delivery partners',
                        onTap: () => _push(context, const UsersPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.home_outlined,
                        iconBgColor: AppColors.primarySoft,
                        iconColor: AppColors.primary,
                        title: 'Home',
                        subtitle: "Control customer home sections, Today's Deals & more",
                        onTap: () => _push(context, const CustomerHomeConfigPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.notifications_active_outlined,
                        iconBgColor: AppColors.infoSoft,
                        iconColor: AppColors.info,
                        title: 'Broadcast Notification',
                        subtitle: 'Send announcement to all users at once',
                        onTap: () => _push(context, const BroadcastNotificationPage()),
                        showDivider: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppSettingsGroup(
                    children: [
                      AppSettingTile(
                        icon: Icons.headset_mic_outlined,
                        iconBgColor: Colors.blue.withValues(alpha: 0.15),
                        iconColor: Colors.blue,
                        title: 'Help & Support',
                        subtitle: 'FAQs, admin support & help center',
                        onTap: () => _push(context, const HelpSupportPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.settings_outlined,
                        iconBgColor: Colors.grey.withValues(alpha: 0.2),
                        iconColor: Colors.grey.shade700,
                        title: 'Settings',
                        subtitle: 'Manage app preferences',
                        onTap: () => _push(context, const SettingsPage()),
                      ),
                      AppSettingTile(
                        icon: Icons.logout,
                        iconBgColor: Colors.red.withValues(alpha: 0.15),
                        iconColor: Colors.red,
                        title: 'Log Out',
                        subtitle: 'Sign out of your admin account',
                        onTap: () => _confirmLogout(context, ref),
                        showDivider: false,
                      ),
                    ],
                  ),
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
      ),
    );
  }

  Widget _buildHeaderSection(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required String subtitle,
    required String avatarUrl,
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 8 * scale),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () => _push(context, const SettingsPage()),
                    child: const Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: Color(0xFF4A4A4A),
                    ),
                  ),
                  SizedBox(width: 14 * scale),
                  GestureDetector(
                    onTap: () => _push(context, const NotificationsPage()),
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 28 * scale,
                        backgroundColor: AppColors.primarySoft,
                        backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl.isEmpty
                            ? Icon(
                                Icons.person,
                                size: 30 * scale,
                                color: AppColors.primaryLight,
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
                            border: Border.all(color: Colors.white, width: 2 * scale),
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
                  GestureDetector(
                    onTap: () => _confirmLogout(context, ref),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(14 * scale),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            size: 13 * scale,
                            color: AppColors.danger,
                          ),
                          SizedBox(width: 4 * scale),
                          Text(
                            'Log Out',
                            style: TextStyle(
                              fontSize: 10.5 * scale,
                              fontWeight: FontWeight.bold,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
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
}
