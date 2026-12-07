import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/toast.dart';
import 'package:app/features/delivery/profile/widgets/rider_payout_widgets.dart';

class RiderPayoutPage extends ConsumerStatefulWidget {
  const RiderPayoutPage({super.key});

  @override
  ConsumerState<RiderPayoutPage> createState() => _RiderPayoutPageState();
}

class _RiderPayoutPageState extends ConsumerState<RiderPayoutPage> {
  Future<void> _confirmSettleCod(int amount) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Pay COD to Office?',
      message: 'Confirm you have handed over Rs $amount COD cash to the office.',
      confirmLabel: 'Confirm',
      confirmColor: AppColors.primary,
    );

    if (confirm && mounted) {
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Payout & COD Cash',
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: RiderPayoutSummaryTile(
                    label: 'Total Accumulated',
                    value: 'Rs $totalAccumulated',
                    badge: 'EARNINGS',
                    badgeBg: AppColors.primaryMint,
                    badgeColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RiderPayoutSummaryTile(
                    label: 'COD Due to Office',
                    value: 'Rs $codDue',
                    badge: hasCod ? 'TO PAY OFFICE' : 'SETTLED',
                    badgeBg:
                        hasCod ? AppColors.warningSoft : AppColors.primaryMint,
                    badgeColor: hasCod
                        ? const Color(0xFFB45309)
                        : AppColors.success,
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
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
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
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payoutHistory.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, idx) {
                final item = payoutHistory[idx];
                final type = item['type'];
                final isCod = type == 'cod' || type == 'cod_collected';
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => showRiderPayoutDetailsSheet(context, item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 2,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isCod
                                ? AppColors.warningSoft
                                : AppColors.primaryMint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isCod
                                ? Icons.storefront_outlined
                                : Icons.south_west_rounded,
                            size: 18,
                            color: isCod
                                ? const Color(0xFFB45309)
                                : AppColors.success,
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
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                item['subtitle']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                ),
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
                            color: isCod
                                ? AppColors.textPrimary
                                : AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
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
}
