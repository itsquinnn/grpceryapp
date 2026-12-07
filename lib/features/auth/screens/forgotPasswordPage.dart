import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/features/auth/providers/authProviders.dart';
import 'package:app/features/auth/providers/authViewState.dart';
import 'package:app/features/auth/widgets/forgot_email_step.dart';
import 'package:app/features/auth/widgets/forgot_otp_step.dart';
import 'package:app/features/auth/widgets/forgot_password_step.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Timer? _timer;

  void _startTimer() {
    ref.read(forgotPasswordProvider.notifier).setResendTimer(45);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (ref.read(forgotPasswordProvider).resendTimer > 0) {
        ref.read(forgotPasswordProvider.notifier).decrementResendTimer();
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {Color backgroundColor = Colors.red}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Future<void> _sendOtp() async {
    if (_emailController.text.isEmpty || !_emailController.text.contains('@')) {
      _showSnack('Please enter a valid email address');
      return;
    }

    ref.read(forgotPasswordProvider.notifier).setLoading(true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetOTP(
            _emailController.text.trim(),
          );
      if (!mounted) return;
      ref.read(forgotPasswordProvider.notifier).setOtpSent(true);
      _startTimer();
      _showSnack('OTP sent to your email', backgroundColor: Colors.green);
    } catch (e) {
      _showSnack('Failed to send OTP: $e');
    } finally {
      if (mounted) ref.read(forgotPasswordProvider.notifier).setLoading(false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length != 6) {
      _showSnack('Please enter the 6-digit OTP');
      return;
    }
    ref.read(forgotPasswordProvider.notifier).setLoading(true);
    try {
      final isValid = await ref.read(authRepositoryProvider).checkOTPIsValid(
            _emailController.text.trim(),
            _otpController.text.trim(),
          );
      if (!mounted) return;
      if (isValid) {
        ref.read(forgotPasswordProvider.notifier).setOtpVerified(true);
      } else {
        _showSnack('Invalid OTP');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) ref.read(forgotPasswordProvider.notifier).setLoading(false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnack('Passwords do not match');
      return;
    }

    ref.read(forgotPasswordProvider.notifier).setLoading(true);
    try {
      final success =
          await ref.read(authRepositoryProvider).verifyOTPAndUpdatePassword(
                _emailController.text.trim(),
                _otpController.text.trim(),
                _passwordController.text,
              );
      if (!mounted) return;
      if (success) {
        ref.read(forgotPasswordProvider.notifier).setResetSuccess(true);
      } else {
        _showSnack('Invalid OTP or password update failed.');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) ref.read(forgotPasswordProvider.notifier).setLoading(false);
    }
  }

  void _backToLogin() =>
      ref.read(authViewStateProvider).switchView(AuthViewMode.login);

  @override
  Widget build(BuildContext context) {
    final fpState = ref.watch(forgotPasswordProvider);
    final fpNotifier = ref.read(forgotPasswordProvider.notifier);
    final double sw = MediaQuery.sizeOf(context).width;
    final double scale = (sw / 375.0).clamp(0.85, 1.25);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: const Color(0xFF1A1A1A),
            size: 24 * scale,
          ),
          onPressed: _backToLogin,
        ),
        title: Text(
          'Forgot Password',
          style: TextStyle(
            color: const Color(0xFF1A1A1A),
            fontSize: 18 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.0 * scale,
                  vertical: 16.0 * scale,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.0, 0.05),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: !fpState.otpSent
                            ? Container(
                                key: const ValueKey('email'),
                                child: ForgotEmailStep(
                                  scale: scale,
                                  emailController: _emailController,
                                  isLoading: fpState.isLoading,
                                  onSendOtp: _sendOtp,
                                  onBackToLogin: _backToLogin,
                                ),
                              )
                            : !fpState.otpVerified
                                ? Container(
                                    key: const ValueKey('otp'),
                                    child: ForgotOtpStep(
                                      scale: scale,
                                      email: _emailController.text,
                                      otpController: _otpController,
                                      resendTimer: fpState.resendTimer,
                                      isLoading: fpState.isLoading,
                                      onOtpChanged: fpNotifier.triggerRebuild,
                                      onResendOtp: _sendOtp,
                                      onVerifyOtp: _verifyOtp,
                                    ),
                                  )
                                : Container(
                                    key: const ValueKey('password'),
                                    child: ForgotPasswordStep(
                                      scale: scale,
                                      passwordController: _passwordController,
                                      confirmPasswordController:
                                          _confirmPasswordController,
                                      obscurePassword: fpState.obscurePassword,
                                      obscureConfirmPassword:
                                          fpState.obscureConfirmPassword,
                                      isLoading: fpState.isLoading,
                                      resetSuccess: fpState.resetSuccess,
                                      onToggleObscurePassword:
                                          fpNotifier.toggleObscurePassword,
                                      onToggleObscureConfirmPassword: fpNotifier
                                          .toggleObscureConfirmPassword,
                                      onFieldChanged: fpNotifier.triggerRebuild,
                                      onResetPassword: _resetPassword,
                                      onBackToLogin: _backToLogin,
                                    ),
                                  ),
                      ),
                    ],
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
