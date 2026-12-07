import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/utils/app_color_utils.dart';
import 'package:app/features/customer/home/providers/homeProviders.dart';
import 'package:app/features/customer/home/widgets/campaignHeroBanner.dart';
import 'package:app/features/customer/home/widgets/campaignProductCard.dart';

class CampaignDealsPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> campaign;

  const CampaignDealsPage({
    super.key,
    required this.campaign,
  });

  @override
  ConsumerState<CampaignDealsPage> createState() => _CampaignDealsPageState();
}

class _CampaignDealsPageState extends ConsumerState<CampaignDealsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_fetchCampaignProducts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCampaignProducts() async {
    final currentState = ref.read(campaignDealsProvider);
    if (currentState.products.isEmpty) {
      ref.read(campaignDealsProvider.notifier).setLoading(true);
    }
    try {
      final productRepo = ref.read(productRepositoryProvider);
      final targetType = widget.campaign['target_type']?.toString().toLowerCase();
      final targetId = widget.campaign['target_id']?.toString() ??
          widget.campaign['target_category_id']?.toString();

      List<String>? specificProductIds;
      if (widget.campaign['product_ids'] is List) {
        specificProductIds = (widget.campaign['product_ids'] as List).map((e) => e.toString()).toList();
      }

      final isRandom = targetType == 'random' || widget.campaign['is_random'] == true;

      final products = await productRepo.fetchCampaignProducts(
        categoryId: targetType == 'category' ? targetId : null,
        productIds: specificProductIds,
        isRandom: isRandom,
      );

      if (mounted) {
        ref.read(campaignDealsProvider.notifier).setProductsAndLoading(products, false);
      }
    } catch (e) {
      debugPrint('[CampaignDealsPage] Error loading products: $e');
      if (mounted) {
        ref.read(campaignDealsProvider.notifier).setLoading(false);
      }
    }
  }

  List<dynamic> _getFilteredProducts(CampaignDealsState dealsState) {
    var list = List<dynamic>.from(dealsState.products);

    if (dealsState.searchQuery.trim().isNotEmpty) {
      final q = dealsState.searchQuery.toLowerCase();
      list = list.where((p) {
        final title = (p['title'] ?? p['name'] ?? '').toString().toLowerCase();
        return title.contains(q);
      }).toList();
    }

    if (dealsState.selectedFilter == 'Under ₹100') {
      list = list.where((p) {
        final price = parseCampaignPriceVal(p['price'] ?? p['price_paise']);
        return price > 0 && price <= 100;
      }).toList();
    } else if (dealsState.selectedFilter == 'Rating 4.5+') {
      list = list.where((p) {
        final rating = double.tryParse((p['avg_rating'] ?? p['rating'] ?? 0).toString()) ?? 0.0;
        return rating >= 4.5;
      }).toList();
    } else if (dealsState.selectedFilter == 'Special Deals') {
      list = list
          .where(
            (p) =>
                p['is_special_deal'] == true ||
                p['original_price'] != null ||
                p['original_price_paise'] != null,
          )
          .toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final dealsState = ref.watch(campaignDealsProvider);
    final title = widget.campaign['title']?.toString() ?? 'Exclusive Deals';
    final subtitle = widget.campaign['subtitle']?.toString() ??
        widget.campaign['description']?.toString() ??
        'Grab the best deals today!';
    final badge = widget.campaign['badge_text']?.toString() ??
        widget.campaign['discount_badge']?.toString() ??
        'FLASH SALE';
    final imageUrl = widget.campaign['image_url']?.toString() ?? '';
    final discount = widget.campaign['discount_percent']?.toString() ?? '25';
    final bgColor = parseHexColor(
      widget.campaign['bg_color']?.toString() ?? widget.campaign['theme_color']?.toString(),
      fallback: const Color(0xFFFDF2F4),
    );
    final btnColor = parseHexColor(
      widget.campaign['button_color']?.toString(),
      fallback: AppColors.primary,
    );

    final filteredList = _getFilteredProducts(dealsState);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 19),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _fetchCampaignProducts,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      CampaignSearchBar(
                        controller: _searchController,
                        searchQuery: dealsState.searchQuery,
                        onChanged: (val) => ref.read(campaignDealsProvider.notifier).setSearchQuery(val),
                        onClear: () {
                          _searchController.clear();
                          ref.read(campaignDealsProvider.notifier).setSearchQuery('');
                        },
                      ),
                      CampaignHeroBanner(
                        title: title,
                        subtitle: subtitle,
                        badge: badge,
                        imageUrl: imageUrl,
                        bgColor: bgColor,
                        btnColor: btnColor,
                      ),
                      CampaignFilterChipStrip(
                        selectedFilter: dealsState.selectedFilter,
                        onSelected: (label) {
                          ref.read(campaignDealsProvider.notifier).setSelectedFilter(label);
                        },
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Exclusive Deal Items',
                              style: GoogleFonts.outfit(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: AppColors.border,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${filteredList.length} items',
                                style: GoogleFonts.outfit(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: (dealsState.isLoading && dealsState.products.isEmpty)
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: CircularProgressIndicator(color: AppColors.primary),
                                ),
                              )
                            : filteredList.isEmpty
                                ? Container(
                                    padding: const EdgeInsets.symmetric(vertical: 40),
                                    alignment: Alignment.center,
                                    child: Column(
                                      children: [
                                        const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                                        const SizedBox(height: 10),
                                        Text(
                                          'No items found matching criteria',
                                          style: GoogleFonts.outfit(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 14,
                                      crossAxisSpacing: 14,
                                      childAspectRatio: 0.61,
                                    ),
                                    itemCount: filteredList.length,
                                    itemBuilder: (context, index) => CampaignProductCard(
                                      product: filteredList[index],
                                      defaultDiscount: discount,
                                    ),
                                  ),
                      ),
                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
