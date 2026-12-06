import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/customer/submissions/providers/submissionProviders.dart';
import 'package:app/features/customer/submissions/providers/submissionRepository.dart';
import 'package:app/features/customer/submissions/screens/submitProductPage.dart';
import 'package:app/features/customer/submissions/widgets/submissionSummaryBar.dart';
import 'package:app/core/widgets/productQrSheet.dart';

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

    final success = await ref.read(submissionsNotifierProvider.notifier).toggleProductStock(product);
    if (!mounted) return;
    if (!success) {
      _showToast('Failed to update status', isError: true);
    } else {
      _showToast(nextActive ? 'Product is now active in store' : 'Product marked inactive');
    }
  }

  Future<void> _handleAdminApproval(Map<String, dynamic> product, String action) async {
    final authRepo = ref.read(authRepositoryProvider);
    final id = product['id']?.toString() ?? '';

    String? rejectionReason;
    String? pickupTime;

    if (action == 'reject') {
      final reasonController = TextEditingController();
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Reject Submission', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Specify the reason for rejection to notify the seller:', style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B))),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Incomplete packaging details or quality mismatch',
                  hintStyle: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF94A3B8)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B)))),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48), foregroundColor: Colors.white),
              child: Text('Reject', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      if (proceed != true) return;
      rejectionReason = reasonController.text.trim();
    } else if (action == 'schedule_pickup') {
      pickupTime = product['pickup_time'] ?? 'Tomorrow 10:00 AM';
    }

    final success = await _repo.processApprovalAction(
      authRepo.authHeaders,
      productId: id,
      action: action,
      pickupTime: pickupTime,
      rejectionReason: rejectionReason,
    );

    if (success) {
      _showToast(action == 'list_in_store' ? 'Product is now LIVE in store category!' : 'Status updated successfully');
      ref.read(submissionsNotifierProvider.notifier).loadData();
    } else {
      _showToast('Failed to update approval status', isError: true);
    }
  }

  Future<void> _deleteProduct(String id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Product?',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          'Are you sure you want to remove "$title"?',
          style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Delete', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ref.read(submissionsNotifierProvider.notifier).deleteProduct(id);
      if (success) {
        _showToast('Product deleted');
      } else {
        _showToast('Failed to delete product', isError: true);
      }
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
        backgroundColor: isError ? const Color(0xFFE11D48) : const Color(0xFF185B3A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _resolveStatusKey(Map<String, dynamic> p) {
    final stock = (p['stock_quantity'] as num?)?.toInt() ?? 1;
    final raw = (p['approval_status'] ?? (p['is_active'] == true ? 'approved' : 'pending'))
        .toString()
        .toLowerCase();
    if (raw == 'rejected' || raw == 'not_approved') return 'not_approved';
    if (raw == 'pending') return 'pending';
    if (stock <= 0 || raw == 'out_of_stock') return 'out_of_stock';
    return 'approved';
  }

  List<Map<String, dynamic>> _filterProducts(
    List<Map<String, dynamic>> products,
    String searchQuery,
    String selectedStatusTab,
  ) {
    return products.where((p) {
      final title = (p['title'] ?? '').toString().toLowerCase();
      final code = (p['product_code'] ?? '').toString().toLowerCase();
      final matchesSearch = searchQuery.isEmpty ||
          title.contains(searchQuery.toLowerCase()) ||
          code.contains(searchQuery.toLowerCase());

      if (!matchesSearch) return false;

      if (selectedStatusTab == 'All') return true;
      return _resolveStatusKey(p) == selectedStatusTab.toLowerCase();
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
    final approvedCount = products.where((p) => _resolveStatusKey(p) == 'approved').length;
    final pendingCount = products.where((p) => _resolveStatusKey(p) == 'pending').length;
    final notApprovedCount = products.where((p) => _resolveStatusKey(p) == 'not_approved').length;
    final outOfStockCount = products.where((p) => _resolveStatusKey(p) == 'out_of_stock').length;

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
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A), size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Products',
          style: GoogleFonts.outfit(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearchVisible ? Icons.close_rounded : Icons.search_rounded,
              color: const Color(0xFF0F172A),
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
        color: const Color(0xFF185B3A),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // ── 1. Minimal Stat Counters Bar ──
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Approved', '$approvedCount', const Color(0xFF15803D)),
                        Container(width: 1, height: 24, color: const Color(0xFFF1F5F9)),
                        _buildSummaryItem('Pending', '$pendingCount', const Color(0xFFB45309)),
                        Container(width: 1, height: 24, color: const Color(0xFFF1F5F9)),
                        _buildSummaryItem('Not Approved', '$notApprovedCount', const Color(0xFFB91C1C)),
                        Container(width: 1, height: 24, color: const Color(0xFFF1F5F9)),
                        _buildSummaryItem('Out of Stock', '$outOfStockCount', const Color(0xFF64748B)),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ],
              ),
            ),

            // ── 2. Search (toggleable) & Status Tabs ──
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
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 19),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                autofocus: true,
                                onChanged: (val) => ref.read(submissionSearchQueryProvider.notifier).state = val,
                                style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
                                decoration: InputDecoration(
                                  hintText: 'Search by item name or Product ID...',
                                  hintStyle: GoogleFonts.outfit(color: const Color(0xFF94A3B8), fontSize: 13),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                            if (searchQuery.isNotEmpty)
                              InkWell(
                                onTap: () => ref.read(submissionSearchQueryProvider.notifier).state = '',
                                child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF94A3B8)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  // Status Filter Tabs
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildStatusTab('All', 'All ($totalCount)', selectedStatusTab),
                        _buildStatusTab('approved', 'Approved ($approvedCount)', selectedStatusTab),
                        _buildStatusTab('not_approved', 'Not Approved ($notApprovedCount)', selectedStatusTab),
                        _buildStatusTab('pending', 'Pending ($pendingCount)', selectedStatusTab),
                        _buildStatusTab('out_of_stock', 'Out of Stock ($outOfStockCount)', selectedStatusTab),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ],
              ),
            ),

            // ── 3. Product Cards List ──
            if (submissionsState.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: Color(0xFF185B3A))),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F5EE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.qr_code_scanner_rounded, size: 40, color: Color(0xFF185B3A)),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No products found in this tab',
                        style: GoogleFonts.outfit(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Upload an item to generate a QR pass and schedule pickup',
                        style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final added = await Navigator.push(
                            context,
                            CupertinoPageRoute(builder: (_) => const SubmitProductPage()),
                          );
                          if (added == true) {
                            ref.read(submissionsNotifierProvider.notifier).loadData();
                          }
                        },
                        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        label: Text('Upload Product', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF185B3A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = filtered[index];
                      return _buildProductCard(product, isAdmin);
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const SubmitProductPage()),
          );
          if (added == true) {
            ref.read(submissionsNotifierProvider.notifier).loadData();
          }
        },
        backgroundColor: const Color(0xFF185B3A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Upload Item',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return SubmissionSummaryItem(label: label, value: value, color: color);
  }

  Widget _buildStatusTab(String statusKey, String label, String selectedStatusTab) {
    return SubmissionStatusTab(
      statusKey: statusKey,
      label: label,
      isSelected: selectedStatusTab.toLowerCase() == statusKey.toLowerCase(),
      onTap: () => ref.read(submissionStatusTabProvider.notifier).state = statusKey,
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, bool isAdmin) {
    final id = product['id']?.toString() ?? '';
    final title = product['title']?.toString() ?? 'Product';
    final unit = product['unit']?.toString() ?? '1 unit';
    final imageUrl = product['image_url']?.toString();
    final code = product['product_code']?.toString() ?? 'AERO-PRD-${id.substring(0, 6).toUpperCase()}';
    final status = _resolveStatusKey(product);
    final pickupAddress = product['pickup_address']?.toString() ?? 'Default Store';
    final isActive = product['is_active'] ?? (status == 'approved');

    final pricePaise = product['price_paise'] is int
        ? product['price_paise'] as int
        : int.tryParse(product['price_paise']?.toString() ?? '0') ?? 0;
    final priceRs = (pricePaise / 100).toStringAsFixed(pricePaise % 100 == 0 ? 0 : 2);

    Color statusColor;
    String statusBadgeText;

    switch (status) {
      case 'approved':
        statusColor = const Color(0xFF15803D);
        statusBadgeText = 'Approved';
        break;
      case 'not_approved':
        statusColor = const Color(0xFFB91C1C);
        statusBadgeText = 'Not Approved';
        break;
      case 'out_of_stock':
        statusColor = const Color(0xFF64748B);
        statusBadgeText = 'Out of Stock';
        break;
      case 'pending':
      default:
        statusColor = const Color(0xFFB45309);
        statusBadgeText = 'Pending';
        break;
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Info Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 64,
                      height: 64,
                      color: const Color(0xFFF8FAFC),
                      child: imageUrl != null && imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.shopping_basket_outlined,
                                size: 26,
                                color: Color(0xFF94A3B8),
                              ),
                            )
                          : const Icon(Icons.shopping_basket_outlined, size: 26, color: Color(0xFF94A3B8)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: GoogleFonts.outfit(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              statusBadgeText,
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Rs $priceRs • $unit',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF185B3A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$code • $pickupAddress',
                          style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFF94A3B8)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Minimal Action Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => ProductQrSheet.show(context, product),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        const Icon(Icons.qr_code_2_rounded, size: 15, color: Color(0xFF185B3A)),
                        const SizedBox(width: 4),
                        Text(
                          'QR Pass',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF185B3A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                  if (isAdmin) ...[
                    if (status == 'pending') ...[
                      InkWell(
                        onTap: () => _handleAdminApproval(product, 'schedule_pickup'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Schedule Pickup',
                            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF0369A1)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (status == 'scheduled_for_pickup') ...[
                      InkWell(
                        onTap: () => _handleAdminApproval(product, 'list_in_store'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Confirm & List Live',
                            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF15803D)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (status != 'rejected' && status != 'listed') ...[
                      InkWell(
                        onTap: () => _handleAdminApproval(product, 'reject'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Reject',
                            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFB91C1C)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],

                  if (status == 'listed')
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: isActive,
                        activeThumbColor: const Color(0xFF185B3A),
                        onChanged: (_) => _toggleProductStock(product),
                      ),
                    ),

                  // Edit
                  InkWell(
                    onTap: () async {
                      final updated = await Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => SubmitProductPage(initialProduct: product),
                        ),
                      );
                      if (updated == true) {
                        ref.read(submissionsNotifierProvider.notifier).loadData();
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.edit_outlined, size: 17, color: Color(0xFF475569)),
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Delete
                  InkWell(
                    onTap: () => _deleteProduct(id, title),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFE11D48)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
        ),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
      ],
    );
  }
}

// Retain alias for backward compatibility
typedef ProductManagementPage = SubmissionsPage;
