import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/features/auth/providers/authProviders.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/favorites/providers/favoritesState.dart';

/// Shows the 2-step OTP verification modal dialog shared by Login and Signup flows.
Future<void> showAuthOtpDialog(
  BuildContext context,
  WidgetRef parentRef, {
  required String email,
  required Future<bool> Function(WidgetRef dialogRef, String otp) onVerify,
  bool prefillAdminOtp = false,
  String invalidOtpMessage = 'Invalid OTP',
}) {
  final inputLower = email.trim().toLowerCase();
  final isAdmin = prefillAdminOtp &&
      (inputLower == 'cherry' ||
          inputLower == 'cherry@1217' ||
          inputLower == 'cherry@1217.com' ||
          inputLower == 'admin@dovan.com' ||
          inputLower == 'dovan@123' ||
          inputLower == 'dovan@123.com');

  parentRef.read(authOtpDialogProvider.notifier).reset();

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AuthOtpDialog(
      email: email,
      isAdmin: isAdmin,
      invalidOtpMessage: invalidOtpMessage,
      onVerify: onVerify,
    ),
  );
}

class _AuthOtpDialog extends ConsumerStatefulWidget {
  final String email;
  final bool isAdmin;
  final String invalidOtpMessage;
  final Future<bool> Function(WidgetRef dialogRef, String otp) onVerify;

  const _AuthOtpDialog({
    required this.email,
    required this.isAdmin,
    required this.invalidOtpMessage,
    required this.onVerify,
  });

  @override
  ConsumerState<_AuthOtpDialog> createState() => _AuthOtpDialogState();
}

class _AuthOtpDialogState extends ConsumerState<_AuthOtpDialog> {
  late final TextEditingController _otpController;

  @override
  void initState() {
    super.initState();
    _otpController = TextEditingController(text: widget.isAdmin ? '123456' : '');
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _resendOtp() async {
    final notifier = ref.read(authOtpDialogProvider.notifier);
    notifier.setResending(true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).resendOTP(widget.email);
      notifier.setError('OTP resent successfully!');
    } catch (_) {
      notifier.setError('Failed to resend OTP.');
    } finally {
      notifier.setResending(false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length < 6) return;
    final notifier = ref.read(authOtpDialogProvider.notifier);
    notifier.setLoading(true);
    try {
      final success = await widget.onVerify(ref, _otpController.text);
      if (success) {
        ref.read(cartStateProvider).fetchCartItems();
        ref.read(favoritesStateProvider).fetchFavorites();
        notifier.setStep(2);
      } else {
        notifier.setError(widget.invalidOtpMessage);
      }
    } finally {
      notifier.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogState = ref.watch(authOtpDialogProvider);
    final dialogNotifier = ref.read(authOtpDialogProvider.notifier);
    final step = dialogState.step;
    final isDialogLoading = dialogState.isDialogLoading;
    final isResending = dialogState.isResending;
    final inlineErrorMessage = dialogState.inlineErrorMessage;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        step == 1 ? 'Verify OTP' : 'Success!',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D2D2D),
        ),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step == 1) ...[
                Text(
                  widget.isAdmin
                      ? 'Admin Master OTP (123456) prefilled for instant access.'
                      : 'We sent a 6-digit OTP to your email.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.isAdmin ? AppColors.success : Colors.grey,
                    fontSize: 14,
                    fontWeight:
                        widget.isAdmin ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  onChanged: (_) {
                    if (inlineErrorMessage != null) {
                      dialogNotifier.setError(null);
                    }
                  },
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    counterText: '',
                    hintText: '000000',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF42A769),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                if (inlineErrorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    inlineErrorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: isResending || isDialogLoading ? null : _resendOtp,
                  child: isResending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Resend OTP',
                          style: TextStyle(
                            color: Color(0xFF42A769),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ] else if (step == 2) ...[
                const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF42A769),
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Successfully verified and logged in!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (step != 2)
          TextButton(
            onPressed: isDialogLoading ? null : () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
        if (step == 1)
          ElevatedButton(
            onPressed: isDialogLoading ? null : _verifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF42A769),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isDialogLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Verify', style: TextStyle(color: Colors.white)),
          )
        else if (step == 2)
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to dashboard
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF42A769),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Continue to Dashboard',
              style: TextStyle(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
