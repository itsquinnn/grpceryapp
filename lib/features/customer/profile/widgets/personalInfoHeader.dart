import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/explore/screens/promotionsPage.dart';
import 'package:app/features/customer/orders/screens/orderHistoryPage.dart';
import 'package:app/features/customer/profile/screens/wishlistPage.dart';

class PersonalInfoHeader extends StatelessWidget {
  final String name;
  final String username;
  final String email;
  final String? avatarUrl;
  final String tier;
  final String createdAt;
  final int totalOrders;
  final int wishlistCount;
  final int vouchersCount;
  final bool isRider;
  final VoidCallback onAvatarTap;

  const PersonalInfoHeader({
    super.key,
    required this.name,
    required this.username,
    required this.email,
    required this.avatarUrl,
    required this.tier,
    required this.createdAt,
    required this.totalOrders,
    required this.wishlistCount,
    required this.vouchersCount,
    required this.isRider,
    required this.onAvatarTap,
  });

  String _formatJoinDate(String dateStr) {
    if (dateStr.isEmpty) return 'Member';
    try {
      final d = DateTime.parse(dateStr);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return 'Member since ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return 'Member';
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty
        ? name.substring(0, 1).toUpperCase()
        : (username.isNotEmpty ? username.substring(0, 1).toUpperCase() : 'U');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            GestureDetector(
              onTap: onAvatarTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFE8F5EE),
                    ),
                    child: ClipOval(
                      child: avatarUrl != null && avatarUrl!.isNotEmpty
                          ? Image.network(
                              avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _AvatarInitial(initials: initials),
                            )
                          : _AvatarInitial(initials: initials),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isNotEmpty ? name : 'User',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (username.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      '@$username',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ] else if (email.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      email,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (!isRider) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warningSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.shield_rounded,
                                size: 10,
                                color: Color(0xFFB45309),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '$tier Member',
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (createdAt.isNotEmpty) const SizedBox(width: 8),
                      ],
                      if (createdAt.isNotEmpty)
                        Flexible(
                          child: Text(
                            _formatJoinDate(createdAt),
                            style: GoogleFonts.outfit(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isRider) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCounter(
                  icon: Icons.shopping_bag_outlined,
                  count: '$totalOrders',
                  label: 'Orders',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrderHistoryPage()),
                  ),
                ),
                const _StatVerticalDivider(),
                _StatCounter(
                  icon: Icons.favorite_border_rounded,
                  count: '$wishlistCount',
                  label: 'Wishlist',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WishlistPage()),
                  ),
                ),
                const _StatVerticalDivider(),
                _StatCounter(
                  icon: Icons.local_offer_outlined,
                  count: '$vouchersCount',
                  label: 'Vouchers',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PromotionsPage()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AvatarInitial extends StatelessWidget {
  final String initials;
  const _AvatarInitial({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: GoogleFonts.outfit(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _StatCounter extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final VoidCallback onTap;

  const _StatCounter({
    required this.icon,
    required this.count,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF64748B)),
            const SizedBox(height: 4),
            Text(
              count,
              style: GoogleFonts.outfit(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatVerticalDivider extends StatelessWidget {
  const _StatVerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.border,
    );
  }
}
