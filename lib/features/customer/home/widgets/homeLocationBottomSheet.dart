import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_bottom_sheet_handle.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/home/providers/homeProviders.dart';
import 'package:app/features/customer/home/screens/locationPickerPage.dart';
import 'package:app/features/customer/profile/screens/savedAddressesPage.dart';

Future<void> showHomeLocationBottomSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String? currentUserLocation,
  required Future<void> Function() onReloadLocation,
}) async {
  ref.read(homeCatalogProvider.notifier).setLocationSheetOpen(true);

  final isLoggedIn = ref.read(authRepositoryProvider).isLoggedIn;
  final userRepo = ref.read(userRepositoryProvider);
  final savedAddresses = userRepo.getInMemoryAddresses();

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBottomSheetHandle(margin: EdgeInsets.only(bottom: 14)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Delivery Location',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(sheetContext),
                  child: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (savedAddresses.isNotEmpty) ...[
                    ...savedAddresses.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final addr = entry.value;
                      final street = addr['street']?.toString() ?? '';
                      final label = addr['label']?.toString() ?? 'Address';
                      final isSelected = currentUserLocation == street;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () async {
                              await ref.read(userRepositoryProvider).setSelectedAddress(addr);
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setString('user_location', street);
                              if (context.mounted) {
                                ref.read(homeCatalogProvider.notifier).setUserLocation(street);
                              }
                              if (sheetContext.mounted) Navigator.pop(sheetContext);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Icon(
                                    label.toLowerCase() == 'home'
                                        ? Icons.home_outlined
                                        : (label.toLowerCase() == 'office' ||
                                                label.toLowerCase() == 'work')
                                            ? Icons.work_outline_rounded
                                            : Icons.location_on_outlined,
                                    size: 20,
                                    color: isSelected ? AppColors.primary : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              label,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: isSelected
                                                    ? AppColors.primary
                                                    : AppColors.textPrimary,
                                              ),
                                            ),
                                            if (addr['is_default'] == true) ...[
                                              const SizedBox(width: 6),
                                              const Text(
                                                '• Default',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          street,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                          if (idx < savedAddresses.length - 1)
                            const Divider(height: 1, color: AppColors.divider),
                        ],
                      );
                    }),
                    const Divider(height: 20, color: AppColors.border),
                  ],
                  if (isLoggedIn)
                    InkWell(
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SavedAddressesPage()),
                        );
                        await onReloadLocation();
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 11),
                        child: Row(
                          children: [
                            Icon(Icons.bookmark_border_rounded, size: 19, color: AppColors.primary),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Manage Saved Addresses',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  InkWell(
                    onTap: () async {
                      if (!ref.read(authRepositoryProvider).isLoggedIn) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AuthPage()),
                        );
                        return;
                      }
                      Navigator.pop(sheetContext);
                      final newLocation = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const LocationPickerPage(isAddingNewAddress: true),
                        ),
                      );
                      if (newLocation != null && context.mounted) {
                        ref.read(homeCatalogProvider.notifier).setUserLocation(newLocation as String);
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        children: [
                          Icon(Icons.add_location_alt_outlined, size: 19, color: AppColors.primary),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Set location on Map',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  if (context.mounted) {
    ref.read(homeCatalogProvider.notifier).setLocationSheetOpen(false);
  }
}
