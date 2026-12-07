import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliveryKpiCard.dart';
import 'package:app/features/delivery/shifts/widgets/delivery_calendar_strip.dart';
import 'package:app/features/delivery/shifts/widgets/delivery_completed_details.dart';
import 'package:app/features/delivery/shifts/widgets/delivery_order_card.dart';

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
  int _selectedTab = 0; // 0 = Assigned, 1 = Remaining, 2 = Completed
  Map<String, dynamic>? _selectedCompletedOrder;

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
    final assignedOrders =
        isTodaySelected ? dashState.pendingAssignments : <dynamic>[];
    final remainingOrders =
        isTodaySelected ? dashState.activeOrders : <dynamic>[];
    final completedOrders =
        isTodaySelected ? dashState.completedToday : <dynamic>[];
    final monthYear =
        '${_months[_selectedDate.month - 1]} ${_selectedDate.year}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Orders',
          style: GoogleFonts.quicksand(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeliveryCalendarStrip(
            monthYear: monthYear,
            isTodaySelected: isTodaySelected,
            dates: _dates,
            selectedDate: _selectedDate,
            today: _today,
            scrollController: _scrollController,
            onSelectDate: (date) => setState(() => _selectedDate = date),
            onJumpToToday: () {
              setState(() => _selectedDate = _today);
              _scrollController.animateTo(
                15 * 58.0 - 120,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              );
            },
          ),
          DeliveryOrderTabs(
            selectedTab: _selectedTab,
            assignedCount: assignedOrders.length,
            remainingCount: remainingOrders.length,
            completedCount: completedOrders.length,
            onSelectTab: (idx) => setState(() {
              _selectedTab = idx;
              _selectedCompletedOrder = null;
            }),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.topCenter,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              ),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.15, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: (_selectedTab == 2 && _selectedCompletedOrder != null)
                  ? DeliveryCompletedDetailsView(
                      key: ValueKey(
                        'details-${_selectedCompletedOrder!['id']}',
                      ),
                      order: _selectedCompletedOrder!,
                      onBack: () =>
                          setState(() => _selectedCompletedOrder = null),
                    )
                  : KeyedSubtree(
                      key: ValueKey(
                        'tab-$_selectedTab-${_selectedDate.toIso8601String()}',
                      ),
                      child: _selectedTab == 0
                          ? _buildOrdersList(
                              assignedOrders,
                              isAssigned: true,
                              emptyMessage: 'No assigned orders',
                            )
                          : _selectedTab == 1
                              ? _buildOrdersList(
                                  remainingOrders,
                                  emptyMessage: 'No remaining orders',
                                )
                              : _buildOrdersList(
                                  completedOrders,
                                  isCompleted: true,
                                  emptyMessage: 'No completed orders',
                                ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(
    List<dynamic> orders, {
    bool isAssigned = false,
    bool isCompleted = false,
    required String emptyMessage,
  }) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCompleted
                  ? Icons.check_circle_outline_rounded
                  : Icons.inventory_2_outlined,
              size: 40,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 10),
            Text(
              emptyMessage,
              style: GoogleFonts.outfit(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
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
          return DeliveryCompletedCard(
            order: ord,
            onInfoTap: () => setState(() => _selectedCompletedOrder = ord),
          );
        }
        return DeliveryOrderCard(order: ord, isAssigned: isAssigned);
      },
    );
  }
}
