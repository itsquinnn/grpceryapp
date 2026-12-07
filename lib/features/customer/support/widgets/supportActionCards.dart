import 'package:flutter/material.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/bounceButton.dart';

class SupportHeroBanner extends StatelessWidget {
  const SupportHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primarySoft, Color(0xFFF1F8F4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4EBDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 6,
            bottom: -8,
            top: -8,
            child: Image.asset(
              'assets/images/support_headset.png',
              width: 105,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 105,
              top: 18,
              bottom: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'How can we help you?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2022),
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "We're here 24/7 to assist with any questions.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5A6B62),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SupportContactCardsRow extends StatelessWidget {
  final VoidCallback onLiveChatTap;
  final VoidCallback onCallUsTap;

  const SupportContactCardsRow({
    super.key,
    required this.onLiveChatTap,
    required this.onCallUsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ContactActionCard(
            onTap: onLiveChatTap,
            icon: Icons.chat_bubble_outline_rounded,
            iconBgColor: AppColors.primarySoft,
            iconColor: const Color(0xFF2E7D32),
            title: 'Talk with Us',
            subtitle: 'Instant messaging',
            subtitleColor: const Color(0xFF717784),
            subtitleWeight: FontWeight.normal,
            ctaLabel: 'Start Conversation',
            ctaFontSize: 11.5,
            ctaFontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ContactActionCard(
            onTap: onCallUsTap,
            icon: Icons.phone_in_talk_rounded,
            iconBgColor: AppColors.divider,
            iconColor: const Color(0xFF1E2022),
            title: 'Call Us',
            subtitle: 'Direct helpline',
            subtitleColor: const Color(0xFF2E7D32),
            subtitleWeight: FontWeight.w600,
            ctaLabel: 'Mon-Sat 9am-6pm',
            ctaFontSize: 11,
            ctaFontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ContactActionCard extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final FontWeight subtitleWeight;
  final String ctaLabel;
  final double ctaFontSize;
  final FontWeight ctaFontWeight;

  const _ContactActionCard({
    required this.onTap,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.subtitleWeight,
    required this.ctaLabel,
    required this.ctaFontSize,
    required this.ctaFontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return BounceButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFECEFF1), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1E2022),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: subtitleColor,
                fontWeight: subtitleWeight,
                fontSize: 11.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ctaLabel,
                  style: TextStyle(
                    fontSize: ctaFontSize,
                    fontWeight: ctaFontWeight,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF2E7D32),
                  size: 14,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SupportGuaranteeBanner extends StatelessWidget {
  const SupportGuaranteeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4EBDC), width: 1),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: Color(0xFF2E7D32),
            size: 18,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Satisfaction Guaranteed • Dedicated 24/7 Support',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                color: Color(0xFF1B3D2F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
