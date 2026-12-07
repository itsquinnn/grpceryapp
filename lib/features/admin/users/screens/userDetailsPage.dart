import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/features/admin/users/providers/adminUserProviders.dart';
import 'package:app/features/admin/users/screens/editAccountPage.dart';
import 'package:app/features/admin/users/screens/userActivityPage.dart';
import 'package:app/features/admin/users/screens/userSessionPage.dart';
import 'package:app/features/admin/users/widgets/user_broadcast_sheet.dart';
import 'package:app/features/admin/users/widgets/user_details_sections.dart';
import 'package:app/features/admin/users/widgets/user_role_sheet.dart';

class UserDetailsPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailsPage({super.key, required this.user});

  @override
  ConsumerState<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends ConsumerState<UserDetailsPage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;

  bool get _isLoading => ref.read(adminUserDetailsProvider).isLoading;
  String get _currentRole =>
      ref.read(adminUserDetailsProvider).currentRole ??
      (widget.user['role'] ?? 'customer').toString().toLowerCase();
  String get _currentStatus =>
      ref.read(adminUserDetailsProvider).currentStatus ??
      (widget.user['status'] ?? 'active').toString().toLowerCase();
  String? get _selectedGender => ref.read(adminUserDetailsProvider).genderModified
      ? ref.read(adminUserDetailsProvider).selectedGender
      : widget.user['gender']?.toString();

  List<dynamic> get _orders => ref.read(adminUserDetailsProvider).orders;
  List<dynamic> get _sessions => ref.read(adminUserDetailsProvider).sessions;
  Map<String, dynamic> get _stats => ref.read(adminUserDetailsProvider).stats;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: (widget.user['name'] ?? '').toString());
    _emailCtrl = TextEditingController(text: (widget.user['email'] ?? '').toString());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchUserActivity() async {
    final userId = widget.user['id'];
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/users/$userId/activity'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        ref.read(adminUserDetailsProvider.notifier).setActivityData(
              orders: data['orders'] ?? [],
              sessions: data['sessions'] ?? [],
              stats: Map<String, dynamic>.from(data['stats'] ?? {}),
            );
      }
    } catch (e) {
      debugPrint('[AdminUserDetails] Error fetching activity: $e');
    }
  }

  Future<void> _openEditAccountInfoPage() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditAccountPage(
          user: widget.user,
          initialName: _nameCtrl.text,
          initialGender: _selectedGender,
          role: _currentRole,
          status: _currentStatus,
        ),
      ),
    );
    if (result != null && mounted) {
      if (result['name'] != null) _nameCtrl.text = result['name'].toString();
      ref.read(adminUserDetailsProvider.notifier).updateAccountInfo(
            name: result['name']?.toString(),
            gender: result['gender']?.toString(),
            updateGender: result.containsKey('gender'),
          );
    }
  }

  void _openUserSessionPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserSessionPage(user: widget.user, sessions: _sessions),
      ),
    );
  }

  void _openActivityPage(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserActivityPage(user: widget.user, initialCategory: category),
      ),
    );
  }

  Future<void> _saveUserDetails() async {
    HapticFeedback.mediumImpact();
    ref.read(adminUserDetailsProvider.notifier).setLoading(true);
    try {
      final body = <String, dynamic>{
        'id': widget.user['id'],
        'name': _nameCtrl.text.trim(),
        'gender': _selectedGender,
        'status': _currentStatus,
        'role': _currentRole,
      };
      final response = await http.patch(
        Uri.parse('${AppConfig.apiUrl}/admin/users'),
        headers: {
          ...ref.read(authRepositoryProvider).authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );
      if (mounted) {
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User profile updated successfully'), backgroundColor: AppColors.primary),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update user profile'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) ref.read(adminUserDetailsProvider.notifier).setLoading(false);
    }
  }

  Future<void> _deleteUserAccount() async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete User Account?',
      message:
          'Are you sure you want to permanently delete this user? All their orders, addresses, and history will be deleted.',
      confirmLabel: 'Delete Account',
    );
    if (!confirm || !mounted) return;

    ref.read(adminUserDetailsProvider.notifier).setLoading(true);
    final userId = widget.user['id'];
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.apiUrl}/admin/users?id=$userId'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete user: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) ref.read(adminUserDetailsProvider.notifier).setLoading(false);
    }
  }

  void _openAdjustPointsSheet() {
    showAdjustPointsSheet(
      context,
      userId: widget.user['id'],
      currentPointsBalance: _stats['points_balance'],
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
      onUpdated: _fetchUserActivity,
    );
  }

  void _openRolePicker() {
    showUserRolePickerSheet(
      context,
      currentRole: _currentRole,
      onSelected: (roleKey) {
        ref.read(adminUserDetailsProvider.notifier).setRole(roleKey);
        _saveUserDetails();
      },
    );
  }

  void _openStatusPicker() {
    showUserStatusPickerSheet(
      context,
      currentStatus: _currentStatus,
      onSelected: (statusKey) {
        ref.read(adminUserDetailsProvider.notifier).setStatus(statusKey);
        _saveUserDetails();
      },
    );
  }

  void _openNotificationComposer() {
    final targetName =
        _nameCtrl.text.isNotEmpty ? _nameCtrl.text : (_emailCtrl.text.isNotEmpty ? _emailCtrl.text : 'User');
    showUserNotificationSheet(
      context,
      authHeaders: ref.read(authRepositoryProvider).authHeaders,
      user: widget.user,
      targetNameOverride: targetName,
      onSent: _fetchUserActivity,
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF64748B),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adminUserDetailsProvider);
    final avatar = widget.user['avatar_url'] ?? widget.user['profile_image'];
    final name = _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'User';
    final username = (widget.user['username'] ?? '').toString();
    final provider = (widget.user['provider'] ?? 'EMAIL').toString().toUpperCase();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 16),
                ),
              ),
            ),
          ),
          title: Text(
            'User Profile',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
              child: ElevatedButton.icon(
                onPressed: _openEditAccountInfoPage,
                icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 15),
                label: Text('Edit', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.primaryMint,
                minHeight: 2.5,
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserHeroIdentityCard(
                      name: name,
                      email: _emailCtrl.text,
                      username: username,
                      provider: provider,
                      avatar: avatar,
                      currentRole: _currentRole,
                      currentStatus: _currentStatus,
                      onTapStatus: _openStatusPicker,
                      onTapRole: _openRolePicker,
                      onTapNotify: _openNotificationComposer,
                      onTapPoints: _openAdjustPointsSheet,
                      onTapDelete: _deleteUserAccount,
                    ),
                    const SizedBox(height: 16),
                    UserLoyaltyMetricsBanner(
                      loyaltyTier: (_stats['tier'] ?? 'Bronze').toString(),
                      pointsBalance: _stats['points_balance'] ?? 0,
                      totalSpentMoney: _stats['total_spent_money'] ?? 0,
                      totalOrdersCount: _stats['total_orders_count'] ?? _orders.length,
                    ),
                    const SizedBox(height: 20),
                    _sectionLabel('ACCOUNT & SECURITY'),
                    UserAccountSecurityCard(
                      displayName: name,
                      selectedGender: _selectedGender,
                      lastLoginAt: widget.user['last_login_at'],
                      createdAt: widget.user['created_at'],
                      onEditAccount: _openEditAccountInfoPage,
                      onOpenSession: _openUserSessionPage,
                      onOpenNotifications: () => _openActivityPage('notifications'),
                    ),
                    const SizedBox(height: 20),
                    _sectionLabel('ACTIVITY & RECORDS'),
                    UserActivityRecordsCard(onOpenCategory: _openActivityPage),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
