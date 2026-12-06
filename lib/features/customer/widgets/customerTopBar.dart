import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/topBar.dart';
import 'package:app/features/customer/home/screens/searchPage.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/profile/screens/settingsPage.dart';

/// Customer top navigation bar displaying the Dovan brand logo, live notification unread badge, and profile avatar.
class CustomerTopBar extends ConsumerWidget implements PreferredSizeWidget {
  final double horizontalPadding;
  final Color? backgroundColor;
  final VoidCallback? onSearchTap;

  const CustomerTopBar({
    super.key,
    this.horizontalPadding = 20.0,
    this.backgroundColor,
    this.onSearchTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 6.0, bottom: 8.0),
      child: TopBar(
        backgroundColor: backgroundColor,
        horizontalPadding: horizontalPadding,
        verticalPadding: 4.0,
        customActions: _buildCustomerActions(context, ref),
      ),
    );
  }

  List<Widget> _buildCustomerActions(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationStateProvider).unreadCount;

    return [
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (onSearchTap != null) {
            onSearchTap!();
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchPage()),
            );
          }
        },
        child: const Padding(
          padding: EdgeInsets.all(4),
          child: Icon(
            Icons.search_rounded,
            size: 20,
            color: Color(0xFF4A4A4A),
          ),
        ),
      ),
      const SizedBox(width: 8),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NotificationsPage(),
            ),
          );
        },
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
      ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: ref.read(authRepositoryProvider).authStateNotifier,
        builder: (context, user, _) {
          final avatar = user?['profile_image'] ?? user?['avatar_url'];
          final hasAvatar = avatar != null && avatar.toString().isNotEmpty;

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              );
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF185B3A).withValues(alpha: 0.2),
                  width: 1.2,
                ),
              ),
              child: ClipOval(
                child: hasAvatar
                    ? Image.network(
                        avatar.toString(),
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: Color(0xFF0F172A),
                            size: 17,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: Color(0xFF0F172A),
                          size: 17,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    ];
  }
}

/// Standard Customer AppBar with identical height, alignment, and actions across all customer tabs.
class CustomerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final double toolbarHeight;
  final VoidCallback? onSearchTap;

  const CustomerAppBar({
    super.key,
    this.automaticallyImplyLeading = false,
    this.backgroundColor,
    this.toolbarHeight = 56.0,
    this.onSearchTap,
  });

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      toolbarHeight: toolbarHeight,
      backgroundColor: backgroundColor ?? const Color(0xFFF8F9FA),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      centerTitle: false,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleSpacing: 0,
      title: CustomerTopBar(onSearchTap: onSearchTap),
    );
  }
}

/// Standard Customer SliverAppBar with identical height, alignment, and actions for sliver scroll views.
class CustomerSliverAppBar extends StatelessWidget {
  final bool pinned;
  final bool automaticallyImplyLeading;
  final Color? backgroundColor;
  final double toolbarHeight;
  final VoidCallback? onSearchTap;

  const CustomerSliverAppBar({
    super.key,
    this.pinned = true,
    this.automaticallyImplyLeading = false,
    this.backgroundColor,
    this.toolbarHeight = 56.0,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      pinned: pinned,
      toolbarHeight: toolbarHeight,
      backgroundColor: backgroundColor ?? const Color(0xFFF8F9FA),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      centerTitle: false,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleSpacing: 0,
      title: CustomerTopBar(onSearchTap: onSearchTap),
    );
  }
}
