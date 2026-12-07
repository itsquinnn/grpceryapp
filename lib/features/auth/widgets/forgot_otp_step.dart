import 'package:flutter/material.dart';

/// Step 2 of Forgot Password flow: enter 6-digit OTP sent to email.
class ForgotOtpStep extends StatelessWidget {
  final double scale;
  final String email;
  final TextEditingController otpController;
  final int resendTimer;
  final bool isLoading;
  final VoidCallback onOtpChanged;
  final VoidCallback onResendOtp;
  final VoidCallback onVerifyOtp;

  const ForgotOtpStep({
    super.key,
    required this.scale,
    required this.email,
    required this.otpController,
    required this.resendTimer,
    required this.isLoading,
    required this.onOtpChanged,
    required this.onResendOtp,
    required this.onVerifyOtp,
  });

  @override
  Widget build(BuildContext context) {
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
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Icon(
                    Icons.mail_outline,
                    color: const Color(0xFF1E523A),
                    size: 36 * scale,
                  ),
                  Container(
                    padding: EdgeInsets.all(2 * scale),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: const Color(0xFF7CA690),
                      size: 14 * scale,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 24 * scale),
        Text(
          'Verify your email',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24 * scale,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        SizedBox(height: 12 * scale),
        Text(
          'We\'ve sent a 6-digit OTP to',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14 * scale,
            height: 1.5,
          ),
        ),
        Text(
          email,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF1E523A),
            fontSize: 14 * scale,
            fontWeight: FontWeight.bold,
            height: 1.5,
          ),
        ),
        SizedBox(height: 48 * scale),
        // 6-box OTP Input
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                final text = otpController.text;
                final isFocused =
                    text.length == index || (text.length == 6 && index == 5);
                final char = index < text.length ? text[index] : '';
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 45 * scale,
                  height: 55 * scale,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10 * scale),
                    border: Border.all(
                      color: isFocused
                          ? const Color(0xFF1E523A)
                          : Colors.grey.shade300,
                      width: isFocused ? 2 : 1,
                    ),
                    boxShadow: [
                      if (isFocused)
                        BoxShadow(
                          color: const Color(0xFF1E523A).withValues(alpha: 0.1),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    char,
                    style: TextStyle(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                );
              }),
            ),
            // Invisible overlay for natural keyboard handling
            TextFormField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              cursorColor: Colors.transparent,
              style: const TextStyle(color: Colors.transparent, fontSize: 24),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
                fillColor: Colors.transparent,
              ),
              onChanged: (_) => onOtpChanged(),
            ),
          ],
        ),
        SizedBox(height: 48 * scale),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Didn\'t receive the code? ',
              style: TextStyle(color: Colors.grey, fontSize: 14 * scale),
            ),
            GestureDetector(
              onTap: resendTimer == 0 ? onResendOtp : null,
              child: Text(
                'Resend OTP ${resendTimer > 0 ? ' (00:${resendTimer.toString().padLeft(2, '0')})' : ''}',
                style: TextStyle(
                  color: resendTimer == 0
                      ? const Color(0xFF1E523A)
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 14 * scale,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24 * scale),
        ElevatedButton(
          onPressed: isLoading ? null : onVerifyOtp,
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
              : Text(
                  'Verify OTP',
                  style: TextStyle(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
        SizedBox(height: 32 * scale),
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
                Icons.verified_user_outlined,
                color: const Color(0xFF7CA690),
                size: 28 * scale,
              ),
              SizedBox(width: 16 * scale),
              Expanded(
                child: Text(
                  'OTP is valid for 10 minutes.\nDo not share it with anyone.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 12 * scale,
                    height: 1.5,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
