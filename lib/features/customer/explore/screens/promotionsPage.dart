import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/customer/explore/providers/exploreProviders.dart';
import 'package:app/features/customer/explore/screens/myOffersPage.dart';
import 'package:app/features/customer/explore/widgets/promotionOfferRow.dart';

class PromotionsPage extends ConsumerStatefulWidget {
  const PromotionsPage({super.key});

  @override
  ConsumerState<PromotionsPage> createState() => _PromotionsPageState();
}

class _PromotionsPageState extends ConsumerState<PromotionsPage> {
  final TextEditingController _promoCodeController = TextEditingController();

  String? get _appliedCode => ref.read(promotionsAppliedCodeProvider);
  List<Map<String, dynamic>> get _offers => ref.read(promotionsOffersProvider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final cached = ref.read(exploreRepositoryProvider).getCachedPromotions();
      if (cached.isNotEmpty) {
        _mapAndSetOffers(cached);
      }
      _fetchPromotions();
    });
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  void _mapAndSetOffers(List<dynamic> backendPromos) {
    final mapped = backendPromos.map((p) {
      final discountType = p['discount_type'] ?? 'percentage';
      final badge = p['badge_text'] ??
          (discountType == 'free_delivery'
              ? 'FREE DELIVERY'
              : '${p['discount_value'] ?? 10}% OFF');
      final termsList = (p['terms'] as List<dynamic>?) ??
          (p['terms_and_conditions'] != null
              ? [p['terms_and_conditions']]
              : [
                  'Valid on all eligible grocery orders.',
                  'Cannot be combined with other offers.',
                ]);

      return {
        'id': p['id']?.toString() ?? '',
        'code': p['code'] ?? 'OFFER',
        'badge': badge.toString(),
        'title': p['title'] ?? 'Exclusive Grocery Discount',
        'conditions': p['description'] ?? 'Valid on grocery orders',
        'expiry': p['expiry'] ?? 'Valid till 31 May 2026',
        'terms': termsList,
      };
    }).toList();

    ref.read(promotionsOffersProvider.notifier).state = List<Map<String, dynamic>>.from(mapped);
  }

  Future<void> _fetchPromotions() async {
    try {
      final backendPromos = await ref.read(exploreRepositoryProvider).fetchPromotions();
      if (mounted) {
        _mapAndSetOffers(backendPromos);
      }
    } catch (e) {
      debugPrint('[PromotionsPage] Background fetch: $e');
    }
  }

  void _applyCoupon(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enter a promo code first', style: GoogleFonts.outfit(fontSize: 13)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final matched = _offers.firstWhere(
      (o) => o['code'].toString().toUpperCase() == cleanCode,
      orElse: () => {},
    );

    if (matched.isNotEmpty) {
      ref.read(promotionsAppliedCodeProvider.notifier).state = cleanCode;
      Clipboard.setData(ClipboardData(text: cleanCode));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Code "$cleanCode" applied & copied',
            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Promo code "$cleanCode" is invalid or expired',
            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(promotionsAppliedCodeProvider);
    final offers = ref.watch(promotionsOffersProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Promotions & Offers',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyOffersPage(initialTabIndex: 0),
                  ),
                );
              },
              child: Text(
                'My Offers',
                style: GoogleFonts.outfit(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: PromotionCodeInput(
                controller: _promoCodeController,
                onApply: _applyCoupon,
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
            Expanded(
              child: offers.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.local_offer_outlined,
                      title: 'No active offers',
                      subtitle: 'Check back later for promotions or enter a promo code above.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: offers.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.divider,
                      ),
                      itemBuilder: (context, index) {
                        final offer = offers[index];
                        final code = offer['code']?.toString() ?? '';
                        return PromotionOfferRow(
                          offer: offer,
                          isApplied: _appliedCode == code,
                          onApply: () => _applyCoupon(code),
                          onShowTerms: () => showPromotionTermsSheet(
                            context,
                            offer: offer,
                            onApply: _applyCoupon,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
