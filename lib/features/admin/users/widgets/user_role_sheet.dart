import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';

/// Shared admin timestamp formatter used across user details, activity, and session views.
String formatAdminDateTime(dynamic dtString) {
  if (dtString == null || dtString.toString().trim().isEmpty) return 'Not recorded';
  try {
    final dt = DateTime.parse(dtString.toString()).toLocal();
    final year = dt.year;
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hourNum = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$year-$month-$day • $hourNum:$min $period';
  } catch (_) {
    return dtString.toString().split('T').first;
  }
}

/// Reusable bottom sheet for changing a user's account role.
Future<void> showUserRolePickerSheet(
  BuildContext context, {
  required String currentRole,
  String? userName,
  required ValueChanged<String> onSelected,
}) {
  final normalized = currentRole.toLowerCase() == 'user' ? 'customer' : currentRole.toLowerCase();

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBottomSheetHandle(),
          const SizedBox(height: 16),
          Text(
            userName != null ? 'Change Account Role' : 'Change User Role',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          if (userName != null)
            Text(
              'Assign role for $userName',
              style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF64748B)),
            ),
          const SizedBox(height: 16),
          _RoleTile(
            label: 'Customer / Shopper',
            subtitle: userName != null ? 'Standard shopper with store purchasing access' : null,
            icon: Icons.person_outline_rounded,
            isSelected: normalized == 'customer',
            onTap: () {
              Navigator.pop(ctx);
              if (normalized != 'customer') onSelected('customer');
            },
          ),
          _RoleTile(
            label: 'Store Administrator',
            subtitle: userName != null ? 'Full access to products, metrics, and banners' : null,
            icon: Icons.shield_outlined,
            isSelected: normalized == 'admin',
            onTap: () {
              Navigator.pop(ctx);
              if (normalized != 'admin') onSelected('admin');
            },
          ),
          _RoleTile(
            label: 'Delivery Driver',
            subtitle: userName != null ? 'Access to order dispatch and status delivery' : null,
            icon: Icons.local_shipping_outlined,
            isSelected: normalized == 'delivery_man',
            onTap: () {
              Navigator.pop(ctx);
              if (normalized != 'delivery_man') onSelected('delivery_man');
            },
          ),
        ],
      ),
    ),
  );
}

class _RoleTile extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTile({
    required this.label,
    this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0FDF4) : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.success : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryMint : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: isSelected ? AppColors.success : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected && subtitle == null ? AppColors.success : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.outfit(fontSize: 11.5, color: const Color(0xFF64748B)),
                    ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
          ],
        ),
      ),
    );
  }
}

/// Reusable bottom sheet for changing a user's account status.
Future<void> showUserStatusPickerSheet(
  BuildContext context, {
  required String currentStatus,
  required ValueChanged<String> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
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
          Text(
            'Change Account Status',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 14),
          _StatusOptionTile(
            label: 'Active (Normal Access)',
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
            isSelected: currentStatus == 'active',
            onTap: () {
              Navigator.pop(ctx);
              onSelected('active');
            },
          ),
          _StatusOptionTile(
            label: 'Inactive (Suspended Temporarily)',
            icon: Icons.pause_circle_outline_rounded,
            color: AppColors.warning,
            isSelected: currentStatus == 'inactive',
            onTap: () {
              Navigator.pop(ctx);
              onSelected('inactive');
            },
          ),
          _StatusOptionTile(
            label: 'Suspended / Banned',
            icon: Icons.block_rounded,
            color: const Color(0xFFE11D48),
            isSelected: currentStatus == 'suspended',
            onTap: () {
              Navigator.pop(ctx);
              onSelected('suspended');
            },
          ),
        ],
      ),
    ),
  );
}

class _StatusOptionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusOptionTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? color : const Color(0xFF64748B), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? color : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}

/// Modal bottom sheet displaying a user's saved delivery addresses.
Future<void> showUserAddressesSheet(
  BuildContext context, {
  required Map<String, dynamic> user,
  required Map<String, String> authHeaders,
}) {
  final targetName = (user['name'] ?? user['email'] ?? 'User').toString();
  final userId = user['id'];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      height: MediaQuery.of(ctx).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBottomSheetHandle(),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.location_on_outlined, color: Color(0xFF059669), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saved Delivery Addresses',
                      style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Text(
                      'User: $targetName',
                      style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<http.Response>(
              future: http.get(
                Uri.parse('${AppConfig.apiUrl}/admin/users/$userId/activity'),
                headers: authHeaders,
              ),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }
                if (snap.hasError || snap.data?.statusCode != 200) {
                  return Center(
                    child: Text('Failed to load addresses', style: GoogleFonts.outfit(color: Colors.red)),
                  );
                }
                final data = jsonDecode(snap.data!.body);
                final addresses = (data['addresses'] ?? []) as List;

                if (addresses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_off_outlined, size: 40, color: Color(0xFFCBD5E1)),
                        const SizedBox(height: 8),
                        Text(
                          'No saved addresses for this user',
                          style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: addresses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final a = addresses[i];
                    final label = (a['label'] ?? 'Home').toString();
                    final isDefault = a['is_default'] == true;
                    final recName = (a['name'] ?? '').toString();
                    final phone = (a['phone'] ?? '').toString();
                    final street = (a['street'] ?? '').toString();
                    final details = (a['details'] ?? '').toString();

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDefault ? const Color(0xFF86EFAC) : AppColors.border,
                          width: isDefault ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.infoSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          label.toLowerCase() == 'work'
                                              ? Icons.work_outline_rounded
                                              : Icons.home_outlined,
                                          size: 12,
                                          color: AppColors.info,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          label.toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.info,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isDefault) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryMint,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'DEFAULT',
                                        style: GoogleFonts.outfit(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF15803D),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (phone.isNotEmpty)
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF64748B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      phone,
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (recName.isNotEmpty)
                            Text(
                              recName,
                              style: GoogleFonts.outfit(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          Text(
                            street,
                            style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF334155)),
                          ),
                          if (details.isNotEmpty)
                            Text(
                              details,
                              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
