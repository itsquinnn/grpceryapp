import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_filter_button.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/products/providers/adminProductProviders.dart';
import 'package:app/features/admin/products/screens/productReviewPage.dart';
import 'package:app/features/admin/products/widgets/adminProductItemCard.dart';
import 'package:app/features/admin/products/widgets/productAddEditDialog.dart';
import 'package:app/features/admin/products/widgets/productCategoryDialogs.dart';
import 'package:app/features/admin/products/widgets/productNormalizers.dart';
import 'package:app/features/admin/products/widgets/product_category_picker_sheet.dart';
import 'package:app/features/admin/products/widgets/product_filter_sheet.dart';

class ProductsPage extends ConsumerStatefulWidget {
  final bool autoOpenAddDialog;
  const ProductsPage({super.key, this.autoOpenAddDialog = false});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  bool get _isLoading => ref.read(adminProductsLoadingProvider);
  List<Map<String, dynamic>> get _products => ref.read(adminProductsListProvider);
  List<dynamic> get _categories => ref.read(adminProductCategoriesProvider);
  String get _searchQuery => ref.read(adminProductsSearchQueryProvider);
  String get _selectedCategory => ref.read(adminProductsSelectedCategoryProvider);
  String get _selectedStockStatus => ref.read(adminProductsSelectedStockStatusProvider);
  String get _selectedStatus => ref.read(adminProductsSelectedStatusProvider);
  int get _pendingReviewCount => ref.read(adminProductsPendingReviewCountProvider);

  int get _activeFilterCount {
    int count = 0;
    if (_selectedCategory != 'All') count++;
    if (_selectedStockStatus != 'All') count++;
    if (_selectedStatus != 'All') count++;
    return count;
  }

  bool get _hasActiveFilters => _activeFilterCount > 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchData();
      if (widget.autoOpenAddDialog) {
        _showAddOptionsSheet();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    ref.read(adminProductsLoadingProvider.notifier).state = true;
    await Future.wait([
      _fetchCategories(),
      _fetchProducts(),
    ]);
    if (mounted) ref.read(adminProductsLoadingProvider.notifier).state = false;
  }

  Future<void> _fetchProducts() async {
    if (!mounted) return;
    final cats = _categories;
    ref.read(adminProductsListProvider.notifier).state =
        AdminMockData.products.map((item) => normalizeProduct(item, cats)).toList();
    ref.read(adminProductsPendingReviewCountProvider.notifier).state =
        AdminMockData.approvals.length;
  }

  Future<void> _fetchCategories() async {
    if (!mounted) return;
    ref.read(adminProductCategoriesProvider.notifier).state =
        List<Map<String, dynamic>>.from(AdminMockData.categories);
  }

  void _clearSearch() {
    _searchCtrl.clear();
    ref.read(adminProductsSearchQueryProvider.notifier).state = '';
  }

  Future<void> _deleteProduct(dynamic id, String title) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete Product?',
      message: 'Are you sure you want to permanently remove "$title" from the store catalog?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final previousList = List<Map<String, dynamic>>.from(_products);
    ref.read(adminProductsListProvider.notifier).state =
        _products.where((p) => p['id'] != id).toList();

    try {
      final res = await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/products?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );

      if (res.statusCode == 200 || res.statusCode == 204) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Product "$title" deleted successfully'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        if (mounted) ref.read(adminProductsListProvider.notifier).state = previousList;
        messenger.showSnackBar(const SnackBar(content: Text('Failed to delete product on server')));
      }
    } catch (e) {
      if (mounted) ref.read(adminProductsListProvider.notifier).state = previousList;
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _quickToggleActive(Map<String, dynamic> product) async {
    final id = product['id'];
    if (id == null) return;
    final newStatus = !(product['is_active'] == true);
    final messenger = ScaffoldMessenger.of(context);

    final updated = List<Map<String, dynamic>>.from(_products);
    final idx = updated.indexWhere((p) => p['id'] == id);
    if (idx != -1) {
      updated[idx] = {...updated[idx], 'is_active': newStatus};
      ref.read(adminProductsListProvider.notifier).state = updated;
    }

    try {
      await http.patch(
        Uri.parse('${AppConfig.apiUrl}/admin/products'),
        headers: {
          ...ref.read(authRepositoryProvider).authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': id, 'is_active': newStatus}),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(newStatus ? 'Product marked Active' : 'Product hidden from catalog'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      debugPrint('[ProductsPage] quick active toggle error: $e');
    }
  }

  List<Map<String, dynamic>> get _filteredProducts {
    var list = List<Map<String, dynamic>>.from(_products);

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((p) {
        final title = (p['title'] ?? '').toString().toLowerCase();
        final code = (p['product_code'] ?? '').toString().toLowerCase();
        final desc = (p['description'] ?? '').toString().toLowerCase();
        return title.contains(q) || code.contains(q) || desc.contains(q);
      }).toList();
    }

    if (_selectedCategory != 'All') {
      list = list.where((p) {
        final catId = p['category_id']?.toString() ?? '';
        final catName = p['category_name']?.toString() ?? '';
        return catId == _selectedCategory ||
            catName.toLowerCase() == _selectedCategory.toLowerCase();
      }).toList();
    }

    if (_selectedStockStatus == 'In Stock') {
      list = list.where((p) => (p['stock_quantity'] as int? ?? 0) > 0).toList();
    } else if (_selectedStockStatus == 'Out of Stock') {
      list = list.where((p) => (p['stock_quantity'] as int? ?? 0) <= 0).toList();
    }

    if (_selectedStatus == 'Active') {
      list = list.where((p) => p['is_active'] == true).toList();
    } else if (_selectedStatus == 'Hidden') {
      list = list.where((p) => p['is_active'] == false).toList();
    }

    return list;
  }

  void _showProductDialog({
    Map<String, dynamic>? product,
    String? initialCategoryId,
  }) {
    final isEdit = product != null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductAddEditDialog(
        product: product,
        initialCategoryId: initialCategoryId,
        categories: _categories,
        onSave: _fetchProducts,
        onDelete: () {
          if (isEdit) {
            _deleteProduct(product['id'], product['title'].toString());
          }
        },
        isEdit: isEdit,
      ),
    );
  }

  void _showAddCategoryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddCategoryDialog(
        categories: _categories,
        onCategoryCreated: _fetchCategories,
      ),
    );
  }

  void _showAddOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBottomSheetHandle(margin: EdgeInsets.only(bottom: 18)),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create New',
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Text(
                      'Select what you want to add to the catalog',
                      style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            buildActionOptionTile(
              title: 'Product',
              subtitle: 'Add grocery item with price, image and stock',
              icon: Icons.inventory_2_rounded,
              iconColor: AppColors.primary,
              bgColor: AppColors.primaryMint,
              onTap: () {
                Navigator.pop(ctx);
                _showProductDialog();
              },
            ),
            const SizedBox(height: 10),
            buildActionOptionTile(
              title: 'Category',
              subtitle: 'Create a main department (e.g. Fruits, Dairy)',
              icon: Icons.category_rounded,
              iconColor: AppColors.info,
              bgColor: const Color(0xFFDBEAFE),
              onTap: () {
                Navigator.pop(ctx);
                _showAddCategoryDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openCategoryPicker() {
    showProductCategoryPickerSheet(
      context,
      categories: _categories,
      selectedCategory: _selectedCategory,
      onSelected: (catName) {
        ref.read(adminProductsSelectedCategoryProvider.notifier).state = catName;
      },
    );
  }

  void _openFilterSheet() {
    showProductFilterSheet(
      context,
      categories: _categories,
      selectedCategory: _selectedCategory,
      selectedStockStatus: _selectedStockStatus,
      selectedStatus: _selectedStatus,
      onApply: (cat, stock, status) {
        ref.read(adminProductsSelectedCategoryProvider.notifier).state = cat;
        ref.read(adminProductsSelectedStockStatusProvider.notifier).state = stock;
        ref.read(adminProductsSelectedStatusProvider.notifier).state = status;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adminProductsLoadingProvider);
    ref.watch(adminProductsListProvider);
    ref.watch(adminProductCategoriesProvider);
    ref.watch(adminProductsSearchQueryProvider);
    ref.watch(adminProductsSelectedCategoryProvider);
    ref.watch(adminProductsSelectedStockStatusProvider);
    ref.watch(adminProductsSelectedStatusProvider);
    ref.watch(adminProductsPendingReviewCountProvider);

    final totalCount = _products.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Text(
              'Manage Products',
              style: GoogleFonts.outfit(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: AppColors.primaryMint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$totalCount',
                style: GoogleFonts.outfit(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF15803D),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: InkWell(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProductReviewPage()),
                  );
                  _fetchProducts();
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _pendingReviewCount > 0 ? AppColors.warningSoft : AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _pendingReviewCount > 0 ? const Color(0xFFFDE68A) : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        size: 15,
                        color: _pendingReviewCount > 0 ? AppColors.warning : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Review',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _pendingReviewCount > 0 ? const Color(0xFF92400E) : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        elevation: 3,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Add',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: _showAddOptionsSheet,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppSearchBar(
                        controller: _searchCtrl,
                        hintText: 'Search by title or code...',
                        query: _searchQuery,
                        onChanged: (val) => ref.read(adminProductsSearchQueryProvider.notifier).state = val,
                        onClear: _clearSearch,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppFilterButton(
                      label: _hasActiveFilters ? 'Status ($_activeFilterCount)' : 'Status',
                      isActive: _hasActiveFilters,
                      onTap: _openFilterSheet,
                    ),
                  ],
                ),
                if (_categories.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _buildCategoryDropdownTrigger(),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _searchQuery.trim().isNotEmpty
                    ? _buildSearchResultsView()
                    : _buildAllProductsCatalogView(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdownTrigger() {
    dynamic matchedCat;
    if (_selectedCategory != 'All') {
      for (final c in _categories) {
        if ((c['name'] ?? c['label'] ?? '').toString() == _selectedCategory) {
          matchedCat = c;
          break;
        }
      }
    }

    return InkWell(
      onTap: _openCategoryPicker,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_selectedCategory == 'All') ...[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.grid_view_rounded, size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
            ] else if (matchedCat != null) ...[
              ProductCategoryThumb(category: matchedCat, size: 24),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                _selectedCategory == 'All' ? 'All Categories' : _selectedCategory,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }

  Widget _buildAllProductsCatalogView() {
    final products = _filteredProducts;
    if (products.isEmpty) {
      return AppEmptyState(
        icon: Icons.inventory_2_rounded,
        title: 'No Products Found',
        subtitle: 'Try resetting your search or filters.',
        actionLabel: 'Show All Products',
        onAction: () {
          ref.read(adminProductsSelectedCategoryProvider.notifier).state = 'All';
          ref.read(adminProductsSelectedStockStatusProvider.notifier).state = 'All';
          ref.read(adminProductsSelectedStatusProvider.notifier).state = 'All';
          _clearSearch();
        },
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchData,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => _buildProductCard(products[index]),
      ),
    );
  }

  Widget _buildSearchResultsView() {
    final filtered = _filteredProducts;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppColors.background,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filtered.length} products found for "$_searchQuery"',
                style: GoogleFonts.outfit(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              InkWell(
                onTap: _clearSearch,
                child: Text(
                  'Clear',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: filtered.isEmpty
              ? AppEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No Matching Products',
                  subtitle: 'Try checking for typos or clear your search query.',
                  actionLabel: 'Clear Search',
                  onAction: _clearSearch,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => _buildProductCard(filtered[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Map<String, dynamic> p) {
    return AdminProductItemCard(
      product: p,
      onTap: () => _showProductDialog(product: p),
      onQuickToggleActive: () => _quickToggleActive(p),
    );
  }
}
