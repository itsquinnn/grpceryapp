import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/profile/providers/profileProviders.dart';
import 'package:app/features/customer/profile/screens/editProfilePage.dart';
import 'package:app/features/customer/profile/widgets/personalInfoComponents.dart';
import 'package:app/features/customer/profile/widgets/personalInfoHeader.dart';
import 'package:app/features/customer/profile/widgets/profileSignInPrompt.dart';

class PersonalInfoPage extends ConsumerStatefulWidget {
  final bool isRider;

  const PersonalInfoPage({super.key, this.isRider = false});

  @override
  ConsumerState<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends ConsumerState<PersonalInfoPage> {
  Map<String, dynamic> get _info => ref.watch(personalInfoStateProvider);
  String get _name => _info['name']?.toString() ?? '';
  String get _username => _info['username']?.toString() ?? '';
  String get _email => _info['email']?.toString() ?? '';
  String get _phone => _info['phone']?.toString() ?? '';
  String? get _avatarUrl => _info['profile_image'] ?? _info['avatar_url'];
  String get _gender => _info['gender']?.toString() ?? 'Not selected';
  String get _tier => _info['tier']?.toString() ?? 'Bronze';
  int get _totalOrders => (_info['totalOrders'] as num?)?.toInt() ?? 0;
  int get _wishlistCount => (_info['wishlistCount'] as num?)?.toInt() ?? 0;
  int get _vouchersCount => (_info['vouchersCount'] as num?)?.toInt() ?? 0;
  String get _createdAt => _info['created_at']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_initFromCurrentUser);
    ref.read(authRepositoryProvider).authStateNotifier.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (mounted) _initFromCurrentUser();
  }

  void _initFromCurrentUser() {
    final authRepo = ref.read(authRepositoryProvider);
    final user = authRepo.currentUser;
    if (user != null) {
      ref.read(personalInfoStateProvider.notifier).state = {
        'name': user['name']?.toString() ?? user['username']?.toString() ?? 'User',
        'username': user['username']?.toString() ?? '',
        'email': user['email']?.toString() ?? '',
        'phone': user['phone']?.toString() ?? '',
        'avatar_url': user['profile_image'] ?? user['avatar_url'],
        'gender': user['gender']?.toString() ?? 'Not selected',
        'referral_code': user['referral_code']?.toString() ?? '',
        'created_at': user['created_at']?.toString() ?? '',
      };
      _loadProfileData();
    } else {
      ref.read(personalInfoStateProvider.notifier).state = {};
    }
  }

  @override
  void dispose() {
    ref.read(authRepositoryProvider).authStateNotifier.removeListener(_onAuthChanged);
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) return;
    final userRepo = ref.read(userRepositoryProvider);

    try {
      final profile = await userRepo.fetchMyProfile(authRepo.authHeaders);
      final stats = await userRepo.getCachedStats() ??
          await userRepo.fetchStats(authRepo.authHeaders);

      int wishlistCount = 0;
      int vouchersCount = 0;
      try {
        final favsRes = await http.get(
          Uri.parse('${AppConfig.apiUrl}/favorites'),
          headers: authRepo.authHeaders,
        );
        if (favsRes.statusCode == 200) {
          final d = jsonDecode(favsRes.body);
          final list = (d['data']?['favorites'] as List?) ??
              (d['favorites'] as List?) ??
              [];
          wishlistCount = list.length;
        }
      } catch (_) {}

      try {
        final offersRes = await http.get(
          Uri.parse('${AppConfig.apiUrl}/promotions/my-offers'),
          headers: authRepo.authHeaders,
        );
        if (offersRes.statusCode == 200) {
          final d = jsonDecode(offersRes.body);
          final list = (d['data']?['active'] as List?) ??
              (d['active'] as List?) ??
              [];
          vouchersCount = list.length;
        }
      } catch (_) {}

      if (mounted) {
        final current = Map<String, dynamic>.from(ref.read(personalInfoStateProvider));
        for (final key in [
          'name',
          'username',
          'email',
          'gender',
          'profile_image',
        ]) {
          if (profile[key] != null && profile[key].toString().isNotEmpty) {
            current[key] = profile[key].toString();
          }
        }
        if (profile['phone'] != null) current['phone'] = profile['phone'].toString();
        if (profile['referral_code'] != null) {
          current['referral_code'] = profile['referral_code'].toString();
        }
        if (profile['created_at'] != null) {
          current['created_at'] = profile['created_at'].toString();
        }

        current['tier'] = stats['tier']?.toString() ?? 'Bronze';
        current['points'] = stats['points'] is int
            ? stats['points']
            : int.tryParse(stats['points']?.toString() ?? '0') ?? 0;
        current['totalOrders'] = stats['totalOrders'] is int
            ? stats['totalOrders']
            : int.tryParse(stats['totalOrders']?.toString() ?? '0') ?? 0;
        current['wishlistCount'] = wishlistCount;
        current['vouchersCount'] = vouchersCount;

        ref.read(personalInfoStateProvider.notifier).state = current;
      }
    } catch (e) {
      debugPrint('[PersonalInfoPage] Error loading profile: $e');
    }
  }

  Future<void> _openEditProfile() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
      return;
    }
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfilePage()),
    );
    if (updated == true && mounted) {
      _initFromCurrentUser();
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = ref.read(authRepositoryProvider);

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
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          titleSpacing: 0,
          title: Text(
            'Personal Information',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          centerTitle: false,
          actions: [
            ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: authRepo.authStateNotifier,
              builder: (context, user, _) {
                if (user == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: InkWell(
                      onTap: _openEditProfile,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              size: 15,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Edit',
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: authRepo.authStateNotifier,
          builder: (context, currentUser, _) {
            if (currentUser == null) {
              return const ProfileSignInPrompt(
                message:
                    'You are currently signed out. Please log in to view and manage your personal details, membership tier, and security settings.',
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                MediaQuery.paddingOf(context).bottom + 40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PersonalInfoHeader(
                    name: _name,
                    username: _username,
                    email: _email,
                    avatarUrl: _avatarUrl,
                    tier: _tier,
                    createdAt: _createdAt,
                    totalOrders: _totalOrders,
                    wishlistCount: _wishlistCount,
                    vouchersCount: _vouchersCount,
                    isRider: widget.isRider,
                    onAvatarTap: _openEditProfile,
                  ),
                  const SizedBox(height: 12),
                  const PersonalInfoSectionHeader(title: 'Basic Details'),
                  PersonalInfoListTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Full Name',
                    value: _name.isNotEmpty ? _name : 'Not set',
                    onTap: _openEditProfile,
                  ),
                  const PersonalInfoDivider(),
                  PersonalInfoListTile(
                    icon: Icons.alternate_email_rounded,
                    label: 'Username',
                    value: _username.isNotEmpty ? '@$_username' : 'Not set',
                    onTap: _openEditProfile,
                  ),
                  const PersonalInfoDivider(),
                  PersonalInfoListTile(
                    icon: Icons.transgender_rounded,
                    label: 'Gender',
                    value: _gender.isNotEmpty ? _gender : 'Not selected',
                    onTap: _openEditProfile,
                  ),
                  const PersonalInfoSectionHeader(
                    title: 'Contact & Account Security',
                  ),
                  PersonalInfoListTile(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email Address',
                    value: _email.isNotEmpty ? _email : 'Not added',
                    valueColor: _email.isNotEmpty
                        ? AppColors.textPrimary
                        : const Color(0xFF64748B),
                    badge: _email.isNotEmpty
                        ? const PersonalInfoVerifiedBadge()
                        : null,
                    trailingActionText: _email.isEmpty ? 'Add' : null,
                    onTap: () {
                      if (_email.isNotEmpty) {
                        _showToast('Email address is verified & secured.');
                      } else {
                        _openEditProfile();
                      }
                    },
                  ),
                  const PersonalInfoDivider(),
                  PersonalInfoListTile(
                    icon: Icons.phone_outlined,
                    label: 'Phone Number',
                    value: _phone.isNotEmpty ? _phone : 'Not added',
                    valueColor: _phone.isNotEmpty
                        ? AppColors.textPrimary
                        : const Color(0xFF64748B),
                    trailingActionText: _phone.isEmpty ? 'Add' : null,
                    onTap: _openEditProfile,
                  ),
                  if (_phone.isEmpty) ...[
                    const SizedBox(height: 8),
                    PersonalInfoPhoneAlertBanner(onTap: _openEditProfile),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
