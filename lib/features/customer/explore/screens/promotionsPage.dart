import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/features/customer/explore/screens/myOffersPage.dart';
import 'package:app/features/customer/explore/providers/exploreProviders.dart';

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
      final badge =
          p['badge_text'] ??
          (discountType == 'free_delivery'
              ? 'FREE DELIVERY'
              : '${p['discount_value'] ?? 10}% OFF');
      final termsList =
          (p['terms'] as List<dynamic>?) ??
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

    ref.read(promotionsOffersProvider.notifier).state =
        List<Map<String, dynamic>>.from(mapped);
  }

  Future<void> _fetchPromotions() async {
    try {
      final backendPromos = await ref
          .read(exploreRepositoryProvider)
          .fetchPromotions();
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
          content: Text(
            'Enter a promo code first',
            style: GoogleFonts.outfit(fontSize: 13),
          ),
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
          backgroundColor: const Color(0xFF185B3A),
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
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showTermsModal(Map<String, dynamic> offer) {
    final terms =
        (offer['terms'] as List<dynamic>?) ??
        ['Standard terms and conditions apply.'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Terms (${offer['code']})',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...terms.map(
                (term) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(
                          Icons.circle,
                          size: 5,
                          color: Color(0xFF185B3A),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          term.toString(),
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: const Color(0xFF475569),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _applyCoupon(offer['code'].toString());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185B3A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Apply ${offer['code']}',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPromoInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _promoCodeController,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: _applyCoupon,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
              letterSpacing: 0.4,
            ),
            decoration: InputDecoration(
              hintText: 'Enter promo code',
              hintStyle: GoogleFonts.outfit(
                fontSize: 13.5,
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Icon(
                Icons.local_offer_outlined,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF185B3A)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 46,
          child: ElevatedButton(
            onPressed: () => _applyCoupon(_promoCodeController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF185B3A),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Apply',
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOfferRow(Map<String, dynamic> offer) {
    final code = offer['code']?.toString() ?? '';
    final isApplied = _appliedCode == code;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        offer['badge']?.toString() ?? 'OFFER',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF185B3A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  offer['title']?.toString() ?? '',
                  style: GoogleFonts.outfit(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  offer['conditions']?.toString() ?? '',
                  style: GoogleFonts.outfit(
                    fontSize: 12.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      offer['expiry']?.toString() ?? '',
                      style: GoogleFonts.outfit(
                        fontSize: 11.5,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _showTermsModal(offer),
                      child: Text(
                        'T&C',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF185B3A),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: () => _applyCoupon(code),
            style: TextButton.styleFrom(
              backgroundColor: isApplied
                  ? const Color(0xFF185B3A)
                  : const Color(0xFFF8FAFC),
              foregroundColor: isApplied
                  ? Colors.white
                  : const Color(0xFF185B3A),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isApplied
                      ? const Color(0xFF185B3A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Text(
              isApplied ? 'Applied' : 'Apply',
              style: GoogleFonts.outfit(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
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
              color: Color(0xFF0F172A),
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Promotions & Offers',
            style: GoogleFonts.outfit(
              color: const Color(0xFF0F172A),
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
                  color: const Color(0xFF185B3A),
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
              child: _buildPromoInput(),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
            Expanded(
              child: offers.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.local_offer_outlined,
                      title: 'No active offers',
                      subtitle:
                          'Check back later for promotions or enter a promo code above.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: offers.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFF1F5F9),
                      ),
                      itemBuilder: (context, index) =>
                          _buildOfferRow(offers[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
