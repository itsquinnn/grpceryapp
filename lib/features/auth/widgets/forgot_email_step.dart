import 'package:flutter/material.dart';
import 'package:app/features/auth/widgets/envelopeFrontPainter.dart';

/// Step 1 of Forgot Password flow: enter email address and request OTP.
class ForgotEmailStep extends StatelessWidget {
  final double scale;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onSendOtp;
  final VoidCallback onBackToLogin;

  const ForgotEmailStep({
    super.key,
    required this.scale,
    required this.emailController,
    required this.isLoading,
    required this.onSendOtp,
    required this.onBackToLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ForgotEnvelopeGraphic(scale: scale * 0.85),
        SizedBox(height: 16 * scale),
        Text(
          'Reset your password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24 * scale,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        SizedBox(height: 8 * scale),
        Text(
          'Enter your email address and we\'ll send you a\none-time password (OTP) to reset your password.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14 * scale,
            height: 1.5,
          ),
        ),
        SizedBox(height: 24 * scale),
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
          padding: EdgeInsets.symmetric(
            horizontal: 16 * scale,
            vertical: 8 * scale,
          ),
          child: Row(
            children: [
              Icon(
                Icons.mail_outline,
                color: const Color(0xFF1E523A),
                size: 24 * scale,
              ),
              SizedBox(width: 16 * scale),
              Expanded(
                child: TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    labelStyle: TextStyle(
                      fontSize: 14 * scale,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                    floatingLabelStyle: TextStyle(
                      fontSize: 14 * scale,
                      color: const Color(0xFF1E523A),
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4 * scale),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter your email'
                      : null,
                ),
              ),
              SizedBox(width: 8 * scale),
              Icon(
                Icons.mark_email_read_outlined,
                color: const Color(0xFF7CA690).withValues(alpha: 0.7),
                size: 24 * scale,
              ),
            ],
          ),
        ),
        SizedBox(height: 16 * scale),
        ElevatedButton(
          onPressed: isLoading ? null : onSendOtp,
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
                      'Send OTP',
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
        SizedBox(height: 16 * scale),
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
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12 * scale,
                      height: 1.5,
                      fontFamily: 'Inter',
                    ),
                    children: const [
                      TextSpan(
                        text:
                            "We'll never share your email with anyone.\nYour account is ",
                      ),
                      TextSpan(
                        text: "100% secure",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextSpan(text: "."),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 32 * scale),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              child: Text(
                'Remembered?',
                style: TextStyle(color: Colors.grey, fontSize: 13 * scale),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey.shade300)),
          ],
        ),
        SizedBox(height: 8 * scale),
        Center(
          child: TextButton(
            onPressed: onBackToLogin,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * scale,
                vertical: 8 * scale,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Back to Login',
                  style: TextStyle(
                    color: const Color(0xFF1E523A),
                    fontWeight: FontWeight.bold,
                    fontSize: 15 * scale,
                  ),
                ),
                SizedBox(width: 6 * scale),
                Icon(
                  Icons.arrow_forward,
                  color: const Color(0xFF1E523A),
                  size: 18 * scale,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Decorative lock-and-envelope illustration shown on Step 1 of Forgot Password.
class ForgotEnvelopeGraphic extends StatelessWidget {
  final double scale;

  const ForgotEnvelopeGraphic({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220 * scale,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180 * scale,
            height: 180 * scale,
            decoration: const BoxDecoration(
              color: Color(0xFFEDF5F1),
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            top: 40 * scale,
            left: 50 * scale,
            child: Container(
              width: 6 * scale,
              height: 6 * scale,
              decoration: const BoxDecoration(
                color: Color(0xFFCBE0D5),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 40 * scale,
            right: 50 * scale,
            child: Container(
              width: 8 * scale,
              height: 8 * scale,
              decoration: const BoxDecoration(
                color: Color(0xFFCBE0D5),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 30 * scale,
            child: Container(
              width: 120 * scale,
              height: 80 * scale,
              decoration: BoxDecoration(
                color: const Color(0xFF1E523A),
                borderRadius: BorderRadius.circular(8 * scale),
              ),
            ),
          ),
          Positioned(
            top: 50 * scale,
            child: Container(
              width: 70 * scale,
              height: 90 * scale,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8 * scale),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10 * scale,
                    spreadRadius: 2 * scale,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.lock,
                  color: const Color(0xFF1E523A),
                  size: 36 * scale,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30 * scale,
            child: CustomPaint(
              size: Size(120 * scale, 50 * scale),
              painter: EnvelopeFrontPainter(),
            ),
          ),
          Positioned(
            top: 20 * scale,
            right: 60 * scale,
            child: Transform.rotate(
              angle: -0.2,
              child: Icon(
                Icons.send,
                color: const Color(0xFF7CA690),
                size: 32 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
