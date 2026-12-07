import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';

/// Shared social login, role quick-login, security note, mode switch, and guest footer
/// used by both LoginPage and SignupPage.
class AuthSocialSection extends ConsumerWidget {
  final bool isLoading;
  final String switchPromptText;
  final String switchActionText;
  final VoidCallback onSwitchAction;

  const AuthSocialSection({
    super.key,
    required this.isLoading,
    required this.switchPromptText,
    required this.switchActionText,
    required this.onSwitchAction,
  });

  Future<void> _quickLogin(
    BuildContext context,
    WidgetRef ref,
    String role,
  ) async {
    await ref.read(authRepositoryProvider).quickLoginAsRole(role);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Social Logins Divider
        Row(
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'or continue with',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
          ],
        ),
        const SizedBox(height: 16),

        // Google OAuth
        OutlinedButton.icon(
          onPressed: () async {
            try {
              await ref.read(authRepositoryProvider).loginWithOAuth('google');
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Google Login Failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          icon: SvgPicture.asset('assets/icons/google.svg', width: 24, height: 24),
          label: const Text(
            'Continue with Google',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: Colors.grey.shade300, width: 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Role Quick-Login Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => _quickLogin(context, ref, 'admin'),
                icon: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: Color(0xFF1E523A),
                  size: 20,
                ),
                label: const Text(
                  'As Admin',
                  style: TextStyle(
                    color: Color(0xFF1E523A),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFF0F8F2),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: BorderSide(
                    color: const Color(0xFF1E523A).withValues(alpha: 0.35),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => _quickLogin(context, ref, 'delivery_man'),
                icon: const Icon(
                  Icons.delivery_dining_outlined,
                  color: Color(0xFF1E523A),
                  size: 20,
                ),
                label: const Text(
                  'As Delivery',
                  style: TextStyle(
                    color: Color(0xFF1E523A),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFF0F8F2),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: BorderSide(
                    color: const Color(0xFF1E523A).withValues(alpha: 0.35),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Security Reassurance
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F8F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF39A968).withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, color: Color(0xFF39A968), size: 18),
              SizedBox(width: 8),
              Text(
                'Your data is safe and secure with us.',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Toggle Sign up / Login
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              switchPromptText,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            GestureDetector(
              onTap: onSwitchAction,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: Text(
                  switchActionText,
                  style: const TextStyle(
                    color: Color(0xFF1E523A),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Skip / Guest Mode Button
        Center(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_outline,
                    color: Color(0xFF1E523A),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Continue as Guest',
                    style: TextStyle(
                      color: Color(0xFF1E523A),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
