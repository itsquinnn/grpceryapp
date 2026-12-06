import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/features/delivery/dashboard/providers/deliveryDashboardProviders.dart';
import 'package:app/features/delivery/dashboard/widgets/deliveryKpiCard.dart';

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

  // Historical completed deliveries for Overall / Year / Month / Date Range views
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
          colorScheme: const ColorScheme.light(primary: Color(0xFF185B3A)),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_toDate.isBefore(_fromDate)) {
          _toDate = _fromDate;
        }
      } else {
        _toDate = picked;
        if (_fromDate.isAfter(_toDate)) {
          _fromDate = _toDate;
        }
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Order Details',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Tabs: Overall | Year | Month | Date Range
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildFilterChip(0, 'Overall'),
                      _buildFilterChip(1, 'Year'),
                      _buildFilterChip(2, 'Month'),
                      _buildFilterChip(3, 'Dates'),
                    ],
                  ),
                ),
                if (_filterMode == 1) ...[
                  const SizedBox(height: 12),
                  _buildStepperBar(
                    label: 'Year: $_selectedYear',
                    onPrev: () => setState(() => _selectedYear--),
                    onNext: _selectedYear < now.year
                        ? () => setState(() => _selectedYear++)
                        : null,
                  ),
                ] else if (_filterMode == 2) ...[
                  const SizedBox(height: 12),
                  _buildStepperBar(
                    label: '${_months[_selectedMonth - 1]} $_selectedYear',
                    onPrev: () {
                      setState(() {
                        if (_selectedMonth == 1) {
                          _selectedMonth = 12;
                          _selectedYear--;
                        } else {
                          _selectedMonth--;
                        }
                      });
                    },
                    onNext: (_selectedYear < now.year ||
                            (_selectedYear == now.year &&
                                _selectedMonth < now.month))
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
                  ),
                ] else if (_filterMode == 3) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateButton(
                          label: 'From Date',
                          value: _fmt(_fromDate),
                          onTap: () => _pickDate(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDateButton(
                          label: 'To Date',
                          value: _fmt(_toDate),
                          onTap: () => _pickDate(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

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
                    color: const Color(0xFF185B3A),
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
                            color: const Color(0xFF475569),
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

  Widget _buildFilterChip(int mode, String label) {
    final active = _filterMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filterMode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF185B3A) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepperBar({
    required String label,
    required VoidCallback onPrev,
    required VoidCallback? onNext,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF0F172A)),
            visualDensity: VisualDensity.compact,
          ),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.chevron_right_rounded,
              color: onNext != null
                  ? const Color(0xFF0F172A)
                  : const Color(0xFFCBD5E1),
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13.5,
                  color: Color(0xFF185B3A),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
