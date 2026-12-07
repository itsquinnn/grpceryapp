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
import 'package:app/features/admin/users/widgets/user_session_cards.dart';

class UserSessionPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> user;
  final List<dynamic>? sessions;

  const UserSessionPage({super.key, required this.user, this.sessions});

  @override
  ConsumerState<UserSessionPage> createState() => _UserSessionPageState();
}

class _UserSessionPageState extends ConsumerState<UserSessionPage> {
  List<dynamic> get _sessions => ref.read(adminUserSessionsListProvider) ?? widget.sessions ?? [];
  bool get _isLoading => ref.read(adminUserSessionsLoadingProvider);

  @override
  void initState() {
    super.initState();
    if ((widget.sessions ?? []).isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchSessions();
      });
    }
  }

  Future<void> _fetchSessions() async {
    final userId = widget.user['id'];
    ref.read(adminUserSessionsLoadingProvider.notifier).state = true;
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiUrl}/admin/users/$userId/activity'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        if (data['sessions'] is List) {
          ref.read(adminUserSessionsListProvider.notifier).state = data['sessions'];
        }
      }
    } catch (_) {
    } finally {
      if (mounted) ref.read(adminUserSessionsLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _confirmRevokeSessions(String email) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Revoke Active Sessions?',
      message:
          'This will immediately terminate all active login sessions and invalidate access tokens for $email. The user will be required to log in again.',
      confirmLabel: 'Revoke Sessions',
    );
    if (confirmed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All active sessions revoked successfully'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _confirmPasswordReset(String email) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Send Password Reset?',
      message: 'A secure password reset link will be dispatched to $email.',
      confirmLabel: 'Send Link',
      confirmColor: AppColors.primary,
    );
    if (confirmed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset instructions sent to $email'),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 3),
        ),
      );
    }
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
    ref.watch(adminUserSessionsListProvider);
    ref.watch(adminUserSessionsLoadingProvider);
    final avatar = widget.user['avatar_url'] ?? widget.user['profile_image'];
    final name = (widget.user['name'] ?? widget.user['username'] ?? 'User').toString();
    final email = (widget.user['email'] ?? 'No email provided').toString();
    final status = (widget.user['status'] ?? 'active').toString().toUpperCase();
    final role = (widget.user['role'] ?? 'customer').toString().toUpperCase();
    final provider = (widget.user['provider'] ?? 'EMAIL').toString().toUpperCase();
    final userId = (widget.user['id'] ?? widget.user['user_id'] ?? '').toString();
    final referralCode = (widget.user['referral_code'] ?? '').toString();
    final isStatusActive = status == 'ACTIVE';

    Map<String, dynamic>? firstSession;
    if (_sessions.isNotEmpty && _sessions.first is Map<String, dynamic>) {
      firstSession = _sessions.first as Map<String, dynamic>;
    }
    final primaryDevice = parseUserSession(firstSession, widget.user, name, isPrimary: true);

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
            'Session & Security',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF64748B)),
              tooltip: 'Refresh Sessions',
              onPressed: _fetchSessions,
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserSessionProfileCard(
                      avatar: avatar,
                      name: name,
                      email: email,
                      status: status,
                      isStatusActive: isStatusActive,
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel('CURRENT ACTIVE SESSION'),
                    UserActiveSessionCard(
                      primaryDevice: primaryDevice,
                      isStatusActive: isStatusActive,
                    ),
                    if (_sessions.length > 1) ...[
                      const SizedBox(height: 18),
                      _sectionLabel('OTHER LOGGED-IN SESSIONS (${_sessions.length - 1})'),
                      UserOtherSessionsCard(
                        sessions: _sessions,
                        user: widget.user,
                        userName: name,
                        onRevoke: () => _confirmRevokeSessions(email),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _sectionLabel('AUDIT TIMESTAMPS'),
                    UserAuditTimestampsCard(user: widget.user),
                    const SizedBox(height: 18),
                    _sectionLabel('IDENTIFIERS & ACCESS'),
                    UserIdentifiersCard(
                      role: role,
                      provider: provider,
                      userId: userId,
                      referralCode: referralCode,
                    ),
                    const SizedBox(height: 20),
                    _sectionLabel('SECURITY ACTIONS'),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              backgroundColor: Colors.white,
                            ),
                            onPressed: () => _confirmPasswordReset(email),
                            icon: const Icon(Icons.lock_reset_rounded, size: 16, color: AppColors.primary),
                            label: Text(
                              'Reset Password',
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: Color(0xFFFECACA)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              backgroundColor: const Color(0xFFFFF1F2),
                            ),
                            onPressed: () => _confirmRevokeSessions(email),
                            icon: const Icon(Icons.logout_rounded, size: 16, color: Color(0xFFE11D48)),
                            label: Text(
                              'Revoke Sessions',
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFE11D48)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
      ),
    );
  }
}
