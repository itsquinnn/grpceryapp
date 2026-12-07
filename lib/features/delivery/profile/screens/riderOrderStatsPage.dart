import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliveryKpiCard.dart';
import 'package:app/features/delivery/profile/widgets/rider_order_stats_filter.dart';

class RiderOrderStatsPage extends ConsumerStatefulWidget {
  const RiderOrderStatsPage({super.key});

  @override
  ConsumerState<RiderOrderStatsPage> createState() =>
      _RiderOrderStatsPageState();
}

class _RiderOrderStatsPageState extends ConsumerState<RiderOrderStatsPage> {
  // 0 = Overall, 1 = Year, 2 = Month, 3 = Date Range
  int _filterMode = 0;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  late DateTime _fromDate;
  late DateTime _toDate;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  late final List<Map<String, dynamic>> _historicalOrders = [
    {
      'id': 'DOV-8790',
      'customer_name': 'Prakash Rai',
      'delivery_address': 'Jawalakhel, Lalitpur',
      'item_count': 3,
      'payment_method': 'esewa',
      'total_price': 'Rs 620',
      'assigned_by': 'Dovan Admin',
      'accepted_by': 'Prakash Rai',
      'delivered_at': DateTime(2026, 12, 4, 14, 20),
    },
    {
      'id': 'DOV-8765',
      'customer_name': 'Nabin Gurung',
      'delivery_address': 'Baluwatar, Kathmandu',
      'item_count': 6,
      'payment_method': 'cash',
      'total_price': 'Rs 980',
      'assigned_by': 'Dovan Admin',
      'accepted_by': 'Nabin Gurung',
      'delivered_at': DateTime(2026, 11, 24, 11, 15),
    },
    {
      'id': 'DOV-8712',
      'customer_name': 'Anita Tamang',
      'delivery_address': 'Boudha, Kathmandu',
      'item_count': 2,
      'payment_method': 'esewa',
      'total_price': 'Rs 350',
      'assigned_by': 'Dovan Admin',
      'accepted_by': 'Anita Tamang',
      'delivered_at': DateTime(2026, 11, 10, 16, 45),
    },
    {
      'id': 'DOV-8504',
      'customer_name': 'Kiran Adhikari',
      'delivery_address': 'Koteshwor, Kathmandu',
      'item_count': 5,
      'payment_method': 'cash',
      'total_price': 'Rs 810',
      'assigned_by': 'Dovan Admin',
      'accepted_by': 'Kiran Adhikari',
      'delivered_at': DateTime(2025, 12, 18, 12, 10),
    },
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _toDate = DateTime(now.year, now.month, now.day);
    _fromDate = _toDate.subtract(const Duration(days: 30));
  }

  String _fmt(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = isFrom ? _fromDate : _toDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(2023, 1, 1),
      lastDate: today,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_toDate.isBefore(_fromDate)) _toDate = _fromDate;
      } else {
        _toDate = picked;
        if (_fromDate.isAfter(_toDate)) _fromDate = _toDate;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(deliveryDashboardNotifierProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final allOrders = <Map<String, dynamic>>[
      ...dashState.completedToday.map((o) => {
            ...Map<String, dynamic>.from(o as Map),
            'delivered_at': today,
          }),
      ..._historicalOrders,
    ];

    final filteredOrders = allOrders.where((ord) {
      final dt = ord['delivered_at'] as DateTime? ?? today;
      final day = DateTime(dt.year, dt.month, dt.day);
      switch (_filterMode) {
        case 1:
          return dt.year == _selectedYear;
        case 2:
          return dt.year == _selectedYear && dt.month == _selectedMonth;
        case 3:
          return !day.isBefore(_fromDate) && !day.isAfter(_toDate);
        default:
          return true;
      }
    }).toList();

    final totalOrdersCount = filteredOrders.length;
    final totalPayout = totalOrdersCount * 50;
    final canGoNextMonth = _selectedYear < now.year ||
        (_selectedYear == now.year && _selectedMonth < now.month);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Order Details',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          RiderOrderStatsFilterBar(
            filterMode: _filterMode,
            selectedYear: _selectedYear,
            fromDateLabel: _fmt(_fromDate),
            toDateLabel: _fmt(_toDate),
            monthLabel: _months[_selectedMonth - 1],
            onModeChanged: (mode) => setState(() => _filterMode = mode),
            onPrevYear: () => setState(() => _selectedYear--),
            onNextYear: _selectedYear < now.year
                ? () => setState(() => _selectedYear++)
                : null,
            onPrevMonth: () {
              setState(() {
                if (_selectedMonth == 1) {
                  _selectedMonth = 12;
                  _selectedYear--;
                } else {
                  _selectedMonth--;
                }
              });
            },
            onNextMonth: canGoNextMonth
                ? () {
                    setState(() {
                      if (_selectedMonth == 12) {
                        _selectedMonth = 1;
                        _selectedYear++;
                      } else {
                        _selectedMonth++;
                      }
                    });
                  }
                : null,
            onPickFromDate: () => _pickDate(isFrom: true),
            onPickToDate: () => _pickDate(isFrom: false),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Total Orders & Payout Summary
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: DeliveryKpiCard(
                    label: 'Total Orders',
                    value: '$totalOrdersCount',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DeliveryKpiCard(
                    label: 'Total Payout',
                    value: 'Rs $totalPayout',
                    icon: Icons.payments_outlined,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),

          // Filtered Completed Orders List
          Expanded(
            child: filteredOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: Color(0xFFCBD5E1),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No completed orders in this period',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filteredOrders.length,
                    itemBuilder: (_, idx) =>
                        DeliveryCompletedCard(order: filteredOrders[idx]),
                  ),
          ),
        ],
      ),
    );
  }
}
