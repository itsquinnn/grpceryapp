import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliveryKpiCard.dart';
import 'package:app/features/delivery/orders/screens/deliveryNavigationPage.dart';

const String _googleMapsPinSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#EA4335" d="M12 2C8.13 2 5 5.13 5 9c0 1.74.63 3.34 1.67 4.58L12 22l5.33-8.42A6.96 6.96 0 0 0 19 9c0-3.87-3.13-7-7-7z"/>
  <path fill="#4285F4" d="M12 2c3.87 0 7 3.13 7 7 0 1.74-.63 3.34-1.67 4.58L12 22V2z"/>
  <path fill="#FBBC04" d="M5.62 11.96A6.97 6.97 0 0 1 5 9c0-1.93.78-3.68 2.05-4.95L12 9l-6.38 2.96z"/>
  <path fill="#34A853" d="M12 14.5 6.67 13.58 12 22l5.33-8.42z"/>
  <circle cx="12" cy="9" r="3" fill="#FFFFFF"/>
</svg>
''';

class DeliveryShiftsPage extends ConsumerStatefulWidget {
  const DeliveryShiftsPage({super.key});

  @override
  ConsumerState<DeliveryShiftsPage> createState() => _DeliveryShiftsPageState();
}

class _DeliveryShiftsPageState extends ConsumerState<DeliveryShiftsPage> {
  late DateTime _selectedDate;
  late final DateTime _today;
  late final List<DateTime> _dates;
  late final ScrollController _scrollController;
  int _selectedTab = 0; // 0 = Remaining, 1 = Completed

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDate = _today;
    _dates = List.generate(31, (i) => _today.add(Duration(days: i - 15)));
    _scrollController = ScrollController(initialScrollOffset: 15 * 58.0 - 120);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(deliveryDashboardNotifierProvider);
    final isTodaySelected = _isSameDay(_selectedDate, _today);
    final remainingOrders = isTodaySelected
        ? [...dashState.pendingAssignments, ...dashState.activeOrders]
        : <dynamic>[];
    final completedOrders = isTodaySelected ? dashState.completedToday : <dynamic>[];
    final monthYear = '${_months[_selectedDate.month - 1]} ${_selectedDate.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Orders',
          style: GoogleFonts.quicksand(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Straight-Line English Calendar Strip
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      monthYear,
                      style: GoogleFonts.quicksand(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    if (!isTodaySelected)
                      GestureDetector(
                        onTap: () {
                          setState(() => _selectedDate = _today);
                          _scrollController.animateTo(
                            15 * 58.0 - 120,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        },
                        child: Text(
                          'Today',
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF185B3A),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 66,
                  child: ListView.separated(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: _dates.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final date = _dates[index];
                      final isSelected = _isSameDay(date, _selectedDate);
                      final isToday = _isSameDay(date, _today);
                      final dayName = _weekdays[date.weekday - 1];

                      return GestureDetector(
                        onTap: () => setState(() => _selectedDate = date),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 50,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF185B3A)
                                  : isToday
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dayName,
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected ? Colors.white70 : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${date.day}',
                                style: GoogleFonts.outfit(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Edge-to-Edge Remaining / Completed Tab Bar combined with Calendar
          Container(
            color: Colors.white,
            child: Row(
              children: [
                _buildOrderTabButton(
                  index: 0,
                  label: 'Remaining',
                  count: remainingOrders.length,
                ),
                _buildOrderTabButton(
                  index: 1,
                  label: 'Completed',
                  count: completedOrders.length,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 10),

          // Orders List
          Expanded(
            child: _selectedTab == 0
                ? _buildOrdersList(remainingOrders, isCompleted: false)
                : _buildOrdersList(completedOrders, isCompleted: true),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTabButton({
    required int index,
    required String label,
    required int count,
  }) {
    final isActive = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? const Color(0xFF16A34A) : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isActive ? const Color(0xFF16A34A) : const Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<dynamic> orders, {required bool isCompleted}) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCompleted ? Icons.check_circle_outline_rounded : Icons.inventory_2_outlined,
              size: 40,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 10),
            Text(
              isCompleted ? 'No completed orders' : 'No remaining orders',
              style: GoogleFonts.outfit(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF475569),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final ord = orders[index] as Map<String, dynamic>;
        if (isCompleted) {
          return DeliveryCompletedCard(order: ord);
        }

        final orderId = ord['id']?.toString() ?? '';
        final shortId = orderId.length >= 8 ? orderId.substring(0, 8) : orderId;
        final customerName = (ord['customer_name'] ?? 'Customer').toString();
        final customerPhone = (ord['customer_phone'] ?? '').toString();
        final address = (ord['delivery_address'] ?? ord['customer_address'] ?? 'Kathmandu').toString();
        final assignedBy = (ord['assigned_by'] ?? ord['admin_name'] ?? 'Dovan Admin').toString();
        final itemCount = (ord['item_count'] as num?)?.toInt() ??
            (ord['items'] is List ? (ord['items'] as List).length : 1);
        final imageUrl = (ord['image_url'] ?? ord['product_image'])?.toString();
        final rawPayment = (ord['payment_method'] ?? 'cash').toString().toLowerCase();
        final isEsewa = rawPayment.contains('esewa');
        final paymentLabel = isEsewa ? 'Paid via eSewa' : 'Paid via Cash';
        final totalPrice = ord['total_price']?.toString() ??
            (ord['total_paise'] != null ? 'Rs ${((ord['total_paise'] as num) / 100).toStringAsFixed(0)}' : null);

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: (imageUrl != null && imageUrl.isNotEmpty)
                        ? Image.network(
                            imageUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildOrderThumbFallback(),
                          )
                        : _buildOrderThumbFallback(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Order #$shortId',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DeliveryNavigationPage(
                                      order: ord,
                                      onOrderUpdated: () => ref.read(deliveryDashboardNotifierProvider.notifier).loadOrdersOnly(),
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: SvgPicture.string(
                                  _googleMapsPinSvg,
                                  width: 22,
                                  height: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$customerName • $address',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.verified_user_outlined, size: 13, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Assigned by $assignedBy',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Text(
                                'Qty: $itemCount',
                                style: GoogleFonts.outfit(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isEsewa ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                paymentLabel,
                                style: GoogleFonts.outfit(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isEsewa ? const Color(0xFF16A34A) : const Color(0xFFB45309),
                                ),
                              ),
                            ),
                            if (totalPrice != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  totalPrice,
                                  style: GoogleFonts.outfit(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (customerPhone.isNotEmpty) ...[
                    OutlinedButton.icon(
                      onPressed: () async {
                        final uri = Uri(scheme: 'tel', path: customerPhone);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.phone_outlined, size: 17, color: Color(0xFF185B3A)),
                      label: Text(
                        'Call',
                        style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final ok = await ref.read(deliveryRepositoryProvider).performAction(
                          orderId,
                          'deliver',
                          notes: 'Marked delivered from Orders tab.',
                        );
                        if (!mounted) return;
                        if (ok) {
                          AppToast.success(context, 'Order #$shortId marked as delivered');
                          ref.read(deliveryDashboardNotifierProvider.notifier).loadOrdersOnly();
                        } else {
                          AppToast.error(context, 'Failed to mark order as delivered');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185B3A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 17, color: Colors.white),
                      label: Text(
                        'Mark Delivered',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderThumbFallback() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF185B3A), size: 26),
    );
  }
}
