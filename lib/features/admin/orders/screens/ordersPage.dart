import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/orders/providers/adminOrderProviders.dart';
import 'package:app/features/admin/orders/screens/orderDetailsPage.dart';
import 'package:app/features/admin/orders/widgets/admin_order_card.dart';
import 'package:app/features/admin/orders/widgets/admin_orders_skeleton.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  late final AnimationController _skeletonController;
  late final Animation<Color?> _skeletonAnimation;

  static const List<String> _statusTabs = [
    'All',
    'Pending',
    'Packed',
    'On the way',
    'Delivered',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _skeletonAnimation = ColorTween(
      begin: const Color(0xFFF1F5F9),
      end: const Color(0xFFE2E8F0),
    ).animate(_skeletonController);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _skeletonController.dispose();
    super.dispose();
  }

  Future<void> _updateOrderStatus(dynamic orderId, String newStatus) async {
    HapticFeedback.mediumImpact();
    try {
      final success = await ref
          .read(adminOrdersNotifierProvider.notifier)
          .updateOrderStatus(orderId, newStatus);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order status updated to $newStatus',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error updating order status: $e');
    }
  }

  List<dynamic> _filterOrders(
    List<dynamic> orders,
    String selectedStatus,
    String searchQuery,
    String selectedSort,
  ) {
    List<dynamic> list = List.from(orders);

    if (selectedStatus != 'All') {
      list = list.where((o) {
        final s = (o['status'] ?? '').toString().toLowerCase();
        return s == selectedStatus.toLowerCase();
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((o) {
        final id = (o['id'] ?? '').toString().toLowerCase();
        final addr = (o['destination_address'] ??
                o['delivery_address'] ??
                o['address_snapshot']?['address'] ??
                '')
            .toString()
            .toLowerCase();
        final user = o['account'] ?? o['user'] ?? o['users'] ?? {};
        final name = (user['name'] ?? user['full_name'] ?? o['customer_name'] ?? '')
            .toString()
            .toLowerCase();
        final phone = (user['phone'] ?? o['customer_phone'] ?? o['phone'] ?? '')
            .toString()
            .toLowerCase();
        return id.contains(q) || addr.contains(q) || name.contains(q) || phone.contains(q);
      }).toList();
    }

    if (selectedSort == 'Newest') {
      list.sort((a, b) {
        final dtA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(1970);
        final dtB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(1970);
        return dtB.compareTo(dtA);
      });
    } else if (selectedSort == 'Oldest') {
      list.sort((a, b) {
        final dtA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(1970);
        final dtB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(1970);
        return dtA.compareTo(dtB);
      });
    } else if (selectedSort == 'Highest') {
      list.sort((a, b) {
        final amtA = (a['total_paise'] ??
                a['total_amount_paise'] ??
                ((a['total_amount'] ?? 0) * 100) as num)
            .toDouble();
        final amtB = (b['total_paise'] ??
                b['total_amount_paise'] ??
                ((b['total_amount'] ?? 0) * 100) as num)
            .toDouble();
        return amtB.compareTo(amtA);
      });
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(adminOrdersNotifierProvider);
    final selectedStatus = ref.watch(adminOrderStatusFilterProvider);
    final searchQuery = ref.watch(adminOrderSearchQueryProvider);
    final selectedSort = ref.watch(adminOrderSortProvider);
    final filtered = _filterOrders(ordersState.orders, selectedStatus, searchQuery, selectedSort);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 19),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        titleSpacing: Navigator.canPop(context) ? 0 : 16,
        title: Row(
          children: [
            Text(
              'Manage Orders',
              style: GoogleFonts.outfit(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${ordersState.orders.length}',
                style: GoogleFonts.outfit(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF15803D),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Always-visible Search & Sort Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: _searchCtrl,
                    hintText: 'Search by Order ID, customer, address...',
                    query: searchQuery,
                    onChanged: (val) =>
                        ref.read(adminOrderSearchQueryProvider.notifier).state = val,
                    onClear: () {
                      _searchCtrl.clear();
                      ref.read(adminOrderSearchQueryProvider.notifier).state = '';
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedSort,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                      style: GoogleFonts.outfit(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Newest', child: Text('Newest')),
                        DropdownMenuItem(value: 'Oldest', child: Text('Oldest')),
                        DropdownMenuItem(value: 'Highest', child: Text('Highest')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(adminOrderSortProvider.notifier).state = val;
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Status Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _statusTabs
                    .map(
                      (label) => AdminOrderStatusChip(
                        label: label,
                        isSelected: selectedStatus == label,
                        onTap: () => ref.read(adminOrderStatusFilterProvider.notifier).state = label,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Orders List
          Expanded(
            child: ordersState.isLoading
                ? AdminOrdersSkeletonList(skeletonAnimation: _skeletonAnimation)
                : filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.local_shipping_rounded,
                                  size: 42,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                searchQuery.isNotEmpty
                                    ? 'No orders matching "$searchQuery"'
                                    : (selectedStatus == 'All'
                                        ? 'No Orders Yet'
                                        : 'No $selectedStatus Orders'),
                                style: GoogleFonts.outfit(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                searchQuery.isNotEmpty
                                    ? 'Try checking for typos or clearing your search filter.'
                                    : (selectedStatus == 'All'
                                        ? 'Customer store orders and delivery dispatches will appear here in real-time.'
                                        : 'There are currently no customer orders under the "$selectedStatus" status filter.'),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF185B3A),
                        onRefresh: () =>
                            ref.read(adminOrdersNotifierProvider.notifier).fetchOrders(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 40),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final order = filtered[index] as Map<String, dynamic>;
                            return AdminOrderCard(
                              order: order,
                              onUpdateStatus: _updateOrderStatus,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderDetailsPage(
                                      order: order,
                                      onStatusUpdate: _updateOrderStatus,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
