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
import 'package:app/features/customer/profile/widgets/profileBanners.dart';
import 'package:app/features/customer/support/screens/helpSupportPage.dart';
import 'package:app/features/delivery/profile/providers/deliveryProfileProviders.dart';
import 'package:app/features/delivery/profile/widgets/deliveryProfileStats.dart';
import 'package:app/features/delivery/shifts/screens/deliveryShiftsPage.dart';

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
            final reviews = data.reviews;
            final overallRating = data.overallRating;
            final name = (partner?['full_name'] ?? user?['name'] ?? 'Delivery Partner').toString();
            final email = (partner?['email'] ?? user?['email'] ?? '').toString();
            final phone = (partner?['phone'] ?? user?['phone'] ?? '').toString();
            final avatarUrl = (partner?['profile_image'] ?? user?['profile_image'] ?? user?['avatar_url'] ?? '').toString();
            final vehicle = (partner?['vehicle_type'] ?? 'Bike').toString().toUpperCase();
            final completedCount = partner?['completed_deliveries_count'] ?? 0;
            final earnedRs = ((partner?['total_earned_paise'] ?? 0) / 100).toStringAsFixed(0);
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
                      completedCount: '$completedCount',
                      overallRating: overallRating,
                      earnedRs: earnedRs,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 20),
                        _buildSectionHeader('Rider Account', 'View Profile', () {
                          Navigator.push(
                            context,
                            CupertinoPageRoute(builder: (_) => const PersonalInfoPage()),
                          );
                        }),
                        const SizedBox(height: 12),
                        _buildSettingsGroup([
                          _buildSettingItem(
                            icon: Icons.access_time_rounded,
                            iconBgColor: const Color(0xFFE8F5E9),
                            iconColor: const Color(0xFF42A769),
                            title: 'Working Hours & Shifts',
                            subtitle: 'Manage clock-in, clock-out & shift logs',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(builder: (_) => const DeliveryShiftsPage()),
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
                                CupertinoPageRoute(builder: (_) => const PersonalInfoPage()),
                              );
                            },
                            showDivider: false,
                          ),
                        ]),
                        const SizedBox(height: 24),
                        _buildRatingsSection(overallRating, reviews),
                        const SizedBox(height: 24),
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
                        const SizedBox(height: 24),
                        const ProfilePrivacyBanner(),
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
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
    required String completedCount,
    required double overallRating,
    required String earnedRs,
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
                              width: 24 * scale,
                              height: 24 * scale,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF4A4A4A),
                                BlendMode.srcIn,
                              ),
                            ),
                            if (unread > 0)
                              Positioned(
                                right: -2 * scale,
                                top: -2 * scale,
                                child: Container(
                                  padding: EdgeInsets.all(3 * scale),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    unread > 99 ? '99+' : unread.toString(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8 * scale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 16 * scale),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                    child: SvgPicture.asset(
                      'assets/icons/ic_settings.svg',
                      width: 24 * scale,
                      height: 24 * scale,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF4A4A4A),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  SizedBox(width: 14 * scale),
                  GestureDetector(
                    onTap: () => _confirmLogout(context, ref),
                    child: Container(
                      padding: EdgeInsets.all(5 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFECDD3)),
                      ),
                      child: Icon(
                        Icons.logout_rounded,
                        size: 16 * scale,
                        color: const Color(0xFFE11D48),
                      ),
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
            SizedBox(height: 16 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              child: Divider(height: 1, color: Colors.grey.shade100),
            ),
            // Combined Rider Stats Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 14 * scale),
              child: Row(
                children: [
                  _buildStatFeature(
                    Icons.local_shipping_outlined,
                    completedCount,
                    'Deliveries',
                  ),
                  Container(height: 36, width: 1, color: Colors.grey.shade100),
                  _buildStatFeature(
                    Icons.star_rounded,
                    '${overallRating.toStringAsFixed(1)} ★',
                    'Rating',
                    isHighlight: true,
                  ),
                  Container(height: 36, width: 1, color: Colors.grey.shade100),
                  _buildStatFeature(
                    Icons.account_balance_wallet_outlined,
                    'Rs $earnedRs',
                    'Earnings',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatFeature(
    IconData icon,
    String value,
    String subtitle, {
    bool isHighlight = false,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(isHighlight ? 10 : 8),
            decoration: BoxDecoration(
              color: isHighlight ? const Color(0xFFFFF9E6) : const Color(0xFFF4FBF4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isHighlight ? const Color(0xFFE6C117) : const Color(0xFF3BA772),
              size: isHighlight ? 20 : 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: isHighlight ? 18 : 15,
              fontWeight: FontWeight.w800,
              color: isHighlight ? const Color(0xFFB39200) : const Color(0xFF1B3D2F),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsSection(double overallRating, List<dynamic> reviews) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ratings & Customer Feedback',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            children: [
              Row(
                children: [
                  Column(
                    children: [
                      Text(
                        overallRating.toStringAsFixed(1),
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1B3D2F),
                        ),
                      ),
                      Row(
                        children: List.generate(
                          5,
                          (_) => const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${reviews.length} reviews',
                        style: GoogleFonts.outfit(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DeliveryRatingBar(label: 'Delivery Speed', rating: 4.9, color: Color(0xFF10B981)),
                        SizedBox(height: 6),
                        DeliveryRatingBar(label: 'Communication', rating: 4.8, color: Color(0xFF3B82F6)),
                        SizedBox(height: 6),
                        DeliveryRatingBar(label: 'Careful Handling', rating: 5.0, color: Color(0xFF8B5CF6)),
                      ],
                    ),
                  ),
                ],
              ),
              if (reviews.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Colors.grey.shade100),
                ),
                ...reviews.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final rev = entry.value;
                  final customerName = (rev['customer_name'] ?? 'Customer').toString();
                  final rating = (rev['rating'] as num?)?.toInt() ?? 5;
                  final text = (rev['review_text'] ?? rev['comment'] ?? 'Great delivery!').toString();
                  return Padding(
                    padding: EdgeInsets.only(bottom: idx == reviews.length - 1 ? 0 : 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                            Row(
                              children: List.generate(
                                rating,
                                (_) => const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF59E0B)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          text,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    String title,
    String actionText,
    VoidCallback onAction,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        GestureDetector(
          onTap: onAction,
          child: Row(
            children: [
              Text(
                actionText,
                style: const TextStyle(
                  color: Color(0xFF3BA772),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF3BA772),
                size: 16,
              ),
            ],
          ),
        ),
      ],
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
