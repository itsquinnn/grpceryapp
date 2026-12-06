import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/widgets/toast.dart';

class RiderPayoutPage extends ConsumerStatefulWidget {
  const RiderPayoutPage({super.key});

  @override
  ConsumerState<RiderPayoutPage> createState() => _RiderPayoutPageState();
}

class _RiderPayoutPageState extends ConsumerState<RiderPayoutPage> {
  Future<void> _confirmSettleCod(int amount) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Pay COD to Office?',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: Text(
          'Confirm you have handed over Rs $amount COD cash to the office.',
          style: GoogleFonts.outfit(fontSize: 13.5, color: const Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF185B3A),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Confirm', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(deliveryRepositoryProvider).settleCodWithOffice();
      if (!mounted) return;
      setState(() {});
      AppToast.success(context, 'COD cash settled with office');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(deliveryRepositoryProvider);
    final totalAccumulated = repo.totalAccumulatedRs;
    final codDue = repo.codDueToOfficeRs;
    final payoutHistory = repo.payoutHistory;
    final hasCod = codDue > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          'Payout & COD Cash',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Accumulated Earnings & Office COD Summary Row
            Row(
              children: [
                Expanded(
                  child: _buildSummaryTile(
                    label: 'Total Accumulated',
                    value: 'Rs $totalAccumulated',
                    badge: 'EARNINGS',
                    badgeBg: const Color(0xFFDCFCE7),
                    badgeColor: const Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryTile(
                    label: 'COD Due to Office',
                    value: 'Rs $codDue',
                    badge: hasCod ? 'TO PAY OFFICE' : 'SETTLED',
                    badgeBg: hasCod ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7),
                    badgeColor: hasCod ? const Color(0xFFB45309) : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),

            if (hasCod) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => _confirmSettleCod(codDue),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185B3A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.storefront_outlined, size: 18, color: Colors.white),
                  label: Text(
                    'Pay Rs $codDue COD to Office',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),

            Text(
              'Payout & Settlement History',
              style: GoogleFonts.quicksand(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payoutHistory.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
              itemBuilder: (_, idx) {
                final item = payoutHistory[idx];
                final type = item['type'];
                final isCod = type == 'cod' || type == 'cod_collected';
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _showPayoutDetailsSheet(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCod ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isCod ? Icons.storefront_outlined : Icons.south_west_rounded,
                            size: 18,
                            color: isCod ? const Color(0xFFB45309) : const Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                item['subtitle']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item['amount']!,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isCod ? const Color(0xFF0F172A) : const Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF94A3B8)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPayoutDetailsSheet(Map<String, String> item) {
    final type = item['type'] ?? 'payout';
    final isCodCollected = type == 'cod_collected';
    final isCodSettled = type == 'cod';
    final statusText = isCodCollected
        ? 'Pending Office Settlement'
        : isCodSettled
            ? 'Settled at Office'
            : 'Completed';
    final methodText =
        (isCodCollected || isCodSettled) ? 'Cash (COD)' : 'Office Payout';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item['title'] ?? 'Transaction Details',
                style: GoogleFonts.quicksand(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item['subtitle'] ?? '',
                style: GoogleFonts.outfit(fontSize: 12.5, color: const Color(0xFF64748B)),
              ),
              const Divider(height: 24, color: Color(0xFFE2E8F0)),
              _buildDetailRow('Amount', item['amount'] ?? ''),
              _buildDetailRow('Method', methodText),
              _buildDetailRow('Status', statusText, isLast: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile({
    required String label,
    required String value,
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge,
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
