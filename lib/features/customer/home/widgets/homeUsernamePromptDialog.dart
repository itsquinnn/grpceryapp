import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';

void showHomeUsernamePromptDialog(
  BuildContext context,
  WidgetRef ref, {
  required String initialUsername,
}) {
  final controller = TextEditingController(
    text: initialUsername.startsWith('user_') ? '' : initialUsername,
  );
  bool isSubmitting = false;
  String? errorMessage;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          content: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => Navigator.pop(dialogCtx),
                  child: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.alternate_email_rounded, color: Color(0xFF2E8B57), size: 28),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Choose Your Username',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pick a unique username to represent your profile on your community account.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 12.5,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: errorMessage != null ? Colors.red : AppColors.border,
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                        LengthLimitingTextInputFormatter(30),
                      ],
                      style: GoogleFonts.outfit(fontSize: 14.5, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        prefixText: '@ ',
                        prefixStyle: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2E8B57),
                        ),
                        hintText: 'your_username',
                        hintStyle: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      style: GoogleFonts.outfit(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final raw = controller.text.trim().toLowerCase();
                              if (raw.length < 3) {
                                setDialogState(
                                  () => errorMessage = 'Username must be at least 3 characters',
                                );
                                return;
                              }
                              setDialogState(() {
                                isSubmitting = true;
                                errorMessage = null;
                              });
                              try {
                                final messenger = ScaffoldMessenger.of(context);
                                final authRepo = ref.read(authRepositoryProvider);
                                final success = await ref.read(userRepositoryProvider).updateProfile(
                                      authRepo.authHeaders,
                                      {'username': raw},
                                    );
                                if (success) {
                                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Username set to @$raw!'),
                                      backgroundColor: const Color(0xFF2E8B57),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                } else {
                                  setDialogState(
                                    () => errorMessage = 'Username is already taken or invalid.',
                                  );
                                }
                              } catch (_) {
                                setDialogState(() => errorMessage = 'Failed to update username.');
                              } finally {
                                setDialogState(() => isSubmitting = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E8B57),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'Save & Continue',
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
