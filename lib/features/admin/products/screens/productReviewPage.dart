import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/core/widgets/app_filter_button.dart';
import 'package:app/core/widgets/app_filter_sheet.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/products/providers/adminProductProviders.dart';
import 'package:app/features/admin/products/widgets/productRequestCard.dart';

class ProductReviewPage extends ConsumerWidget {
  const ProductReviewPage({super.key});

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref, {
    required Map<String, dynamic> product,
    required String action,
    String? rejectionReason,
  }) async {
    final authRepo = ref.read(authRepositoryProvider);
    final productId = product['id'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/product-approvals');
      final payload = {
        'product_id': productId,
        'action': action,
        if (rejectionReason != null) 'rejection_reason': rejectionReason,
      };

      final res = await http.patch(
        uri,
        headers: {
          ...authRepo.authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (context.mounted) Navigator.pop(context);

      if (res.statusCode == 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                action == 'list_in_store'
                    ? 'Product approved & listed in store!'
                    : 'Product submission rejected',
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              backgroundColor: action == 'list_in_store' ? AppColors.primary : const Color(0xFFE11D48),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
        ref.invalidate(adminProductSubmissionsFutureProvider);
      } else {
        final err = jsonDecode(res.body)['error'] ?? 'Action failed';
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err.toString()), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      debugPrint('[ProductReviewPage] action error: $e');
    }
  }

  void _showRejectDialog(BuildContext context, WidgetRef ref, Map<String, dynamic> product) {
    final reasonCtrl = TextEditingController(text: 'Item does not meet marketplace standards');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Reject Product Request',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (product['title'] ?? 'Product').toString(),
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Reason for rejection',
                hintText: 'Provide feedback to the seller...',
                labelStyle: GoogleFonts.outfit(fontSize: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.outfit(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              final reason = reasonCtrl.text.trim();
              Navigator.pop(ctx);
              _updateStatus(
                context,
                ref,
                product: product,
                action: 'reject',
                rejectionReason: reason,
              );
            },
            child: Text('Reject Request', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showStatusSheet(BuildContext context, WidgetRef ref, String selectedTab) {
    showAppFilterSheet(
      context,
      title: 'Filter by Status',
      selectedKey: selectedTab,
      options: const [
        AppFilterOption(
          key: 'all',
          label: 'All Submissions',
          icon: Icons.list_alt_rounded,
          color: Color(0xFF64748B),
        ),
        AppFilterOption(
          key: 'pending',
          label: 'Pending Requests',
          icon: Icons.pending_actions_rounded,
          color: AppColors.warning,
        ),
        AppFilterOption(
          key: 'listed',
          label: 'Approved & Live',
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.success,
        ),
        AppFilterOption(
          key: 'rejected',
          label: 'Rejected',
          icon: Icons.cancel_outlined,
          color: Color(0xFFE11D48),
        ),
      ],
      onSelected: (key) => ref.read(adminProductReviewTabProvider.notifier).state = key,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(adminProductReviewTabProvider);
    final searchQuery = ref.watch(adminProductSearchQueryProvider);
    final submissionsAsync = ref.watch(adminProductSubmissionsFutureProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product Review & Approvals',
              style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            Text(
              'User product submissions & location tracking',
              style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w500, color: const Color(0xFF64748B)),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: AppSearchBar(
                    hintText: 'Search by title, seller, code...',
                    query: searchQuery,
                    onChanged: (val) => ref.read(adminProductSearchQueryProvider.notifier).state = val,
                  ),
                ),
                const SizedBox(width: 10),
                AppFilterButton(
                  label: 'Status',
                  isActive: selectedTab != 'all',
                  onTap: () => _showStatusSheet(context, ref, selectedTab),
                ),
              ],
            ),
          ),
          Expanded(
            child: submissionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (err, _) => Center(child: Text('Error loading submissions: $err')),
              data: (submissions) {
                final filtered = submissions.where((p) {
                  if (searchQuery.isEmpty) return true;
                  final query = searchQuery.toLowerCase();
                  final title = (p['title'] ?? '').toString().toLowerCase();
                  final code = (p['product_code'] ?? '').toString().toLowerCase();
                  final sellerName = ((p['users'] ?? p['accounts'])?['name'] ?? '').toString().toLowerCase();
                  final location = (p['pickup_address'] ?? p['seller_location'] ?? '').toString().toLowerCase();
                  return title.contains(query) ||
                      code.contains(query) ||
                      sellerName.contains(query) ||
                      location.contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'No product requests found',
                    subtitle: 'User uploaded products for review will appear here.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.refresh(adminProductSubmissionsFutureProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) => AdminProductRequestCard(
                      product: filtered[idx],
                      onReject: (p) => _showRejectDialog(context, ref, p),
                      onApproveAndList: (p) => _updateStatus(context, ref, product: p, action: 'list_in_store'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
