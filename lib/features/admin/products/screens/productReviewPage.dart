import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/di/injection.dart';
import 'package:app/core/config/appConfig.dart';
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
        child: CircularProgressIndicator(color: Color(0xFF185B3A)),
      ),
    );

    try {
      final uri = Uri.parse('${AppConfig.apiUrl}/admin/product-approvals');
      final payload = {
        'product_id': productId,
        'action': action,
        'rejection_reason': ?rejectionReason,
      };

      final res = await http.patch(
        uri,
        headers: {
          ...authRepo.authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (context.mounted) Navigator.pop(context); // pop loading dialog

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
              backgroundColor: action == 'list_in_store' ? const Color(0xFF185B3A) : const Color(0xFFE11D48),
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
            SnackBar(content: Text(err), backgroundColor: Colors.red),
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
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 17, color: const Color(0xFF0F172A)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product['title'] ?? 'Product',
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
              Navigator.pop(ctx);
              _updateStatus(
                context,
                ref,
                product: product,
                action: 'reject',
                rejectionReason: reasonCtrl.text.trim(),
              );
            },
            child: Text('Reject Request', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(adminProductReviewTabProvider);
    final searchQuery = ref.watch(adminProductSearchQueryProvider);
    final submissionsAsync = ref.watch(adminProductSubmissionsFutureProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product Review & Approvals',
              style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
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
          // Search & Status Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            onChanged: (val) => ref.read(adminProductSearchQueryProvider.notifier).state = val,
                            style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
                            decoration: InputDecoration(
                              hintText: 'Search by title, seller, code...',
                              hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () => _showStatusSheet(context, ref, selectedTab),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selectedTab != 'all' ? const Color(0xFF185B3A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedTab != 'all' ? const Color(0xFF185B3A) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: selectedTab != 'all' ? Colors.white : const Color(0xFF334155),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Status',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: selectedTab != 'all' ? Colors.white : const Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Submissions List
          Expanded(
            child: submissionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A))),
              error: (err, _) => Center(child: Text('Error loading submissions: $err')),
              data: (submissions) {
                final filtered = submissions.where((p) {
                  if (searchQuery.isEmpty) return true;
                  final query = searchQuery.toLowerCase();
                  final title = (p['title'] ?? '').toString().toLowerCase();
                  final code = (p['product_code'] ?? '').toString().toLowerCase();
                  final sellerName = ((p['users'] ?? p['accounts'])?['name'] ?? '').toString().toLowerCase();
                  final location = (p['pickup_address'] ?? p['seller_location'] ?? '').toString().toLowerCase();
                  return title.contains(query) || code.contains(query) || sellerName.contains(query) || location.contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_outlined, size: 54, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'No product requests found',
                          style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'User uploaded products for review will appear here.',
                          style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: const Color(0xFF185B3A),
                  onRefresh: () => ref.refresh(adminProductSubmissionsFutureProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) => AdminProductRequestCard(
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

  void _showStatusSheet(BuildContext context, WidgetRef ref, String selectedTab) {
    final options = [
      {'key': 'all', 'label': 'All Submissions', 'icon': Icons.list_alt_rounded, 'color': const Color(0xFF64748B)},
      {'key': 'pending', 'label': 'Pending Requests', 'icon': Icons.pending_actions_rounded, 'color': const Color(0xFFD97706)},
      {'key': 'listed', 'label': 'Approved & Live', 'icon': Icons.check_circle_outline_rounded, 'color': const Color(0xFF16A34A)},
      {'key': 'rejected', 'label': 'Rejected', 'icon': Icons.cancel_outlined, 'color': const Color(0xFFE11D48)},
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (modalCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Filter by Status',
                style: GoogleFonts.quicksand(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              ...options.map((opt) {
                final key = opt['key'] as String;
                final label = opt['label'] as String;
                final icon = opt['icon'] as IconData;
                final color = opt['color'] as Color;
                final isSelected = selectedTab == key;

                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 19),
                  ),
                  title: Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? const Color(0xFF185B3A) : const Color(0xFF0F172A),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 20)
                      : null,
                  onTap: () {
                    ref.read(adminProductReviewTabProvider.notifier).state = key;
                    Navigator.pop(modalCtx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// Retain alias for backward compatibility
typedef AdminProductReviewPage = ProductReviewPage;
