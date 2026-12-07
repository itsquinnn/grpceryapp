import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/features/customer/submissions/providers/submissionProviders.dart';
import 'package:app/features/customer/submissions/providers/submissionRepository.dart';
import 'package:app/features/customer/submissions/screens/submitProductPage.dart';
import 'package:app/features/customer/submissions/widgets/submissionProductCard.dart';
import 'package:app/features/customer/submissions/widgets/submissionRejectDialog.dart';
import 'package:app/features/customer/submissions/widgets/submissionSummaryBar.dart';

class SubmissionsPage extends ConsumerStatefulWidget {
  const SubmissionsPage({super.key});

  @override
  ConsumerState<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends ConsumerState<SubmissionsPage> {
  bool _isSearchVisible = false;
  SubmissionRepository get _repo => ref.read(submissionRepositoryProvider);

  Future<void> _toggleProductStock(Map<String, dynamic> product) async {
    final currentActive = product['is_active'] ?? true;
    final nextActive = !currentActive;

    final success = await ref
        .read(submissionsNotifierProvider.notifier)
        .toggleProductStock(product);
    if (!mounted) return;
    if (!success) {
      _showToast('Failed to update status', isError: true);
    } else {
      _showToast(
        nextActive ? 'Product is now active in store' : 'Product marked inactive',
      );
    }
  }

  Future<void> _handleAdminApproval(
    Map<String, dynamic> product,
    String action,
  ) async {
    final authRepo = ref.read(authRepositoryProvider);
    final id = product['id']?.toString() ?? '';

    String? rejectionReason;
    String? pickupTime;

    if (action == 'reject') {
      final reason = await showSubmissionRejectDialog(context);
      if (reason == null) return;
      rejectionReason = reason;
    } else if (action == 'schedule_pickup') {
      pickupTime = product['pickup_time']?.toString() ?? 'Tomorrow 10:00 AM';
    }

    final success = await _repo.processApprovalAction(
      authRepo.authHeaders,
      productId: id,
      action: action,
      pickupTime: pickupTime,
      rejectionReason: rejectionReason,
    );

    if (!mounted) return;
    if (success) {
      _showToast(
        action == 'list_in_store'
            ? 'Product is now LIVE in store category!'
            : 'Status updated successfully',
      );
      ref.read(submissionsNotifierProvider.notifier).loadData();
    } else {
      _showToast('Failed to update approval status', isError: true);
    }
  }

  Future<void> _deleteProduct(String id, String title) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete Product?',
      message: 'Are you sure you want to remove "$title"?',
      confirmLabel: 'Delete',
    );

    if (confirm) {
      final success =
          await ref.read(submissionsNotifierProvider.notifier).deleteProduct(id);
      if (!mounted) return;
      if (success) {
        _showToast('Product deleted');
      } else {
        _showToast('Failed to delete product', isError: true);
      }
    }
  }

  Future<void> _openSubmitPage({Map<String, dynamic>? initialProduct}) async {
    final changed = await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => SubmitProductPage(initialProduct: initialProduct),
      ),
    );
    if (changed == true && mounted) {
      ref.read(submissionsNotifierProvider.notifier).loadData();
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
        backgroundColor: isError ? const Color(0xFFE11D48) : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Map<String, dynamic>> _filterProducts(
    List<Map<String, dynamic>> products,
    String searchQuery,
    String selectedStatusTab,
  ) {
    final query = searchQuery.toLowerCase();
    return products.where((p) {
      final title = (p['title'] ?? '').toString().toLowerCase();
      final code = (p['product_code'] ?? '').toString().toLowerCase();
      final matchesSearch =
          query.isEmpty || title.contains(query) || code.contains(query);
      if (!matchesSearch) return false;
      if (selectedStatusTab == 'All') return true;
      return resolveSubmissionStatusKey(p) == selectedStatusTab.toLowerCase();
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final submissionsState = ref.watch(submissionsNotifierProvider);
    final searchQuery = ref.watch(submissionSearchQueryProvider);
    final selectedStatusTab = ref.watch(submissionStatusTabProvider);
    final products = submissionsState.products;
    final filtered = _filterProducts(products, searchQuery, selectedStatusTab);

    final totalCount = products.length;
    final approvedCount =
        products.where((p) => resolveSubmissionStatusKey(p) == 'approved').length;
    final pendingCount =
        products.where((p) => resolveSubmissionStatusKey(p) == 'pending').length;
    final notApprovedCount = products
        .where((p) => resolveSubmissionStatusKey(p) == 'not_approved')
        .length;
    final outOfStockCount = products
        .where((p) => resolveSubmissionStatusKey(p) == 'out_of_stock')
        .length;

    final user = ref.read(authRepositoryProvider).currentUser;
    final isAdmin = user?['role'] == 'admin';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Products',
          style: GoogleFonts.outfit(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearchVisible ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.textPrimary,
              size: 21,
            ),
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  ref.read(submissionSearchQueryProvider.notifier).state = '';
                }
              });
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(submissionsNotifierProvider.notifier).loadData(),
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: SubmissionSummaryBar(
                approvedCount: approvedCount,
                pendingCount: pendingCount,
                notApprovedCount: notApprovedCount,
                outOfStockCount: outOfStockCount,
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isSearchVisible) ...[
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.textMuted,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                autofocus: true,
                                onChanged: (val) => ref
                                    .read(submissionSearchQueryProvider.notifier)
                                    .state = val,
                                style: GoogleFonts.outfit(
                                  fontSize: 13.5,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search by item name or Product ID...',
                                  hintStyle: GoogleFonts.outfit(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                            if (searchQuery.isNotEmpty)
                              InkWell(
                                onTap: () => ref
                                    .read(submissionSearchQueryProvider.notifier)
                                    .state = '',
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildStatusTab('All', 'All ($totalCount)', selectedStatusTab),
                        _buildStatusTab(
                          'approved',
                          'Approved ($approvedCount)',
                          selectedStatusTab,
                        ),
                        _buildStatusTab(
                          'not_approved',
                          'Not Approved ($notApprovedCount)',
                          selectedStatusTab,
                        ),
                        _buildStatusTab(
                          'pending',
                          'Pending ($pendingCount)',
                          selectedStatusTab,
                        ),
                        _buildStatusTab(
                          'out_of_stock',
                          'Out of Stock ($outOfStockCount)',
                          selectedStatusTab,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: AppColors.divider),
                ],
              ),
            ),
            if (submissionsState.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: AppEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No products here yet',
                  subtitle: 'Upload a product to manage and list it in the store.',
                  actionLabel: 'Upload Product',
                  onAction: () => _openSubmitPage(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = filtered[index];
                      final id = product['id']?.toString() ?? '';
                      final title = product['title']?.toString() ?? 'Product';
                      return SubmissionProductCard(
                        product: product,
                        isAdmin: isAdmin,
                        onAdminAction: (action) =>
                            _handleAdminApproval(product, action),
                        onToggleStock: () => _toggleProductStock(product),
                        onEdit: () => _openSubmitPage(initialProduct: product),
                        onDelete: () => _deleteProduct(id, title),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSubmitPage(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Upload Item',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildStatusTab(
    String statusKey,
    String label,
    String selectedStatusTab,
  ) {
    return SubmissionStatusTab(
      statusKey: statusKey,
      label: label,
      isSelected: selectedStatusTab.toLowerCase() == statusKey.toLowerCase(),
      onTap: () => ref.read(submissionStatusTabProvider.notifier).state = statusKey,
    );
  }
}
