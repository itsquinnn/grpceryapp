import 'package:flutter/material.dart';

/// Step 3 of Forgot Password flow: create & confirm new password with live strength checks.
class ForgotPasswordStep extends StatelessWidget {
  final double scale;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isLoading;
  final bool resetSuccess;
  final VoidCallback onToggleObscurePassword;
  final VoidCallback onToggleObscureConfirmPassword;
  final VoidCallback onFieldChanged;
  final VoidCallback onResetPassword;
  final VoidCallback onBackToLogin;

  const ForgotPasswordStep({
    super.key,
    required this.scale,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.isLoading,
    required this.resetSuccess,
    required this.onToggleObscurePassword,
    required this.onToggleObscureConfirmPassword,
    required this.onFieldChanged,
    required this.onResetPassword,
    required this.onBackToLogin,
  });

  @override
  Widget build(BuildContext context) {
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    final has8Chars = password.length >= 8;
    final hasUpperLower = RegExp(r'(?=.*[a-z])(?=.*[A-Z])').hasMatch(password);
    final hasNumberSpecial =
        RegExp(r'(?=.*\d)(?=.*[\W_])').hasMatch(password);
    final passwordsMatch = password.isNotEmpty && password == confirmPassword;

    int strength = 0;
    if (password.isNotEmpty) strength++;
    if (has8Chars) strength++;
    if (hasUpperLower) strength++;
    if (hasNumberSpecial) strength++;

    String strengthText = '';
    Color strengthColor = Colors.grey;
    if (strength == 0) {
      strengthText = '';
    } else if (strength < 2) {
      strengthText = 'Weak';
      strengthColor = Colors.red;
    } else if (strength < 4) {
      strengthText = 'Fair';
      strengthColor = Colors.orange;
    } else {
      strengthText = 'Strong';
      strengthColor = const Color(0xFF1E523A);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 16 * scale),
        Center(
          child: Container(
            width: 72 * scale,
            height: 72 * scale,
            decoration: const BoxDecoration(
              color: Color(0xFFEDF5F1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.lock_outline,
                color: const Color(0xFF1E523A),
                size: 32 * scale,
              ),
            ),
          ),
        ),
        SizedBox(height: 16 * scale),
        Text(
          'Create new password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24 * scale,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        SizedBox(height: 12 * scale),
        Text(
          'Your new password must be different from\npreviously used passwords.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14 * scale,
            height: 1.5,
          ),
        ),
        SizedBox(height: 32 * scale),

        // Combined Password Card + Completion Badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16 * scale),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 20 * scale,
                    spreadRadius: 2 * scale,
                    offset: Offset(0, 4 * scale),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  _buildPasswordInputRow(
                    label: 'New Password',
                    controller: passwordController,
                    obscureText: obscurePassword,
                    onToggleObscure: onToggleObscurePassword,
                  ),
                  // Divider & Strength Meter
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: List.generate(5, (index) {
                              return Expanded(
                                child: Container(
                                  height: 3 * scale,
                                  margin: EdgeInsets.only(right: 4 * scale),
                                  decoration: BoxDecoration(
                                    color: index < (strength / 4 * 5).ceil()
                                        ? strengthColor
                                        : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(
                                      2 * scale,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        SizedBox(width: 8 * scale),
                        Text(
                          strengthText,
                          style: TextStyle(
                            color: strengthColor,
                            fontSize: 11 * scale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8 * scale),
                  _buildPasswordInputRow(
                    label: 'Confirm New Password',
                    controller: confirmPasswordController,
                    obscureText: obscureConfirmPassword,
                    onToggleObscure: onToggleObscureConfirmPassword,
                  ),
                ],
              ),
            ),
            if (passwordsMatch &&
                has8Chars &&
                hasUpperLower &&
                hasNumberSpecial)
              Positioned(
                bottom: -10 * scale,
                right: 16 * scale,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E523A),
                    shape: BoxShape.circle,
                  ),
                  padding: EdgeInsets.all(4 * scale),
                  child: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16 * scale,
                  ),
                ),
              ),
          ],
        ),

        SizedBox(height: 24 * scale),

        // Password Requirements Checklist
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8 * scale),
          child: Column(
            children: [
              _buildCheckItem('At least 8 characters', has8Chars),
              _buildCheckItem(
                'Include uppercase and lowercase letters',
                hasUpperLower,
              ),
              _buildCheckItem(
                'Include numbers and special characters',
                hasNumberSpecial,
              ),
              _buildCheckItem('Passwords match', passwordsMatch),
            ],
          ),
        ),

        SizedBox(height: 32 * scale),

        ElevatedButton(
          onPressed: isLoading || resetSuccess ? null : onResetPassword,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E523A),
            padding: EdgeInsets.symmetric(vertical: 18 * scale),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16 * scale),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? SizedBox(
                  height: 20 * scale,
                  width: 20 * scale,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Reset Password',
                      style: TextStyle(
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 20 * scale,
                    ),
                  ],
                ),
        ),
        SizedBox(height: 24 * scale),

        if (resetSuccess) ...[
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * scale,
              vertical: 16 * scale,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F8),
              borderRadius: BorderRadius.circular(12 * scale),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: const Color(0xFF7CA690),
                  size: 28 * scale,
                ),
                SizedBox(width: 16 * scale),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Password reset successful!',
                        style: TextStyle(
                          color: const Color(0xFF1A1A1A),
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4 * scale),
                      Text(
                        'You can now login with your new password.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12 * scale,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24 * scale),
        ],

        Center(
          child: TextButton(
            onPressed: onBackToLogin,
            child: Text(
              'Back to Login',
              style: TextStyle(
                color: const Color(0xFF1E523A),
                fontWeight: FontWeight.bold,
                fontSize: 15 * scale,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordInputRow({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleObscure,
  }) {
    return Padding(
      padding: EdgeInsets.all(12 * scale),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48 * scale,
            height: 48 * scale,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F8),
              borderRadius: BorderRadius.circular(12 * scale),
            ),
            child: Icon(
              Icons.lock_outline,
              color: const Color(0xFF7CA690),
              size: 20 * scale,
            ),
          ),
          SizedBox(width: 16 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11 * scale,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextFormField(
                  controller: controller,
                  obscureText: obscureText,
                  enabled: !resetSuccess,
                  style: TextStyle(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => onFieldChanged(),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              obscureText
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: Colors.grey,
              size: 20 * scale,
            ),
            onPressed: onToggleObscure,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text, bool isMet) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8 * scale),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.check_circle_outline,
            color: isMet ? const Color(0xFF1E523A) : Colors.grey.shade400,
            size: 20 * scale,
          ),
          SizedBox(width: 8 * scale),
          Text(
            text,
            style: TextStyle(
              color: isMet ? Colors.black87 : Colors.grey.shade600,
              fontSize: 13 * scale,
            ),
          ),
        ],
      ),
    );
  }
}
