import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/customer/profile/providers/profileProviders.dart';
import 'package:app/features/customer/profile/widgets/editProfileComponents.dart';
import 'package:app/features/customer/profile/widgets/editProfileModals.dart';
import 'package:app/features/customer/profile/widgets/profileSignInPrompt.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  Map<String, dynamic> get _profileData => ref.watch(editProfileStateProvider);
  String get _name => _profileData['name']?.toString() ?? '';
  String get _username => _profileData['username']?.toString() ?? '';
  String get _email => _profileData['email']?.toString() ?? '';
  String get _phone => _profileData['phone']?.toString() ?? '';
  String? get _avatarUrl => _profileData['profile_image'] ?? _profileData['avatar_url'];
  XFile? get _selectedAvatarImage => ref.watch(editProfileAvatarProvider);
  String get _gender => _profileData['gender']?.toString() ?? 'Not selected';
  String get _genderPreference =>
      _profileData['genderPreference']?.toString() ?? 'Not selected';
  bool get _isLoading => ref.watch(editProfileLoadingProvider);

  void _setField(String key, dynamic value) {
    ref.read(editProfileStateProvider.notifier).state = {
      ...ref.read(editProfileStateProvider),
      key: value,
    };
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authRepo = ref.read(authRepositoryProvider);
      final user = authRepo.currentUser;
      ref.read(editProfileStateProvider.notifier).state = {
        'name': user?['name']?.toString() ?? '',
        'username': user?['username']?.toString() ?? '',
        'email': user?['email']?.toString() ?? '',
        'phone': user?['phone']?.toString() ?? '',
        'profile_image': user?['profile_image'] ?? user?['avatar_url'],
        'gender': user?['gender']?.toString() ?? 'Not selected',
        'genderPreference': 'Not selected',
      };

      if (authRepo.isLoggedIn) {
        _loadProfileData();
      }
    });
  }

  Future<void> _loadProfileData() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (!authRepo.isLoggedIn) return;
    final userRepo = ref.read(userRepositoryProvider);

    try {
      final profile = await userRepo.fetchMyProfile(authRepo.authHeaders);
      if (mounted) {
        final current = Map<String, dynamic>.from(ref.read(editProfileStateProvider));
        for (final key in ['name', 'username', 'email', 'gender', 'profile_image']) {
          if (profile[key] != null && profile[key].toString().isNotEmpty) {
            current[key] = profile[key].toString();
          }
        }
        if (profile['phone'] != null) current['phone'] = profile['phone'].toString();
        ref.read(editProfileStateProvider.notifier).state = current;
      }
    } catch (e) {
      debugPrint('[EditProfilePage] Error loading profile: $e');
    }
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (image != null && mounted) {
      ref.read(editProfileAvatarProvider.notifier).state = image;
    }
  }

  Future<void> _saveAllChanges() async {
    final authRepo = ref.read(authRepositoryProvider);
    final userRepo = ref.read(userRepositoryProvider);
    final user = authRepo.currentUser;

    final trimmedName = _name.trim();
    final trimmedUsername = _username.trim().toLowerCase();
    final trimmedPhone = _phone.trim();
    final trimmedGender = _gender.trim();

    if (trimmedName.isEmpty) {
      _showToast('Please enter your full name', isError: true);
      return;
    }
    if (trimmedUsername.isNotEmpty && trimmedUsername.length < 3) {
      _showToast('Username must be at least 3 characters', isError: true);
      return;
    }

    ref.read(editProfileLoadingProvider.notifier).state = true;

    try {
      String? finalAvatarUrl = _avatarUrl;

      if (_selectedAvatarImage != null) {
        final bytes = await _selectedAvatarImage!.readAsBytes();
        final uploadedUrl = await userRepo.uploadAvatar(
          authRepo.authHeaders,
          bytes,
          _selectedAvatarImage!.name,
        );
        if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
          finalAvatarUrl = uploadedUrl;
        }
      }

      final Map<String, dynamic> updates = {'name': trimmedName};
      if (trimmedUsername.isNotEmpty) updates['username'] = trimmedUsername;
      if (trimmedPhone.isNotEmpty) updates['phone'] = trimmedPhone;
      if (trimmedGender.isNotEmpty) updates['gender'] = trimmedGender;
      if (finalAvatarUrl != null && finalAvatarUrl.isNotEmpty) {
        updates['profile_image'] = finalAvatarUrl;
      }

      final success = await userRepo.updateProfile(authRepo.authHeaders, updates);
      if (!success) {
        throw Exception(
          'Profile update failed. The username might already be taken.',
        );
      }

      final updatedUser = {
        ...?user,
        ...updates,
        'profile_image': ?finalAvatarUrl,
      };
      authRepo.currentUser = updatedUser;
      authRepo.authStateNotifier.value = updatedUser;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', jsonEncode(updatedUser));

      if (mounted) {
        _showToast('Profile updated successfully!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('[EditProfilePage] Save Error: $e');
      final msg = e.toString().replaceAll('Exception:', '').trim();
      if (mounted) _showToast(msg, isError: true);
    } finally {
      if (mounted) ref.read(editProfileLoadingProvider.notifier).state = false;
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFE11D48) : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _openPhoneModal() {
    showEditProfileFieldModal(
      context,
      title: 'Phone Number',
      initialValue: _phone,
      hintText: 'Enter mobile number',
      keyboardType: TextInputType.phone,
      onSave: (val) => _setField('phone', val),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.read(authRepositoryProvider).isLoggedIn;
    final initials = _name.isNotEmpty
        ? _name.substring(0, 1).toUpperCase()
        : (_username.isNotEmpty ? _username.substring(0, 1).toUpperCase() : 'U');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF9),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: const Color(0xFFF8FAF9),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Edit Profile',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          actions: [
            if (isLoggedIn)
              TextButton(
                onPressed: _isLoading ? null : _saveAllChanges,
                child: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(
                        'Save',
                        style: GoogleFonts.outfit(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: !isLoggedIn
            ? const ProfileSignInPrompt(
                message: 'You need to be signed in to edit your profile details.',
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      children: [
                        EditProfileAvatarSection(
                          selectedAvatarImage: _selectedAvatarImage,
                          avatarUrl: _avatarUrl,
                          initials: initials,
                          onPickAvatar: _pickAvatar,
                        ),
                        const SizedBox(height: 20),
                        const EditProfileSectionTitle(title: 'BASIC DETAILS'),
                        const SizedBox(height: 6),
                        EditProfileCard(
                          children: [
                            EditProfileRowTile(
                              icon: Icons.person_outline_rounded,
                              label: 'Full Name',
                              value: _name,
                              onTap: () => showEditProfileFieldModal(
                                context,
                                title: 'Full Name',
                                initialValue: _name,
                                hintText: 'Enter your full name',
                                onSave: (val) => _setField('name', val),
                              ),
                            ),
                            const EditProfileDivider(),
                            EditProfileRowTile(
                              icon: Icons.alternate_email_rounded,
                              label: 'Username',
                              value: _username,
                              badge: const EditProfileStatusBadge(label: 'Available'),
                              helperText:
                                  'Username can only contain letters, numbers and dots.',
                              onTap: () => showEditProfileFieldModal(
                                context,
                                title: 'Username',
                                initialValue: _username,
                                hintText: 'Enter username',
                                prefixText: '@',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9_.]'),
                                  ),
                                  LengthLimitingTextInputFormatter(30),
                                ],
                                onSave: (val) => _setField('username', val),
                              ),
                            ),
                            const EditProfileDivider(),
                            EditProfileRowTile(
                              icon: Icons.face_rounded,
                              label: 'Gender',
                              value: _gender,
                              onTap: () => showGenderSelectionModal(
                                context,
                                currentGender: _gender,
                                onSelected: (opt) => _setField('gender', opt),
                              ),
                            ),
                            const EditProfileDivider(),
                            EditProfileRowTile(
                              icon: Icons.visibility_off_outlined,
                              label: 'Prefer not to say',
                              value: _genderPreference,
                              valueColor: const Color(0xFF64748B),
                              onTap: () => showEditProfileFieldModal(
                                context,
                                title: 'Gender Preference',
                                initialValue: _genderPreference == 'Not selected'
                                    ? ''
                                    : _genderPreference,
                                hintText: 'e.g. Custom preference',
                                onSave: (val) => _setField('genderPreference', val),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const EditProfileSectionTitle(title: 'CONTACT INFORMATION'),
                        const SizedBox(height: 6),
                        EditProfileCard(
                          children: [
                            EditProfileRowTile(
                              icon: Icons.mail_outline_rounded,
                              label: 'Email Address',
                              value: _email,
                              badge: const EditProfileStatusBadge(label: 'Verified'),
                              onTap: () => _showToast(
                                'Email address is verified & secured.',
                              ),
                            ),
                            const EditProfileDivider(),
                            EditProfileRowTile(
                              icon: Icons.phone_outlined,
                              label: 'Phone Number',
                              value: _phone.isNotEmpty ? _phone : 'Not added yet',
                              valueColor: _phone.isNotEmpty
                                  ? AppColors.textPrimary
                                  : const Color(0xFF64748B),
                              trailingActionText: _phone.isEmpty ? 'Add' : null,
                              onTap: _openPhoneModal,
                            ),
                            const SizedBox(height: 10),
                            EditProfilePhoneSecurityBanner(onTap: _openPhoneModal),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const EditProfileSectionTitle(title: 'ACCOUNT SECURITY'),
                        const SizedBox(height: 6),
                        EditProfileCard(
                          children: [
                            EditProfileRowTile(
                              icon: Icons.lock_outline_rounded,
                              label: 'Password',
                              value: '••••••••',
                              onTap: () => _showToast(
                                'Password reset link can be sent to your email.',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    color: const Color(0xFFF8FAF9),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveAllChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'Save Changes',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
