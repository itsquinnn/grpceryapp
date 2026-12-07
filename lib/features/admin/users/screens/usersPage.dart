import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/appEmptyState.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/core/widgets/app_search_bar.dart';
import 'package:app/features/admin/dashboard/providers/adminMockData.dart';
import 'package:app/features/admin/users/providers/adminUserProviders.dart';
import 'package:app/features/admin/users/screens/userDetailsPage.dart';
import 'package:app/features/admin/users/widgets/adminUserCard.dart';
import 'package:app/features/admin/users/widgets/user_broadcast_sheet.dart';
import 'package:app/features/admin/users/widgets/user_role_sheet.dart';

class UsersPage extends ConsumerStatefulWidget {
  final String? initialFilter;
  const UsersPage({super.key, this.initialFilter});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool get _isLoading => ref.read(adminUsersLoadingProvider);
  List<dynamic> get _users => ref.read(adminUsersListProvider);
  bool _isSearchVisible = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initialFilter != null) {
        ref.read(adminUserRoleFilterProvider.notifier).state = widget.initialFilter!;
      }
      _fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    if (!mounted) return;
    ref.read(adminUsersListProvider.notifier).state =
        List<Map<String, dynamic>>.from(AdminMockData.users);
    ref.read(adminUsersLoadingProvider.notifier).state = false;
  }

  List<dynamic> _filterUsers(String selectedRoleFilter, String searchQuery) {
    List<dynamic> list = List.from(_users);

    if (selectedRoleFilter != 'All') {
      final target = selectedRoleFilter.toLowerCase();
      list = list.where((u) {
        final r = (u['role'] ?? 'user').toString().toLowerCase();
        if (target == 'admins') return r == 'admin';
        if (target == 'customers') return r == 'user' || r == 'customer';
        if (target == 'delivery' || target == 'deliveryman') return r.contains('delivery');
        return true;
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      list = list.where((u) {
        final name = (u['name'] ?? u['full_name'] ?? '').toString().toLowerCase();
        final email = (u['email'] ?? '').toString().toLowerCase();
        final username = (u['username'] ?? '').toString().toLowerCase();
        final phone = (u['phone'] ?? '').toString().toLowerCase();
        return name.contains(q) || email.contains(q) || username.contains(q) || phone.contains(q);
      }).toList();
    }

    return list;
  }

  Future<void> _updateUserRole(dynamic userId, String currentName, String newRole) async {
    HapticFeedback.mediumImpact();
    try {
      final response = await http.patch(
        Uri.parse('${AppConfig.apiUrl}/admin/users'),
        headers: ref.read(authRepositoryProvider).authHeaders,
        body: jsonEncode({'id': userId, 'name': currentName, 'role': newRole}),
      );
      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Role updated to $newRole successfully'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchUsers();
      } else {
        debugPrint('Error updating user: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating user: $e');
    }
  }

  Future<void> _deleteUser(dynamic id, String userName) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete User Account?',
      message: 'Are you sure you want to delete account "$userName"? This action is permanent and cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirm || !mounted) return;

    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/users?id=$id'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        final currentUsers = List<dynamic>.from(ref.read(adminUsersListProvider));
        currentUsers.removeWhere((u) => u['id'] == id || u['user_id'] == id || u['account_id'] == id);
        ref.read(adminUsersListProvider.notifier).state = currentUsers;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User account deleted'),
            backgroundColor: Color(0xFFE11D48),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchUsers();
      }
    } catch (e) {
      debugPrint('Error deleting user: $e');
    }
  }

  void _openRoleSheet(Map<String, dynamic> user) {
    final name = (user['name'] ?? user['full_name'] ?? 'User').toString();
    showUserRolePickerSheet(
      context,
      currentRole: (user['role'] ?? 'customer').toString(),
      userName: name,
      onSelected: (newRole) => _updateUserRole(user['id'], name, newRole),
    );
  }

  void _openNotificationSheet(Map<String, dynamic>? user, {bool isGlobal = false}) {
    showUserNotificationSheet(
      context,
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
      user: user,
      isGlobal: isGlobal,
      showCategorySelector: true,
    );
  }

  void _openAddressesSheet(Map<String, dynamic> user) {
    showUserAddressesSheet(
      context,
      user: user,
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ref.watch(adminUsersLoadingProvider);
    ref.watch(adminUsersListProvider);
    final selectedRoleFilter = ref.watch(adminUserRoleFilterProvider);
    final searchQuery = ref.watch(adminUserSearchQueryProvider);
    final filtered = _filterUsers(selectedRoleFilter, searchQuery);
    final canPop = Navigator.canPop(context);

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
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: canPop
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 19),
                  onPressed: () => Navigator.pop(context),
                )
              : null,
          titleSpacing: canPop ? 0 : 20,
          title: Row(
            children: [
              Text(
                'Registered Users',
                style: GoogleFonts.outfit(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(color: AppColors.primaryMint, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  '${_users.length}',
                  style: GoogleFonts.outfit(fontSize: 11.5, fontWeight: FontWeight.w800, color: const Color(0xFF15803D)),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isSearchVisible ? Icons.close_rounded : Icons.search_rounded,
                color: AppColors.textPrimary,
                size: 21,
              ),
              onPressed: () {
                setState(() {
                  _isSearchVisible = !_isSearchVisible;
                  if (!_isSearchVisible) {
                    _searchCtrl.clear();
                    ref.read(adminUserSearchQueryProvider.notifier).state = '';
                  }
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.campaign_outlined, color: AppColors.primary, size: 23),
              tooltip: 'Broadcast Announcement',
              onPressed: () => _openNotificationSheet(null, isGlobal: true),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                children: [
                  if (_isSearchVisible) ...[
                    AppSearchBar(
                      controller: _searchCtrl,
                      hintText: 'Search by name, email, or phone...',
                      query: searchQuery,
                      onChanged: (val) => ref.read(adminUserSearchQueryProvider.notifier).state = val,
                      onClear: () {
                        _searchCtrl.clear();
                        ref.read(adminUserSearchQueryProvider.notifier).state = '';
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    height: 32,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildFilterChip('All', selectedRoleFilter),
                        _buildFilterChip('Admins', selectedRoleFilter),
                        _buildFilterChip('Customers', selectedRoleFilter),
                        _buildFilterChip('Deliveryman', selectedRoleFilter),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : filtered.isEmpty
                      ? AppEmptyState(
                          icon: Icons.group_off_rounded,
                          title: 'No users found',
                          subtitle: searchQuery.isNotEmpty
                              ? 'Try changing your search query.'
                              : 'No user records in this category.',
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _fetchUsers,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final u = filtered[index] as Map<String, dynamic>;
                              final name = (u['name'] ?? u['full_name'] ?? 'User').toString();
                              return AdminUserCard(
                                user: u,
                                onTap: () async {
                                  final deleted = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => UserDetailsPage(user: u)),
                                  );
                                  if (deleted == true && mounted) {
                                    final currentUsers = List<dynamic>.from(ref.read(adminUsersListProvider));
                                    currentUsers.removeWhere(
                                      (item) => item['id'] == u['id'] || item['user_id'] == u['id'] || item['account_id'] == u['id'],
                                    );
                                    ref.read(adminUsersListProvider.notifier).state = currentUsers;
                                  }
                                  if (mounted) _fetchUsers();
                                },
                                onShowAddresses: () => _openAddressesSheet(u),
                                onSendNotification: () => _openNotificationSheet(u),
                                onShowRoleSheet: () => _openRoleSheet(u),
                                onDelete: () => _deleteUser(u['id'], name),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String selectedRoleFilter) {
    final isSelected = selectedRoleFilter == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ref.read(adminUserRoleFilterProvider.notifier).state = label;
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
