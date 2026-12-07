import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

/// Shared bottom sheet for sending a direct push notification or global broadcast.
Future<void> showUserNotificationSheet(
  BuildContext context, {
  required Map<String, String> authHeaders,
  Map<String, dynamic>? user,
  bool isGlobal = false,
  bool showCategorySelector = false,
  String? targetNameOverride,
  VoidCallback? onSent,
}) {
  final titleCtrl = TextEditingController();
  final bodyCtrl = TextEditingController();
  String selectedType = 'system';
  bool isSending = false;

  final targetName = targetNameOverride ??
      (isGlobal ? 'All Registered Users' : (user?['name'] ?? user?['email'] ?? 'User').toString());

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBottomSheetHandle(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.infoSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: AppColors.info, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isGlobal
                              ? 'Broadcast Announcement'
                              : (showCategorySelector ? 'Send Push Notification' : 'Direct Push Notification'),
                          style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        Text(
                          showCategorySelector ? 'Recipient: $targetName' : 'Sending to: $targetName',
                          style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (showCategorySelector) ...[
                Text(
                  'Notification Category',
                  style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    _notifTypeChip('System', 'system', selectedType, (t) => setModalState(() => selectedType = t)),
                    _notifTypeChip('Promo', 'promo', selectedType, (t) => setModalState(() => selectedType = t)),
                    _notifTypeChip('Order', 'order', selectedType, (t) => setModalState(() => selectedType = t)),
                    _notifTypeChip('Alert', 'alert', selectedType, (t) => setModalState(() => selectedType = t)),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              Text(
                'Notification Title',
                style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: titleCtrl,
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: _sheetInputDecoration(
                  showCategorySelector
                      ? 'e.g. Special Weekend Deal / Account Notice'
                      : 'e.g. Account Notice / Special Offer',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                showCategorySelector ? 'Message Body' : 'Message Details',
                style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: bodyCtrl,
                maxLines: 3,
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: _sheetInputDecoration('Type your message details here...'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          final title = titleCtrl.text.trim();
                          final body = bodyCtrl.text.trim();
                          if (title.isEmpty || body.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please provide both title and message')),
                            );
                            return;
                          }

                          setModalState(() => isSending = true);
                          try {
                            final payload = {
                              'title': title,
                              'body': body,
                              'type': selectedType,
                              if (isGlobal) 'is_global': true else 'user_id': user?['id'],
                            };
                            final res = await http.post(
                              Uri.parse('${AppConfig.apiUrl}/notifications'),
                              headers: {
                                ...authHeaders,
                                'Content-Type': 'application/json',
                              },
                              body: jsonEncode(payload),
                            );

                            if (context.mounted && ctx.mounted) {
                              Navigator.pop(ctx);
                              if (res.statusCode == 200) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isGlobal ? 'Broadcast sent to all users!' : 'Notification sent to $targetName',
                                    ),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                                onSent?.call();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Failed to deliver notification'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                              );
                            }
                          } finally {
                            if (ctx.mounted) setModalState(() => isSending = false);
                          }
                        },
                  icon: isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  label: Text(
                    isSending ? 'Sending...' : 'Send Notification',
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _notifTypeChip(String label, String key, String selected, ValueChanged<String> onSelect) {
  final isSelected = selected == key;
  return ChoiceChip(
    label: Text(
      label,
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        color: isSelected ? Colors.white : AppColors.textSecondary,
      ),
    ),
    selected: isSelected,
    selectedColor: AppColors.primary,
    backgroundColor: AppColors.divider,
    showCheckmark: false,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    onSelected: (_) => onSelect(key),
  );
}

/// Shared bottom sheet for crediting or deducting user loyalty points.
Future<void> showAdjustPointsSheet(
  BuildContext context, {
  required dynamic userId,
  required dynamic currentPointsBalance,
  required Map<String, String> authHeaders,
  VoidCallback? onUpdated,
}) {
  final amountCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  bool isCredit = true;
  bool isSubmitting = false;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBottomSheetHandle(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warningSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.stars_rounded, color: AppColors.warning, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Adjust Loyalty Points',
                          style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        Text(
                          'Current Balance: ${currentPointsBalance ?? 0} Pts',
                          style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => isCredit = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isCredit ? const Color(0xFFF0FDF4) : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCredit ? AppColors.success : AppColors.border,
                            width: isCredit ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_circle_outline_rounded,
                              size: 16,
                              color: isCredit ? AppColors.success : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Add Points (+)',
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: isCredit ? FontWeight.bold : FontWeight.w600,
                                color: isCredit ? AppColors.success : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => isCredit = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !isCredit ? const Color(0xFFFFF1F2) : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: !isCredit ? const Color(0xFFE11D48) : AppColors.border,
                            width: !isCredit ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.remove_circle_outline_rounded,
                              size: 16,
                              color: !isCredit ? const Color(0xFFE11D48) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Deduct Points (-)',
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: !isCredit ? FontWeight.bold : FontWeight.w600,
                                color: !isCredit ? const Color(0xFFE11D48) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Points Amount',
                style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: _sheetInputDecoration('e.g. 100, 250, 500'),
              ),
              const SizedBox(height: 12),
              Text(
                'Reason / Description',
                style: GoogleFonts.outfit(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: reasonCtrl,
                style: GoogleFonts.outfit(fontSize: 14),
                decoration: _sheetInputDecoration('e.g. VIP Bonus, Referral Reward, Compensation'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCredit ? AppColors.primary : const Color(0xFFE11D48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
                          final reason = reasonCtrl.text.trim();
                          if (amt <= 0 || reason.isEmpty) return;

                          final delta = isCredit ? amt : -amt;
                          setModalState(() => isSubmitting = true);
                          try {
                            final res = await http.post(
                              Uri.parse('${AppConfig.apiUrl}/admin/users/points'),
                              headers: {
                                ...authHeaders,
                                'Content-Type': 'application/json',
                              },
                              body: jsonEncode({
                                'user_id': userId,
                                'delta': delta,
                                'reason': reason,
                              }),
                            );
                            if (context.mounted && ctx.mounted) {
                              Navigator.pop(ctx);
                              if (res.statusCode == 200) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isCredit ? '$amt points granted successfully' : '$amt points deducted',
                                    ),
                                    backgroundColor: isCredit ? AppColors.primary : const Color(0xFFE11D48),
                                  ),
                                );
                                onUpdated?.call();
                              }
                            }
                          } catch (_) {
                          } finally {
                            if (ctx.mounted) setModalState(() => isSubmitting = false);
                          }
                        },
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                  label: Text(
                    isSubmitting ? 'Updating...' : (isCredit ? 'Credit Points' : 'Deduct Points'),
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

InputDecoration _sheetInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.background,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}
