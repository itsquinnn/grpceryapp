import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_settings_group.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/explore/screens/promotionsPage.dart';
import 'package:app/features/customer/orders/screens/orderHistoryPage.dart';
import 'package:app/features/customer/profile/screens/paymentMethodsPage.dart';
import 'package:app/features/customer/profile/screens/personalInfoPage.dart';
import 'package:app/features/customer/profile/screens/savedAddressesPage.dart';
import 'package:app/features/customer/profile/screens/settingsPage.dart';
import 'package:app/features/customer/profile/screens/wishlistPage.dart';
import 'package:app/features/customer/profile/widgets/profileBanners.dart';
import 'package:app/features/customer/profile/widgets/profileHeaderSection.dart';
import 'package:app/features/customer/submissions/screens/submissionsPage.dart';
import 'package:app/features/customer/support/screens/helpSupportPage.dart';
import 'package:app/features/customer/support/screens/reviewsPage.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  void _navigateToProtectedPage(BuildContext context, Widget target) {
    if (ref.read(authRepositoryProvider).isLoggedIn) {
      Navigator.push(context, CupertinoPageRoute(builder: (_) => target));
    } else {
      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => const AuthPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: ref.read(authRepositoryProvider).authStateNotifier,
      builder: (context, currentUser, _) {
        final isLoggedIn = currentUser != null;
        final userName = isLoggedIn
            ? (currentUser['name']?.toString() ?? 'User')
            : 'Hello, Guest!';
        final userEmail = isLoggedIn
            ? (currentUser['email']?.toString() ?? '')
            : 'Log in / Sign up to unlock full features\nand get the best experience.';

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: const Color(0xFFF9F9F9),
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ProfileHeaderSection(
                    isLoggedIn: isLoggedIn,
                    userName: userName,
                    userEmail: userEmail,
                    currentUser: currentUser,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      if (!isLoggedIn) ...[
                        const JoinDovanBanner(),
                        const SizedBox(height: 24),
                      ] else
                        const SizedBox(height: 20),
                      _buildSectionHeader('My Account', 'View Profile', () {
                        _navigateToProtectedPage(
                          context,
                          const PersonalInfoPage(),
                        );
                      }),
                      const SizedBox(height: 12),
                      AppSettingsGroup(
                        children: [
                          AppSettingTile(
                            icon: Icons.location_on,
                            iconBgColor: AppColors.primarySoft,
                            iconColor: const Color(0xFF42A769),
                            title: 'Saved Addresses',
                            subtitle: 'Manage your delivery addresses',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const SavedAddressesPage(),
                            ),
                          ),
                          AppSettingTile(
                            icon: Icons.credit_card,
                            iconBgColor: AppColors.primarySoft,
                            iconColor: const Color(0xFF42A769),
                            title: 'Payment Methods',
                            subtitle: 'Add or manage payment options',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const PaymentMethodsPage(),
                            ),
                          ),
                          AppSettingTile(
                            icon: Icons.shopping_bag_outlined,
                            iconBgColor: Colors.orange.withValues(alpha: 0.15),
                            iconColor: Colors.orange,
                            title: 'Order History',
                            subtitle: 'View and track your past orders',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const OrderHistoryPage(),
                            ),
                          ),
                          AppSettingTile(
                            icon: Icons.star_border,
                            iconBgColor: Colors.purple.withValues(alpha: 0.15),
                            iconColor: Colors.purple,
                            title: 'My Reviews',
                            subtitle: 'Reviews & ratings for your orders',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const ReviewsPage(),
                            ),
                          ),
                          AppSettingTile(
                            icon: Icons.favorite_border,
                            iconBgColor: Colors.red.withValues(alpha: 0.15),
                            iconColor: Colors.red,
                            title: 'Wishlist',
                            subtitle: 'Your saved items',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const WishlistPage(),
                            ),
                          ),
                          AppSettingTile(
                            icon: Icons.storefront_outlined,
                            iconBgColor: AppColors.primary.withValues(alpha: 0.15),
                            iconColor: AppColors.primary,
                            title: 'Product Management',
                            subtitle: 'Sell products & manage submissions',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const SubmissionsPage(),
                            ),
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      AppSettingsGroup(
                        children: [
                          AppSettingTile(
                            icon: Icons.local_offer_outlined,
                            iconBgColor: AppColors.primarySoft,
                            iconColor: const Color(0xFF42A769),
                            title: 'Promotions & Offers',
                            subtitle: 'Grab best deals and discounts',
                            onTap: () => _navigateToProtectedPage(
                              context,
                              const PromotionsPage(),
                            ),
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      AppSettingsGroup(
                        children: [
                          AppSettingTile(
                            icon: Icons.headset_mic_outlined,
                            iconBgColor: Colors.blue.withValues(alpha: 0.15),
                            iconColor: Colors.blue,
                            title: 'Help & Support',
                            subtitle: 'FAQs, support & help center',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const HelpSupportPage(),
                                ),
                              );
                            },
                          ),
                          AppSettingTile(
                            icon: Icons.settings_outlined,
                            iconBgColor: Colors.grey.withValues(alpha: 0.2),
                            iconColor: Colors.grey.shade700,
                            title: 'Settings',
                            subtitle: 'Manage app preferences',
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const SettingsPage(),
                                ),
                              );
                            },
                            showDivider: isLoggedIn,
                          ),
                          if (isLoggedIn)
                            AppSettingTile(
                              icon: Icons.logout,
                              iconBgColor: Colors.red.withValues(alpha: 0.15),
                              iconColor: Colors.red,
                              title: 'Log Out',
                              subtitle: 'Sign out of your account',
                              onTap: () async {
                                await ref.read(authRepositoryProvider).logout();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Logged out successfully!'),
                                      backgroundColor: Color(0xFF42A769),
                                    ),
                                  );
                                }
                              },
                              showDivider: false,
                            ),
                        ],
                      ),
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
          ),
        );
      },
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
                  color: AppColors.primaryLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.primaryLight,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
