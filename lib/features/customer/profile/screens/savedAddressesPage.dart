import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/home/screens/locationPickerPage.dart';
import 'package:app/features/customer/profile/providers/profileProviders.dart';
import 'package:app/features/customer/profile/widgets/editAddressSheet.dart';
import 'package:app/features/customer/profile/widgets/savedAddressCard.dart';
import 'package:app/features/customer/profile/widgets/savedAddressSkeleton.dart';

class SavedAddressesPage extends ConsumerStatefulWidget {
  final bool isSelecting;
  const SavedAddressesPage({super.key, this.isSelecting = false});

  @override
  ConsumerState<SavedAddressesPage> createState() => _SavedAddressesPageState();
}

class _SavedAddressesPageState extends ConsumerState<SavedAddressesPage> {
  List<Map<String, dynamic>> get _addresses => ref.watch(savedAddressesListProvider);
  bool get _isLoading => ref.watch(savedAddressesLoadingProvider);

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final userRepo = ref.read(userRepositoryProvider);
    final authRepo = ref.read(authRepositoryProvider);

    if (!authRepo.isLoggedIn) {
      if (mounted) {
        ref.read(savedAddressesListProvider.notifier).state = [];
        ref.read(savedAddressesLoadingProvider.notifier).state = false;
      }
      return;
    }

    final hasCache = await userRepo.hasAddressCache();
    final cached = await userRepo.getCachedAddresses();
    if ((hasCache || cached.isNotEmpty) && mounted) {
      ref.read(savedAddressesListProvider.notifier).state = cached;
      ref.read(savedAddressesLoadingProvider.notifier).state = false;
    }

    try {
      final serverAddresses = await userRepo.fetchAddresses(authRepo.authHeaders);
      if (mounted) {
        ref.read(savedAddressesListProvider.notifier).state =
            List<Map<String, dynamic>>.from(serverAddresses);
        ref.read(savedAddressesLoadingProvider.notifier).state = false;
      }
    } catch (e) {
      debugPrint('[SavedAddressesPage] Background sync error: $e');
      if (mounted) {
        ref.read(savedAddressesLoadingProvider.notifier).state = false;
      }
    }
  }

  Future<void> _handleDelete(int index) async {
    final addr = _addresses[index];
    final addrId = addr['id']?.toString() ?? '';
    if (addrId.isEmpty) return;

    final list = List<Map<String, dynamic>>.from(ref.read(savedAddressesListProvider));
    list.removeAt(index);
    ref.read(savedAddressesListProvider.notifier).state = list;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text('Address "${addr['label'] ?? 'Address'}" deleted'),
            ],
          ),
          backgroundColor: const Color(0xFF2D2D2D),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }

    try {
      final headers = ref.read(authRepositoryProvider).authHeaders;
      await ref.read(userRepositoryProvider).deleteAddress(headers, addrId);
    } catch (e) {
      debugPrint('[SavedAddressesPage] Error during address delete: $e');
    }
  }

  Future<void> _onAddNewAddressPressed() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LocationPickerPage(isAddingNewAddress: true),
      ),
    );
    _loadAddresses();
  }

  void _editAddress(int index) {
    final addr = _addresses[index];
    final currentUser = ref.read(authRepositoryProvider).currentUser;

    showEditAddressSheet(
      context,
      address: addr,
      fallbackName: currentUser?['name']?.toString() ?? '',
      fallbackPhone: currentUser?['phone']?.toString() ?? '',
      onSave: (updates) async {
        final headers = ref.read(authRepositoryProvider).authHeaders;
        final success = await ref.read(userRepositoryProvider).updateAddress(
              headers,
              addr['id'],
              updates,
            );
        if (success) _loadAddresses();
        return success;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.read(authRepositoryProvider);
    final isLoggedIn = authRepo.isLoggedIn;
    final currentUser = authRepo.currentUser;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Color(0xFF1E2022),
              size: 22,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Saved Addresses',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.w800,
              fontSize: 19,
              letterSpacing: -0.4,
            ),
          ),
          centerTitle: true,
        ),
        body: _isLoading && _addresses.isEmpty
            ? const SavedAddressesSkeletonList()
            : !isLoggedIn
                ? const SavedAddressesGuestState()
                : RefreshIndicator(
                    color: const Color(0xFF1B6B44),
                    onRefresh: _loadAddresses,
                    child: _addresses.isEmpty
                        ? const SavedAddressesEmptyState()
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: _addresses.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1, color: AppColors.divider),
                            itemBuilder: (context, index) {
                              final addr = _addresses[index];
                              return SavedAddressTile(
                                address: addr,
                                fallbackName: currentUser?['name']?.toString() ?? '',
                                fallbackPhone: currentUser?['phone']?.toString() ?? '',
                                isSelecting: widget.isSelecting,
                                onSelect: () async {
                                  await ref
                                      .read(userRepositoryProvider)
                                      .setSelectedAddress(addr);
                                  if (context.mounted) {
                                    Navigator.pop(context, addr);
                                  }
                                },
                                onEdit: () => _editAddress(index),
                                onDelete: () => _handleDelete(index),
                              );
                            },
                          ),
                  ),
        bottomNavigationBar: isLoggedIn
            ? SavedAddressesBottomButton(onPressed: _onAddNewAddressPressed)
            : null,
      ),
    );
  }
}
