import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/promotions/providers/adminPromotionProviders.dart';
import 'package:app/features/admin/promotions/widgets/dealFilterChip.dart';
import 'package:app/features/admin/promotions/widgets/home_deal_card.dart';
import 'package:app/features/admin/promotions/widgets/home_deal_dialog.dart';

class HomeDealsPage extends ConsumerStatefulWidget {
  const HomeDealsPage({super.key});

  @override
  ConsumerState<HomeDealsPage> createState() => _HomeDealsPageState();
}

class _HomeDealsPageState extends ConsumerState<HomeDealsPage> {
  List<dynamic> _deals = [];
  List<dynamic> _allProducts = [];
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetchData);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    ref.read(adminHomeDealsLoadingProvider.notifier).state = true;
    await Future.wait([
      _fetchDeals(),
      _fetchAllProducts(),
    ]);
    if (mounted) {
      ref.read(adminHomeDealsLoadingProvider.notifier).state = false;
      setState(() {});
    }
  }

  Future<void> _fetchDeals() async {
    _deals = List<Map<String, dynamic>>.from(AdminMockData.homeDeals);
  }

  Future<void> _fetchAllProducts() async {
    _allProducts = List<Map<String, dynamic>>.from(AdminMockData.products);
  }

  Future<void> _deleteDeal(dynamic id) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete Deal Banner?',
      message: 'Are you sure you want to delete this campaign banner?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/home-deals?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      await _fetchDeals();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Deal banner deleted successfully')),
        );
      }
    } catch (e) {
      debugPrint('Error deleting deal: $e');
    }
  }

  List<dynamic> _filterDeals(String searchQuery, String selectedFilter) {
    var list = List<dynamic>.from(_deals);
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((d) {
        final title = (d['title'] ?? '').toString().toLowerCase();
        final subtitle = (d['subtitle'] ?? '').toString().toLowerCase();
        final badge = (d['badge_text'] ?? '').toString().toLowerCase();
        return title.contains(q) || subtitle.contains(q) || badge.contains(q);
      }).toList();
    }
    if (selectedFilter == 'With Products') {
      list = list.where((d) {
        final ids = d['product_ids'];
        return ids is List && ids.isNotEmpty;
      }).toList();
    } else if (selectedFilter == 'No Products') {
      list = list.where((d) {
        final ids = d['product_ids'];
        return ids is! List || ids.isEmpty;
      }).toList();
    }
    return list;
  }

  void _openDealDialog({Map<String, dynamic>? deal}) {
    showAdminHomeDealDialog(
      context,
      deal: deal,
      allProducts: _allProducts,
      onSaved: () async {
        await _fetchDeals();
        if (mounted) setState(() {});
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(adminDealSearchQueryProvider);
    final selectedFilter = ref.watch(adminDealFilterProvider);
    final isLoading = ref.watch(adminHomeDealsLoadingProvider);
    final filtered = _filterDeals(searchQuery, selectedFilter);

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
              'Campaign Banners',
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
                '${_deals.length}',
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
      floatingActionButton: (_deals.isEmpty && searchQuery.isEmpty && selectedFilter == 'All')
          ? null
          : FloatingActionButton.extended(
              backgroundColor: const Color(0xFF185B3A),
              elevation: 3,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'New Banner',
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              onPressed: () => _openDealDialog(),
            ),
      body: Column(
        children: [
          // Always-visible Search & Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                AppSearchBar(
                  controller: _searchCtrl,
                  hintText: 'Search banners by title, subtitle, badge...',
                  query: searchQuery,
                  onChanged: (val) =>
                      ref.read(adminDealSearchQueryProvider.notifier).state = val,
                  onClear: () {
                    _searchCtrl.clear();
                    ref.read(adminDealSearchQueryProvider.notifier).state = '';
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'With Products', 'No Products']
                        .map(
                          (label) => DealFilterChip(
                            label: label,
                            isSelected: selectedFilter == label,
                            onTap: () => ref.read(adminDealFilterProvider.notifier).state = label,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF185B3A)))
                : filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: (searchQuery.isNotEmpty || selectedFilter != 'All')
                                      ? const Color(0xFFF8FAFC)
                                      : const Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  (searchQuery.isNotEmpty || selectedFilter != 'All')
                                      ? Icons.search_off_rounded
                                      : Icons.campaign_rounded,
                                  size: 42,
                                  color: (searchQuery.isNotEmpty || selectedFilter != 'All')
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF15803D),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                (searchQuery.isNotEmpty || selectedFilter != 'All')
                                    ? 'No Matching Banners'
                                    : 'No Campaign Banners',
                                style: GoogleFonts.outfit(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                (searchQuery.isNotEmpty || selectedFilter != 'All')
                                    ? 'Try checking for typos or reset your search and filter criteria.'
                                    : 'Create promotional banners with custom colors and discounts to feature on the customer home screen.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (searchQuery.isNotEmpty || selectedFilter != 'All')
                                TextButton.icon(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    ref.read(adminDealSearchQueryProvider.notifier).state = '';
                                    ref.read(adminDealFilterProvider.notifier).state = 'All';
                                  },
                                  icon: const Icon(Icons.restart_alt_rounded, size: 17, color: Color(0xFF185B3A)),
                                  label: Text(
                                    'Reset Filters',
                                    style: GoogleFonts.outfit(
                                      color: const Color(0xFF185B3A),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                )
                              else
                                ElevatedButton.icon(
                                  onPressed: () => _openDealDialog(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF185B3A),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(
                                    'Create First Banner',
                                    style: GoogleFonts.outfit(fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF185B3A),
                        onRefresh: _fetchData,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final deal = filtered[index] as Map<String, dynamic>;
                            return AdminHomeDealCard(
                              deal: deal,
                              onEdit: () => _openDealDialog(deal: deal),
                              onDelete: () => _deleteDeal(deal['id']),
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
