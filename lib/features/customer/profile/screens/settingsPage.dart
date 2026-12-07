import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/profile/providers/profileProviders.dart';
import 'package:app/features/customer/profile/screens/paymentMethodsPage.dart';
import 'package:app/features/customer/profile/screens/personalInfoPage.dart';
import 'package:app/features/customer/profile/screens/savedAddressesPage.dart';
import 'package:app/features/customer/profile/widgets/settingsComponents.dart';
import 'package:app/features/customer/support/screens/aboutUsPage.dart';
import 'package:app/features/customer/support/screens/helpSupportPage.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool get _pushNotifications => ref.watch(settingsPushNotificationsProvider);

  Future<void> _confirmAndLogout() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Log Out of Dovan?',
      message:
          'Are you sure you want to sign out from your account? You will need to log in again to view your orders and points.',
      confirmLabel: 'Yes, Log Out',
    );

    if (confirmed) {
      await ref.read(authRepositoryProvider).logout();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Logged out successfully!',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  void _navigateTo(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _navigateToProtected(Widget page) {
    if (ref.read(authRepositoryProvider).isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.read(authRepositoryProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF9),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: const Color(0xFFF8FAF9),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Settings',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: -0.2,
            ),
          ),
          centerTitle: true,
        ),
        body: ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: authRepo.authStateNotifier,
          builder: (context, currentUser, _) {
            final isLoggedIn = currentUser != null;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.paddingOf(context).bottom + 60,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SettingsSectionHeader(
                    title: 'Account',
                    subtitle: 'Manage your account and payment details',
                  ),
                  const SizedBox(height: 8),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Personal Information',
                        subtitle: 'View and edit your profile details',
                        onTap: () => _navigateToProtected(const PersonalInfoPage()),
                      ),
                      const SettingsDivider(),
                      SettingsTile(
                        icon: Icons.location_on_outlined,
                        title: 'Saved Addresses',
                        subtitle: 'Manage your saved addresses',
                        onTap: () => _navigateToProtected(const SavedAddressesPage()),
                      ),
                      const SettingsDivider(),
                      SettingsTile(
                        icon: Icons.credit_card_outlined,
                        title: 'Payment Methods',
                        subtitle: 'Add or manage payment methods',
                        onTap: () => _navigateTo(const PaymentMethodsPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SettingsSectionHeader(
                    title: 'Preferences',
                    subtitle: 'Customize your app experience',
                  ),
                  const SizedBox(height: 8),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: Icons.notifications_none_outlined,
                        title: 'Push Notifications',
                        subtitle: 'Stay updated with orders and offers',
                        trailing: Switch.adaptive(
                          value: _pushNotifications,
                          activeTrackColor: AppColors.primary,
                          onChanged: (v) => ref
                              .read(settingsPushNotificationsProvider.notifier)
                              .state = v,
                        ),
                      ),
                      const SettingsDivider(),
                      SettingsTile(
                        icon: Icons.language_outlined,
                        title: 'Language',
                        subtitle: 'Select your preferred language',
                        trailingText: 'English',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SettingsSectionHeader(
                    title: 'Support',
                    subtitle: 'Get help and learn more about us',
                  ),
                  const SizedBox(height: 8),
                  SettingsCard(
                    children: [
                      SettingsTile(
                        icon: Icons.headphones_outlined,
                        title: 'Help Center',
                        subtitle: 'Get help with orders and more',
                        onTap: () => _navigateTo(const HelpSupportPage()),
                      ),
                      const SettingsDivider(),
                      SettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: 'About Us',
                        subtitle: 'Learn more about Dovan',
                        onTap: () => _navigateTo(const AboutUsPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SettingsAuthCard(
                    isLoggedIn: isLoggedIn,
                    onTap: isLoggedIn
                        ? _confirmAndLogout
                        : () => _navigateTo(const AuthPage()),
                  ),
                  const SizedBox(height: 24),
                  const SettingsSecurityFooter(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
