import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/orders/providers/orderProviders.dart';
import 'package:app/features/customer/orders/screens/orderDetailPage.dart';
import 'package:app/features/customer/screens/mainPage.dart';

class OrderHistoryPage extends ConsumerWidget {
  const OrderHistoryPage({super.key});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Canceled':
      case 'Cancelled':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      case 'Packed':
        return Colors.brown;
      case 'On the way':
        return Colors.blue;
      case 'Delivered':
      default:
        return const Color(0xFF42A769);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Canceled':
      case 'Cancelled':
        return const Color(0xFFFFEBEE);
      case 'Pending':
        return Colors.orange.shade50;
      case 'Packed':
        return Colors.brown.shade50;
      case 'On the way':
        return Colors.blue.shade50;
      case 'Delivered':
      default:
        return AppColors.primarySoft;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2D2D2D), size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Order History',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: _buildPreviousOrderView(context, ref),
      ),
    );
  }

  Widget _buildPreviousOrderView(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authRepositoryProvider).isLoggedIn;
    if (!isLoggedIn) {
      return Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthPage()));
          },
          child: const Text('Log In to view orders'),
        ),
      );
    }

    final previousOrdersAsync = ref.watch(previousOrdersFutureProvider);
    return previousOrdersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF42A769))),
      error: (err, _) => Center(child: Text('Error loading orders: $err')),
      data: (previousOrders) {
        if (previousOrders.isEmpty) {
          return AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            subtitle: 'Your completed and past orders will appear here.',
            actionLabel: 'Browse Products',
            onAction: () {
              ref.read(customerMainTabIndexProvider.notifier).state = 0;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          itemCount: previousOrders.length,
          itemBuilder: (context, index) {
            final order = previousOrders[index];
            final orderItems = order['order_items'] as List? ?? [];
            final orderId = (order['id'] ?? '').toString();
            final store = (order['store'] ?? 'Dovan Store').toString();
            final status = (order['status'] ?? 'Delivered').toString();
            final createdAt = order['created_at'] != null ? order['created_at'].toString().substring(0, 10) : '';
            final totalPaise = (order['total_paise'] as num?)?.toInt() ?? 0;
            final totalRs = (totalPaise / 100).toStringAsFixed(0);
            final totalItems = orderItems.fold<int>(
              0,
              (sum, item) => sum + ((item['quantity'] as num?)?.toInt() ?? 1),
            );

            String? imageUrl;
            if (orderItems.isNotEmpty) {
              final firstItem = orderItems[0];
              imageUrl = firstItem['image_url_snapshot']?.toString() ??
                  firstItem['products']?['image']?.toString();
            }
            final displayImage = (imageUrl != null && imageUrl.isNotEmpty)
                ? imageUrl
                : 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=150&q=80';

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              displayImage,
                              width: 58,
                              height: 58,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 58,
                                height: 58,
                                color: Colors.grey.shade100,
                                child: const Icon(Icons.broken_image_rounded, color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  store,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E2022),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Order #$orderId',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  createdAt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade400,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(status),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getStatusColor(status).withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _getStatusColor(status),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  status,
                                  style: TextStyle(
                                    color: _getStatusColor(status),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rs $totalRs • $totalItems ${totalItems == 1 ? 'Item' : 'Items'}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E2022),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderDetailPage(order: order),
                                ),
                              );
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                Text(
                                  'View Detail',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 10,
                                  color: Colors.grey.shade500,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24, color: Color(0xFFF0F2F5)),
              ],
            );
          },
        );
      },
    );
  }
}
