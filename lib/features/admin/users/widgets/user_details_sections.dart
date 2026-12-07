import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/admin/users/widgets/user_role_sheet.dart';

/// Hero identity card at the top of [UserDetailsPage] with avatar, interactive
/// status & role badges, provider badge, email, and 5 quick-action tiles.
class UserHeroIdentityCard extends StatelessWidget {
  final String name;
  final String email;
  final String username;
  final String provider;
  final dynamic avatar;
  final String currentRole;
  final String currentStatus;
  final VoidCallback onTapStatus;
  final VoidCallback onTapRole;
  final VoidCallback onTapNotify;
  final VoidCallback onTapPoints;
  final VoidCallback onTapDelete;

  const UserHeroIdentityCard({
    super.key,
    required this.name,
    required this.email,
    required this.username,
    required this.provider,
    required this.avatar,
    required this.currentRole,
    required this.currentStatus,
    required this.onTapStatus,
    required this.onTapRole,
    required this.onTapNotify,
    required this.onTapPoints,
    required this.onTapDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color roleBg = AppColors.infoSoft;
    Color roleText = AppColors.info;
    String roleDisplay = 'CUSTOMER';
    if (currentRole == 'admin') {
      roleBg = const Color(0xFFFAF5FF);
      roleText = const Color(0xFF9333EA);
      roleDisplay = 'ADMIN';
    } else if (currentRole.contains('delivery')) {
      roleBg = const Color(0xFFFFFBEB);
      roleText = AppColors.warning;
      roleDisplay = 'DELIVERY';
    }

    Color statusBg = AppColors.primaryMint;
    Color statusBorder = const Color(0xFF86EFAC);
    Color statusText = const Color(0xFF15803D);
    Color statusDot = AppColors.success;
    String statusDisplay = 'ACTIVE';
    if (currentStatus == 'suspended' || currentStatus == 'banned') {
      statusBg = AppColors.dangerSoft;
      statusBorder = const Color(0xFFFCA5A5);
      statusText = const Color(0xFFB91C1C);
      statusDot = const Color(0xFFE11D48);
      statusDisplay = 'SUSPENDED';
    } else if (currentStatus == 'inactive') {
      statusBg = AppColors.divider;
      statusBorder = const Color(0xFFCBD5E1);
      statusText = const Color(0xFF64748B);
      statusDot = AppColors.textMuted;
      statusDisplay = 'INACTIVE';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
                ),
                child: ClipOval(
                  child: avatar != null && avatar.toString().isNotEmpty
                      ? Image.network(
                          avatar.toString(),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _initial(),
                        )
                      : _initial(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        InkWell(
                          onTap: onTapStatus,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: statusBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(color: statusDot, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusDisplay,
                                  style: GoogleFonts.outfit(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: statusText,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(Icons.keyboard_arrow_down_rounded, size: 12, color: statusText),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onTapRole,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: roleBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  roleDisplay,
                                  style: GoogleFonts.outfit(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: roleText,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(Icons.keyboard_arrow_down_rounded, size: 12, color: roleText),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (username.isNotEmpty) ...[
                          Text(
                            '@$username',
                            style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppColors.divider,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                provider.contains('GOOGLE')
                                    ? Icons.g_mobiledata_rounded
                                    : (provider.contains('APPLE') ? Icons.apple_rounded : Icons.mail_outline_rounded),
                                size: 12,
                                color: const Color(0xFF64748B),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                provider,
                                style: GoogleFonts.outfit(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email.isNotEmpty ? email : 'No email provided',
                      style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _QuickActionTile(icon: Icons.notifications_active_outlined, label: 'Notify', color: AppColors.primary, onTap: onTapNotify),
              _QuickActionTile(icon: Icons.stars_rounded, label: 'Points', color: AppColors.warning, onTap: onTapPoints),
              _QuickActionTile(icon: Icons.manage_accounts_outlined, label: 'Role', color: const Color(0xFF7C3AED), onTap: onTapRole),
              _QuickActionTile(icon: Icons.shield_outlined, label: 'Status', color: AppColors.success, onTap: onTapStatus),
              _QuickActionTile(icon: Icons.delete_outline_rounded, label: 'Delete', color: AppColors.danger, onTap: onTapDelete),
            ],
          ),
        ],
      ),
    );
  }

  Widget _initial() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'U',
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 26, color: AppColors.primary),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Executive green gradient loyalty & lifetime metrics banner.
class UserLoyaltyMetricsBanner extends StatelessWidget {
  final String loyaltyTier;
  final dynamic pointsBalance;
  final dynamic totalSpentMoney;
  final dynamic totalOrdersCount;

  const UserLoyaltyMetricsBanner({
    super.key,
    required this.loyaltyTier,
    required this.pointsBalance,
    required this.totalSpentMoney,
    required this.totalOrdersCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF0F3D27)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFBBF24), size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lifetime & Rewards',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: Text(
                  '$loyaltyTier Member'.toUpperCase(),
                  maxLines: 1,
                  style: GoogleFonts.outfit(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFFDE68A),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metricPill('Points', '$pointsBalance Pts', Icons.stars_rounded, const Color(0xFFFDE68A)),
              const SizedBox(width: 8),
              _metricPill('Spent', 'Rs $totalSpentMoney', Icons.account_balance_wallet_outlined, Colors.white),
              const SizedBox(width: 8),
              _metricPill('Orders', '$totalOrdersCount', Icons.shopping_bag_outlined, Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(String label, String value, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: GoogleFonts.outfit(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grouped Account & Security card for [UserDetailsPage].
class UserAccountSecurityCard extends StatelessWidget {
  final String displayName;
  final String? selectedGender;
  final dynamic lastLoginAt;
  final dynamic createdAt;
  final VoidCallback onEditAccount;
  final VoidCallback onOpenSession;
  final VoidCallback onOpenNotifications;

  const UserAccountSecurityCard({
    super.key,
    required this.displayName,
    required this.selectedGender,
    required this.lastLoginAt,
    required this.createdAt,
    required this.onEditAccount,
    required this.onOpenSession,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return _GroupedNavCard(
      children: [
        _UserDetailsNavRow(
          icon: Icons.person_outline_rounded,
          iconBg: const Color(0xFFF0FDF4),
          iconColor: AppColors.primary,
          title: 'Account Information',
          subtitle: '$displayName • ${selectedGender ?? 'Not specified'} • Password',
          onTap: onEditAccount,
          isFirst: true,
        ),
        const Divider(height: 1, indent: 70, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.security_rounded,
          iconBg: AppColors.infoSoft,
          iconColor: AppColors.info,
          title: 'Session & Audit Logs',
          subtitle:
              'Active ${formatAdminDateTime(lastLoginAt)} • Joined ${formatAdminDateTime(createdAt).split('•').first.trim()}',
          onTap: onOpenSession,
        ),
        const Divider(height: 1, indent: 70, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.notifications_active_rounded,
          iconBg: const Color(0xFFFAF5FF),
          iconColor: const Color(0xFF7C3AED),
          title: 'Notifications & Alert Logs',
          subtitle: 'See sent notifications, alerts & delivery messages',
          onTap: onOpenNotifications,
          isLast: true,
        ),
      ],
    );
  }
}

/// Grouped Activity & Records card with all 7 user activity categories.
class UserActivityRecordsCard extends StatelessWidget {
  final ValueChanged<String> onOpenCategory;

  const UserActivityRecordsCard({
    super.key,
    required this.onOpenCategory,
  });

  @override
  Widget build(BuildContext context) {
    return _GroupedNavCard(
      children: [
        _UserDetailsNavRow(
          icon: Icons.shopping_bag_outlined,
          iconBg: const Color(0xFFF0FDF4),
          iconColor: AppColors.primary,
          title: 'Orders & Purchases',
          subtitle: 'Orders, purchases & payment history',
          onTap: () => onOpenCategory('orders'),
          isFirst: true,
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.stars_rounded,
          iconBg: AppColors.warningSoft,
          iconColor: AppColors.warning,
          title: 'Points & Rewards Ledger',
          subtitle: 'Loyalty points balance & transaction ledger',
          onTap: () => onOpenCategory('points'),
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.shopping_cart_outlined,
          iconBg: AppColors.infoSoft,
          iconColor: AppColors.info,
          title: 'Active Shopping Cart',
          subtitle: 'Current cart items & pending checkout',
          onTap: () => onOpenCategory('cart'),
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.notifications_active_outlined,
          iconBg: const Color(0xFFFAF5FF),
          iconColor: const Color(0xFF7C3AED),
          title: 'Direct Push Notifications',
          subtitle: 'Direct notifications & sent messages',
          onTap: () => onOpenCategory('notifications'),
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.location_on_outlined,
          iconBg: const Color(0xFFECFDF5),
          iconColor: const Color(0xFF059669),
          title: 'Saved Delivery Addresses',
          subtitle: 'Shipping addresses & recipient details',
          onTap: () => onOpenCategory('addresses'),
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.rate_review_outlined,
          iconBg: const Color(0xFFFFF7ED),
          iconColor: const Color(0xFFEA580C),
          title: 'Product Reviews & Ratings',
          subtitle: 'Customer reviews & product feedback',
          onTap: () => onOpenCategory('reviews'),
        ),
        const Divider(height: 1, indent: 68, color: AppColors.divider),
        _UserDetailsNavRow(
          icon: Icons.favorite_outline_rounded,
          iconBg: const Color(0xFFFFF1F2),
          iconColor: const Color(0xFFE11D48),
          title: 'Saved Wishlist & Favorites',
          subtitle: 'Saved products & bookmarked items',
          onTap: () => onOpenCategory('favorites'),
          isLast: true,
        ),
      ],
    );
  }
}

class _GroupedNavCard extends StatelessWidget {
  final List<Widget> children;
  const _GroupedNavCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _UserDetailsNavRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  const _UserDetailsNavRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(18) : Radius.zero,
      bottom: isLast ? const Radius.circular(18) : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF64748B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
