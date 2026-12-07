import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_settings_group.dart';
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
import 'package:app/features/delivery/profile/widgets/delivery_profile_header.dart';

class DeliveryProfilePage extends ConsumerWidget {
  const DeliveryProfilePage({super.key});

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Log Out?',
      message:
          'Are you sure you want to sign out of your delivery partner account?',
      confirmLabel: 'Log Out',
    );
    if (confirmed) {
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
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (err, _) => Center(
            child: Text(
              'Failed to load profile: $err',
              style: GoogleFonts.outfit(color: const Color(0xFF64748B)),
            ),
          ),
          data: (data) {
            final partner = data.partner;
            final name =
                (partner?['full_name'] ?? user?['name'] ?? 'Delivery Partner')
                    .toString();
            final email =
                (partner?['email'] ?? user?['email'] ?? '').toString();
            final phone =
                (partner?['phone'] ?? user?['phone'] ?? '').toString();
            final avatarUrl = (partner?['profile_image'] ??
                    user?['profile_image'] ??
                    user?['avatar_url'] ??
                    '')
                .toString();
            final vehicle =
                (partner?['vehicle_type'] ?? 'Bike').toString().toUpperCase();
            final subtitle = phone.isNotEmpty && email.isNotEmpty
                ? '$phone • $email'
                : (email.isNotEmpty ? email : phone);

            return RefreshIndicator(
              onRefresh: () =>
                  ref.refresh(deliveryProfileFutureProvider.future),
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: DeliveryProfileHeader(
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
                              subtitle:
                                  'Name, phone number & account details',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) =>
                                      const PersonalInfoPage(isRider: true),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.two_wheeler_rounded,
                              iconBgColor: Colors.blue.withValues(alpha: 0.14),
                              iconColor: Colors.blue,
                              title: 'Vehicle Details',
                              subtitle:
                                  'Verified $vehicle • Active for deliveries',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => RiderVehiclePage(
                                    initialVehicleType: vehicle,
                                  ),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.receipt_long_outlined,
                              iconBgColor: AppColors.primaryMint,
                              iconColor: AppColors.success,
                              title: 'Order Details',
                              subtitle:
                                  'Total orders by overall, month, year & dates',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const RiderOrderStatsPage(),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.event_busy_outlined,
                              iconBgColor: AppColors.warningSoft,
                              iconColor: AppColors.warning,
                              title: 'Leave Note',
                              subtitle: 'Apply for leave • From date to date',
                              onTap: () {
                                final partnerId =
                                    (partner?['id'] ?? 'driver_123').toString();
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
                            AppSettingTile(
                              icon: Icons.badge_outlined,
                              iconBgColor: const Color(0xFFE0F2FE),
                              iconColor: const Color(0xFF0284C7),
                              title: 'Documents & License',
                              subtitle:
                                  'Driving license, bluebook & ID status',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const RiderDocumentsPage(),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.account_balance_wallet_outlined,
                              iconBgColor: AppColors.primaryMint,
                              iconColor: AppColors.success,
                              title: 'Payout & COD Cash',
                              subtitle:
                                  'eSewa / Bank account & cash settlement',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const RiderPayoutPage(),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.sos_rounded,
                              iconBgColor: AppColors.dangerSoft,
                              iconColor: AppColors.danger,
                              title: 'Emergency & SOS',
                              subtitle:
                                  'Dispatch SOS, emergency contact & helplines',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const RiderEmergencyPage(),
                                ),
                              ),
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
                              subtitle: 'FAQs, rider support & help center',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const HelpSupportPage(),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.settings_outlined,
                              iconBgColor: Colors.grey.withValues(alpha: 0.2),
                              iconColor: Colors.grey.shade700,
                              title: 'Settings',
                              subtitle: 'Manage app preferences',
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const SettingsPage(),
                                ),
                              ),
                            ),
                            AppSettingTile(
                              icon: Icons.logout,
                              iconBgColor: Colors.red.withValues(alpha: 0.15),
                              iconColor: Colors.red,
                              title: 'Log Out',
                              subtitle: 'Sign out of your delivery account',
                              onTap: () => _handleLogout(context, ref),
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
            );
          },
        ),
      ),
    );
  }
}
