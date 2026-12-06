import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'dart:convert';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/services/cacheService.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/products/providers/adminProductProviders.dart';
import 'package:app/features/admin/products/widgets/productCategoryDialogs.dart';
import 'package:app/features/admin/products/widgets/productNormalizers.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  final bool autoOpenAddDialog;
  const CategoriesPage({super.key, this.autoOpenAddDialog = false});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  bool get _isLoading => ref.read(adminCategoriesLoadingProvider);
  List<dynamic> get _categories => ref.read(adminCategoriesListProvider);
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchCategories();
      if (widget.autoOpenAddDialog) {
        _showCategoryDialog();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    final cached = CacheService.get<List>('categories');
    if (cached != null && cached.isNotEmpty && _categories.isEmpty && mounted) {
      ref.read(adminCategoriesListProvider.notifier).state = cached;
      ref.read(adminCategoriesLoadingProvider.notifier).state = false;
    } else if (_categories.isEmpty && mounted) {
      ref.read(adminCategoriesLoadingProvider.notifier).state = true;
    }

    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/categories'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final list = decoded is List ? decoded : (decoded['data'] is List ? decoded['data'] : []);
        if (list.isNotEmpty) {
          if (mounted) {
            ref.read(adminCategoriesListProvider.notifier).state = list;
            ref.read(adminCategoriesLoadingProvider.notifier).state = false;
          }
          CacheService.set('categories', list);
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }

    if (mounted) {
      if (ref.read(adminCategoriesListProvider).isEmpty) {
        ref.read(adminCategoriesListProvider.notifier).state =
            List<Map<String, dynamic>>.from(AdminMockData.categories);
      }
      ref.read(adminCategoriesLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _deleteCategory(dynamic id) async {
    try {
      final res = await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/categories?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (res.statusCode == 200 || res.statusCode == 204) {
        if (mounted) AppToast.success(context, 'Category deleted successfully');
        _fetchCategories();
      } else {
        if (mounted) AppToast.error(context, 'Failed to delete category');
      }
    } catch (e) {
      debugPrint('Error deleting category: $e');
      if (mounted) AppToast.error(context, 'Error deleting category: $e');
    }
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.tryParse(hex, radix: 16) ?? 0xFFFFFFFF);
  }

  void _showCategoryDialog({Map<String, dynamic>? category}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => AddCategoryDialog(
        categories: _categories,
        initialCategory: category,
        onCategoryCreated: () {
          _fetchCategories();
        },
      ),
    );
  }

  void _confirmDeleteCategory(dynamic cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Category?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "${cat['label'] ?? cat['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteCategory(cat['id']);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminCategoriesLoadingProvider);
    final allCategories = ref.watch(adminCategoriesListProvider);
    final products = ref.watch(adminProductsListProvider);
    final productSource = products.isNotEmpty ? products : AdminMockData.products;
    final q = _searchQuery.trim().toLowerCase();
    final filteredCategories = q.isEmpty
        ? allCategories
        : allCategories.where((cat) {
            final name = (cat['label'] ?? cat['name'] ?? '').toString().toLowerCase();
            return name.contains(q);
          }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Manage Categories',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(),
        backgroundColor: const Color(0xFF185B3A),
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 19, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF0F172A)),
                      decoration: InputDecoration(
                        hintText: 'Search categories...',
                        hintStyle: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF94A3B8)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                      child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF185B3A)),
                  )
                : filteredCategories.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  q.isNotEmpty ? Icons.search_off_rounded : Icons.category_outlined,
                                  size: 36,
                                  color: const Color(0xFF185B3A),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                q.isNotEmpty ? 'No Matching Categories' : 'No Categories Yet',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                q.isNotEmpty
                                    ? 'Try a different search keyword.'
                                    : 'Tap + to add a new category.',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchCategories,
                        color: const Color(0xFF185B3A),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: filteredCategories.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final cat = filteredCategories[index];
                            final name = (cat['label'] ?? cat['name'] ?? '').toString();
                            final imageUrl = (cat['image'] ?? cat['image_url'] ?? '').toString();
                            final colorHex = (cat['color'] ?? cat['color_hex'] ?? '#185B3A').toString();
                            final color = _parseColor(colorHex);
                            final productCount = productSource
                                .where((p) => p is Map<String, dynamic> && productBelongsToCategory(p, cat))
                                .length;

                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () => _showCategoryDialog(category: cat),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: color.withValues(alpha: 0.3)),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: imageUrl.isNotEmpty
                                            ? Image.network(
                                                imageUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Icon(Icons.category_rounded, color: color, size: 22),
                                              )
                                            : Icon(Icons.category_rounded, color: color, size: 22),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.outfit(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14.5,
                                                color: const Color(0xFF0F172A),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: color.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 6,
                                                    height: 6,
                                                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    '$productCount ${productCount == 1 ? 'Product' : 'Products'}',
                                                    style: GoogleFonts.outfit(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: color,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        padding: EdgeInsets.zero,
                                        position: PopupMenuPosition.under,
                                        offset: const Offset(0, 6),
                                        constraints: const BoxConstraints(minWidth: 132),
                                        icon: const Icon(
                                          Icons.more_vert_rounded,
                                          color: Color(0xFF64748B),
                                          size: 20,
                                        ),
                                        color: Colors.white,
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                                        ),
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _showCategoryDialog(category: cat);
                                          } else if (value == 'delete') {
                                            _confirmDeleteCategory(cat);
                                          }
                                        },
                                        itemBuilder: (_) => [
                                          PopupMenuItem(
                                            height: 38,
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                const Icon(Icons.edit_outlined, size: 17, color: Color(0xFF185B3A)),
                                                const SizedBox(width: 10),
                                                Text(
                                                  'Edit',
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(0xFF0F172A),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            height: 38,
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                                                const SizedBox(width: 10),
                                                Text(
                                                  'Delete',
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(0xFFEF4444),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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

// Retain alias for backward compatibility
typedef ManageCategoriesPage = CategoriesPage;

