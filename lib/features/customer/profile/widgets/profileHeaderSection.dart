import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/notifications/providers/notificationState.dart';
import 'package:app/features/customer/notifications/screens/notificationsPage.dart';
import 'package:app/features/customer/profile/screens/settingsPage.dart';

class ProfileHeaderSection extends StatelessWidget {
  final bool isLoggedIn;
  final String userName;
  final String userEmail;
  final Map<String, dynamic>? currentUser;

  const ProfileHeaderSection({
    super.key,
    required this.isLoggedIn,
    required this.userName,
    required this.userEmail,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.of(context).size.width / 400;
    final avatarRaw = currentUser != null
        ? (currentUser!['avatar_url'] ?? currentUser!['profile_image'])?.toString()
        : null;
    final hasAvatar = isLoggedIn && avatarRaw != null && avatarRaw.isNotEmpty;

    return Container(
      color: Colors.white,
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
                        CupertinoPageRoute(
                          builder: (context) => const NotificationsPage(),
                        ),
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
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const SettingsPage(),
                        ),
                      );
                    },
                    child: SvgPicture.asset(
                      'assets/icons/ic_settings.svg',
                      width: 18.5,
                      height: 18.5,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF4A4A4A),
                        BlendMode.srcIn,
                      ),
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
                        backgroundImage: hasAvatar ? NetworkImage(avatarRaw) : null,
                        child: !hasAvatar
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
                            border: Border.all(
                              color: Colors.white,
                              width: 2 * scale,
                            ),
                          ),
                          child: Icon(
                            Icons.camera_alt,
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
                          userName,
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
                          userEmail,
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
                  if (!isLoggedIn)
                    BounceButton(
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const AuthPage(),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16 * scale,
                          vertical: 10 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20 * scale),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Login / Register',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
            SizedBox(height: 20 * scale),
          ],
        ),
      ),
    );
  }
}
