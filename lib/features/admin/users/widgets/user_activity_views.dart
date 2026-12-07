import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/admin/orders/screens/orderDetailsPage.dart';
import 'package:app/features/admin/orders/widgets/addressLocationMapWidget.dart';
import 'package:app/features/admin/users/widgets/user_role_sheet.dart';

/// Animated shimmer skeleton list shown while user activity records load.
class UserActivitySkeletonList extends StatelessWidget {
  final Animation<Color?> animation;

  const UserActivitySkeletonList({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final shimmer = animation.value ?? AppColors.divider;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(12)),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 130,
                              height: 14,
                              decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 85,
                              height: 11,
                              decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: 55,
                      height: 22,
                      decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(8)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(width: double.infinity, height: 1, color: AppColors.background),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(color: shimmer, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 160,
                      height: 12,
                      decoration: BoxDecoration(color: shimmer, borderRadius: BorderRadius.circular(4)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class UserOrdersActivityView extends StatelessWidget {
  final List<dynamic> orders;
  const UserOrdersActivityView({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const AppEmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'No Order History',
        subtitle: 'No order history found for this user.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final o = orders[i];
        final status = (o['status'] ?? 'Pending').toString();
        final total = o['total_amount'] ?? '0';
        final date = formatAdminDateTime(o['created_at']);
        final items = (o['order_items'] ?? []) as List;
        final idStr = o['id']?.toString() ?? '';
        final shortId = idStr.length >= 8 ? idStr.substring(0, 8) : idStr;

        Color statusBg = AppColors.warningSoft;
        Color statusText = AppColors.warning;
        if (status.toLowerCase() == 'delivered') {
          statusBg = AppColors.primaryMint;
          statusText = const Color(0xFF15803D);
        } else if (status.toLowerCase() == 'cancelled') {
          statusBg = AppColors.dangerSoft;
          statusText = const Color(0xFFB91C1C);
        }

        final discrepancyKm = (o['location_discrepancy_km'] as num?)?.toDouble() ?? 0.0;
        final isFraudFlagged = o['is_fraud_flagged'] == true || discrepancyKm > 15;
        final snapshot = o['address_snapshot'] is Map ? o['address_snapshot'] as Map : null;
        final destAddress = o['destination_address']?.toString() ??
            (snapshot != null ? (snapshot['address'] ?? snapshot['street'] ?? snapshot['details'])?.toString() : null) ??
            'Delivery Address';

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFraudFlagged ? const Color(0xFFFDA4AF) : AppColors.border,
              width: isFraudFlagged ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsPage(order: o))),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order #$shortId',
                              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(date, style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textMuted)),
                          ],
                        ),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Rs $total',
                                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(6)),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: statusText,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textMuted),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFFE11D48)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            destAddress,
                            style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: isFraudFlagged ? AppColors.dangerSoft : AppColors.primaryMint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isFraudFlagged ? Icons.warning_amber_rounded : Icons.shield_rounded,
                                size: 12,
                                color: isFraudFlagged ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isFraudFlagged
                                    ? 'High Risk: ${discrepancyKm.toStringAsFixed(1)} km discrepancy'
                                    : (discrepancyKm > 0
                                        ? 'GPS Verified • ${discrepancyKm.toStringAsFixed(1)} km'
                                        : 'GPS Verified • Match'),
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isFraudFlagged ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${items.length} item(s) • Details →',
                          style: GoogleFonts.outfit(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class UserPointsActivityView extends StatelessWidget {
  final dynamic pointsBalance;
  final List<dynamic> pointsLedger;
  final VoidCallback onAdjustPoints;

  const UserPointsActivityView({
    super.key,
    required this.pointsBalance,
    required this.pointsLedger,
    required this.onAdjustPoints,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.stars_rounded, color: AppColors.warning, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Loyalty Balance',
                      style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF92400E)),
                    ),
                    Text(
                      '${pointsBalance ?? 0} Points',
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF78350F)),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onAdjustPoints,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 14),
                label: Text('Adjust', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
        Expanded(
          child: pointsLedger.isEmpty
              ? const AppEmptyState(
                  icon: Icons.stars_rounded,
                  title: 'No Points History',
                  subtitle: 'No points or rewards ledger history.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pointsLedger.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final p = pointsLedger[i];
                    final delta = int.tryParse(p['delta'].toString()) ?? 0;
                    final isEarned = delta > 0;
                    final reason = p['reason'] ?? 'Reward';
                    final date = formatAdminDateTime(p['created_at']);

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isEarned ? AppColors.primaryMint : AppColors.dangerSoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isEarned ? Icons.add_rounded : Icons.remove_rounded,
                              size: 16,
                              color: isEarned ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  reason.toString().replaceAll('_', ' ').toUpperCase(),
                                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(date, style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          Text(
                            '${isEarned ? '+' : ''}$delta Pts',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isEarned ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class UserCartActivityView extends StatelessWidget {
  final List<dynamic> cart;
  const UserCartActivityView({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return const AppEmptyState(
        icon: Icons.remove_shopping_cart_outlined,
        title: 'Cart Empty',
        subtitle: 'User cart is currently empty.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: cart.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = cart[i];
        final product = item['products'] ?? {};
        final qty = item['quantity'] ?? 1;
        final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0;
        final img = (product['image'] ?? product['thumbnail'] ?? '').toString();

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _productThumbnail(img),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (product['title'] ?? 'Product').toString(),
                      style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text('Qty: $qty × Rs $price', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B))),
                  ],
                ),
              ),
              Text(
                'Rs ${price * qty}',
                style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
            ],
          ),
        );
      },
    );
  }
}

class UserNotificationsActivityView extends StatelessWidget {
  final List<dynamic> notifications;
  final VoidCallback onCompose;

  const UserNotificationsActivityView({
    super.key,
    required this.notifications,
    required this.onCompose,
  });

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_off_outlined,
        title: 'No Notifications Yet',
        subtitle: 'No push notifications or system alerts have been sent to this user yet.',
        actionLabel: 'Send Push Notification',
        onAction: onCompose,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        if (i == 0) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE9D5FF)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded, size: 18, color: Color(0xFF7C3AED)),
                    const SizedBox(width: 8),
                    Text(
                      '${notifications.length} Notification(s) Sent',
                      style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF581C87)),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onCompose,
                  icon: const Icon(Icons.send_rounded, size: 14),
                  label: Text('Compose', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        }

        final n = notifications[i - 1];
        final title = (n['title'] ?? 'Notification').toString();
        final body = (n['body'] ?? n['message'] ?? '').toString();
        final date = formatAdminDateTime(n['created_at']);
        final isRead = n['is_read'] == true;
        final data = n['data'] is Map ? n['data'] as Map : null;
        final rawType = (data?['type'] ?? n['type'] ?? '').toString().toLowerCase();

        IconData typeIcon = Icons.notifications_rounded;
        Color typeColor = const Color(0xFF7C3AED);
        Color typeBg = const Color(0xFFFAF5FF);
        String typeLabel = 'ALERT';

        if (rawType.contains('order') || title.toLowerCase().contains('order')) {
          typeIcon = Icons.local_shipping_outlined;
          typeColor = AppColors.success;
          typeBg = const Color(0xFFF0FDF4);
          typeLabel = 'ORDER UPDATE';
        } else if (rawType.contains('promo') ||
            rawType.contains('reward') ||
            rawType.contains('point') ||
            title.toLowerCase().contains('reward')) {
          typeIcon = Icons.stars_rounded;
          typeColor = AppColors.warning;
          typeBg = AppColors.warningSoft;
          typeLabel = 'REWARD';
        } else if (rawType.contains('security') || rawType.contains('login') || rawType.contains('session')) {
          typeIcon = Icons.shield_outlined;
          typeColor = AppColors.info;
          typeBg = AppColors.infoSoft;
          typeLabel = 'SECURITY';
        }

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(color: typeBg, borderRadius: BorderRadius.circular(6)),
                        child: Icon(typeIcon, size: 13, color: typeColor),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: typeBg, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          typeLabel,
                          style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w800, color: typeColor),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isRead ? AppColors.primaryMint : AppColors.infoSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isRead ? 'READ' : 'UNREAD',
                          style: GoogleFonts.outfit(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: isRead ? const Color(0xFF15803D) : AppColors.info,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(date, style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              if (body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(body, style: GoogleFonts.outfit(fontSize: 12.5, color: AppColors.textSecondary, height: 1.35)),
              ],
              if (data?['order_id'] != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    'Order #${data!['order_id'].toString().length > 8 ? data['order_id'].toString().substring(0, 8) : data['order_id']}',
                    style: GoogleFonts.outfit(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class UserAddressesActivityView extends StatelessWidget {
  final List<dynamic> addresses;
  const UserAddressesActivityView({super.key, required this.addresses});

  @override
  Widget build(BuildContext context) {
    if (addresses.isEmpty) {
      return const AppEmptyState(
        icon: Icons.location_off_outlined,
        title: 'No Addresses Saved',
        subtitle: 'No delivery addresses saved.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: addresses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final a = addresses[i];
        final label = (a['label'] ?? 'Home').toString();
        final isDefault = a['is_default'] == true;
        final recName = (a['name'] ?? '').toString();
        final phone = (a['phone'] ?? '').toString();
        final street = (a['street'] ?? '').toString();
        final details = (a['details'] ?? '').toString();

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDefault ? const Color(0xFF86EFAC) : AppColors.border,
              width: isDefault ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(color: AppColors.infoSoft, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          label.toUpperCase(),
                          style: GoogleFonts.outfit(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.info),
                        ),
                      ),
                      if (isDefault) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                          decoration: BoxDecoration(color: AppColors.primaryMint, borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            'DEFAULT',
                            style: GoogleFonts.outfit(fontSize: 9.5, fontWeight: FontWeight.w800, color: const Color(0xFF15803D)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (phone.isNotEmpty)
                    Text(phone, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                ],
              ),
              const SizedBox(height: 8),
              if (recName.isNotEmpty)
                Text(recName, style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text(street, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF334155))),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(details, style: GoogleFonts.outfit(fontSize: 11.5, color: AppColors.textMuted)),
              ],
              AddressLocationMapWidget(address: a),
            ],
          ),
        );
      },
    );
  }
}

class UserReviewsActivityView extends StatelessWidget {
  final List<dynamic> reviews;
  const UserReviewsActivityView({super.key, required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const AppEmptyState(
        icon: Icons.rate_review_outlined,
        title: 'No Reviews Yet',
        subtitle: 'No product reviews written yet.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final r = reviews[i];
        final product = r['products'] ?? {};
        final rating = int.tryParse((r['rating'] ?? 5).toString()) ?? 5;
        final experience = (r['experience'] ?? r['comment'] ?? '').toString();

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      (product['title'] ?? 'Product Review').toString(),
                      style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: List.generate(
                      5,
                      (star) => Icon(
                        star < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 15,
                        color: const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ],
              ),
              if (experience.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(experience, style: GoogleFonts.outfit(fontSize: 12.5, color: AppColors.textSecondary)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class UserFavoritesActivityView extends StatelessWidget {
  final List<dynamic> favorites;
  const UserFavoritesActivityView({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
      return const AppEmptyState(
        icon: Icons.favorite_outline_rounded,
        title: 'Empty Wishlist',
        subtitle: 'No products in wishlist.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final f = favorites[i];
        final product = f['products'] ?? {};
        final price = product['price'] ?? '0';
        final img = (product['image'] ?? product['thumbnail'] ?? '').toString();

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _productThumbnail(img),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (product['title'] ?? 'Product').toString(),
                      style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text('Rs $price', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ],
                ),
              ),
              const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48), size: 20),
            ],
          ),
        );
      },
    );
  }
}

Widget _productThumbnail(String img) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: img.isNotEmpty
        ? Image.network(
            img,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 50,
              height: 50,
              color: AppColors.divider,
              child: const Icon(Icons.image_outlined),
            ),
          )
        : Container(
            width: 50,
            height: 50,
            color: AppColors.divider,
            child: const Icon(Icons.image_outlined),
          ),
  );
}
