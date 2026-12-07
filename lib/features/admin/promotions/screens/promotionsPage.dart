import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_filter_button.dart';
import 'package:app/core/widgets/app_filter_sheet.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/promotions/providers/adminPromotionProviders.dart';
import 'package:app/features/admin/promotions/widgets/promotion_card.dart';
import 'package:app/features/admin/promotions/widgets/promotion_dialog.dart';

class PromotionsPage extends ConsumerStatefulWidget {
  const PromotionsPage({super.key});

  @override
  ConsumerState<PromotionsPage> createState() => _PromotionsPageState();
}

class _PromotionsPageState extends ConsumerState<PromotionsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'all';

  static const List<AppFilterOption> _typeOptions = [
    AppFilterOption(
      key: 'all',
      label: 'All Coupons',
      icon: Icons.confirmation_number_outlined,
      color: Color(0xFF64748B),
    ),
    AppFilterOption(
      key: 'percentage',
      label: 'Percentage (% OFF)',
      icon: Icons.percent_rounded,
      color: Color(0xFF16A34A),
    ),
    AppFilterOption(
      key: 'fixed',
      label: 'Flat Amount (₹ OFF)',
      icon: Icons.currency_rupee_rounded,
      color: Color(0xFFD97706),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchPromotions();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchPromotions() async {
    if (ref.read(adminPromotionsListProvider).isEmpty && mounted) {
      ref.read(adminPromotionsLoadingProvider.notifier).state = true;
    }
    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/promotions'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final list = (data is List) ? data : (data['promotions'] ?? []);
        if (list.isNotEmpty) {
          ref.read(adminPromotionsListProvider.notifier).state = list;
          ref.read(adminPromotionsLoadingProvider.notifier).state = false;
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching promotions: $e');
    }

    if (mounted) {
      if (ref.read(adminPromotionsListProvider).isEmpty) {
        ref.read(adminPromotionsListProvider.notifier).state =
            List<Map<String, dynamic>>.from(AdminMockData.promotions);
      }
      ref.read(adminPromotionsLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _deletePromotion(dynamic id) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete Promotion?',
      message: 'Are you sure you want to remove this coupon code?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/promotions?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      _fetchPromotions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promotion deleted successfully')),
        );
      }
    } catch (e) {
      debugPrint('Error deleting promo: $e');
    }
  }

  void _showTypeFilterSheet() {
    showAppFilterSheet(
      context,
      title: 'Filter by Discount Type',
      selectedKey: _selectedType,
      options: _typeOptions,
      onSelected: (key) => setState(() => _selectedType = key),
    );
  }

  void _openPromotionDialog({Map<String, dynamic>? promo}) {
    showAdminPromotionDialog(
      context,
      promo: promo,
      onSaved: _fetchPromotions,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminPromotionsLoadingProvider);
    final promotions = ref.watch(adminPromotionsListProvider);
    final q = _searchQuery.trim().toLowerCase();
    final filteredPromos = promotions.where((promo) {
      final type = (promo['discount_type'] ?? 'percentage').toString().toLowerCase();
      if (_selectedType == 'percentage' && type != 'percentage') return false;
      if (_selectedType == 'fixed' && type == 'percentage') return false;
      if (q.isEmpty) return true;
      final code = (promo['code'] ?? '').toString().toLowerCase();
      final title = (promo['title'] ?? '').toString().toLowerCase();
      final desc = (promo['description'] ?? '').toString().toLowerCase();
      return code.contains(q) || title.contains(q) || desc.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Manage Promotions',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF185B3A),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () => _openPromotionDialog(),
        child: const Icon(Icons.add_rounded, size: 28),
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
                    controller: _searchCtrl,
                    hintText: 'Search promo code or title...',
                    query: _searchQuery,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    onClear: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                ),
                const SizedBox(width: 10),
                AppFilterButton(
                  label: 'Type',
                  isActive: _selectedType != 'all',
                  onTap: _showTypeFilterSheet,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A)))
                : filteredPromos.isEmpty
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
                                  q.isNotEmpty || _selectedType != 'all'
                                      ? Icons.search_off_rounded
                                      : Icons.confirmation_number_outlined,
                                  size: 36,
                                  color: const Color(0xFF185B3A),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                q.isNotEmpty || _selectedType != 'all'
                                    ? 'No Matching Promo Codes'
                                    : 'No Promo Codes Yet',
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                q.isNotEmpty || _selectedType != 'all'
                                    ? 'Try clearing your search or filter.'
                                    : 'Tap + to create a new promo code.',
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
                        color: const Color(0xFF185B3A),
                        onRefresh: _fetchPromotions,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: filteredPromos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final promo = filteredPromos[index] as Map<String, dynamic>;
                            return AdminPromotionCard(
                              promo: promo,
                              onEdit: () => _openPromotionDialog(promo: promo),
                              onDelete: () => _deletePromotion(promo['id']),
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
