import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/features/admin/products/screens/adminReviewsPage.dart';
import 'package:app/features/admin/products/screens/categoriesPage.dart';
import 'package:app/features/admin/profile/screens/broadcastNotificationPage.dart';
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
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log Out?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to sign out of your admin account?',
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
    final name = (user?['name'] ?? user?['full_name'] ?? user?['username'] ?? 'Dovan Administrator').toString();
    final email = (user?['email'] ?? 'admin@dovan.com').toString();
    final phone = (user?['phone'] ?? '').toString();
    final avatarUrl = (user?['profile_image'] ?? user?['avatar_url'] ?? '').toString();
    final role = (user?['role'] ?? 'Admin').toString().toUpperCase();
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
                name: name,
                subtitle: subtitle,
                avatarUrl: avatarUrl,
                role: role,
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
                          CupertinoPageRoute(builder: (_) => const PersonalInfoPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.category_outlined,
                      iconBgColor: Colors.blue.withValues(alpha: 0.14),
                      iconColor: Colors.blue,
                      title: 'Categories',
                      subtitle: 'Manage store categories, images & colors',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const CategoriesPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.local_offer_outlined,
                      iconBgColor: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFD97706),
                      title: 'Promotions & Offers',
                      subtitle: 'Create promo codes & discount campaigns',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const PromotionsPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.support_agent_outlined,
                      iconBgColor: const Color(0xFFE0F2FE),
                      iconColor: const Color(0xFF0284C7),
                      title: 'Support Tickets',
                      subtitle: 'Review and resolve customer support issues',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const TicketsPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.rate_review_outlined,
                      iconBgColor: const Color(0xFFF3E8FF),
                      iconColor: const Color(0xFF7C3AED),
                      title: 'Customer Reviews',
                      subtitle: 'View ratings & reply to customer feedback',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const AdminReviewsPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.group_outlined,
                      iconBgColor: const Color(0xFFDCFCE7),
                      iconColor: const Color(0xFF16A34A),
                      title: 'Registered Users',
                      subtitle: 'Manage admins, customers & delivery partners',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const UsersPage()),
                        );
                      },
                    ),
                    _buildSettingItem(
                      icon: Icons.notifications_active_outlined,
                      iconBgColor: const Color(0xFFEFF6FF),
                      iconColor: const Color(0xFF2563EB),
                      title: 'Broadcast Notification',
                      subtitle: 'Send announcement to all users at once',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (_) => const BroadcastNotificationPage()),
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
                      subtitle: 'FAQs, admin support & help center',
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
                      subtitle: 'Sign out of your admin account',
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
      ),
    );
  }

  Widget _buildHeaderSection(
    BuildContext context, {
    required String name,
    required String subtitle,
    required String avatarUrl,
    required String role,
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
                        Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 13 * scale,
                          color: const Color(0xFF1B3D2F),
                        ),
                        SizedBox(width: 4 * scale),
                        Text(
                          role,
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
