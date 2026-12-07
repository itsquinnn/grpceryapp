import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/widgets/bounceButton.dart';
import 'package:app/features/customer/explore/providers/exploreProviders.dart';
import 'package:app/features/customer/explore/widgets/activeOfferCard.dart';
import 'package:app/features/customer/explore/widgets/offerEmptyState.dart';
import 'package:app/features/customer/explore/widgets/offerHistoryCards.dart';

class MyOffersPage extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const MyOffersPage({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<MyOffersPage> createState() => _MyOffersPageState();
}

class _MyOffersPageState extends ConsumerState<MyOffersPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copyPromoCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ref.read(myOffersCopiedCodeProvider.notifier).state = code;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Coupon "$code" copied to clipboard!',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1B3D2F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offersAsync = ref.watch(myOffersFutureProvider);
    final copiedCode = ref.watch(myOffersCopiedCodeProvider);
    final offers = offersAsync.valueOrNull ?? const MyOffersData();
    final activeOffers = offers.activeOffers;
    final usedOffers = offers.usedOffers;
    final expiredOffers = offers.expiredOffers;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: BounceButton(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xFF1E2022),
              size: 24,
            ),
          ),
          title: const Text(
            'My Offers',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F5F7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: const Color(0xFF1B3D2F),
                unselectedLabelColor: const Color(0xFF717784),
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: 'Active (${activeOffers.length})'),
                  Tab(text: 'Used (${usedOffers.length})'),
                  Tab(text: 'Expired (${expiredOffers.length})'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            activeOffers.isEmpty
                ? const OfferEmptyState(
                    title: 'No Active Offers',
                    subtitle: 'Check back soon for new promotions and discounts.',
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    children: [
                      MyOffersSummaryCard(activeCount: activeOffers.length),
                      const SizedBox(height: 16),
                      ...activeOffers.map(
                        (o) => ActiveOfferCard(
                          offer: o,
                          isCopied: copiedCode == o['code'],
                          onCopy: _copyPromoCode,
                          onShowTerms: () => showMyOfferTermsModal(
                            context,
                            offer: o,
                            onCopy: _copyPromoCode,
                          ),
                        ),
                      ),
                    ],
                  ),
            usedOffers.isEmpty
                ? const OfferEmptyState(
                    title: 'No Used Offers',
                    subtitle: 'Your previously redeemed vouchers will appear here.',
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    children: usedOffers.map((o) => UsedOfferCard(offer: o)).toList(),
                  ),
            expiredOffers.isEmpty
                ? const OfferEmptyState(
                    title: 'No Expired Offers',
                    subtitle: 'None of your offers have expired yet.',
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    children: expiredOffers.map((o) => ExpiredOfferCard(offer: o)).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}
