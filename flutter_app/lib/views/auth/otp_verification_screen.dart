import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';
import 'reset_password_screen.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String email;
  final bool isRegistration;
  const OTPVerificationScreen(
      {super.key, required this.email, this.isRegistration = false});

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtrl = TextEditingController();
  bool _isVerified = false;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(
        backgroundColor: LinkUpColors.bg,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: LinkUpColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                if (!_isVerified) ...[
                  _buildHeader(),
                  const SizedBox(height: 40),
                  _buildOTPField(),
                  const SizedBox(height: 24),
                  _buildVerifyButton(),
                  const SizedBox(height: 32),
                  _buildResendSection(),
                ] else ...[
                  _buildSuccessContent(),
                  const SizedBox(height: 40),
                  _buildContinueButton(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              LinkUpColors.logoGradient.createShader(bounds),
          child: const Text(
            'Verify Email',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'We sent a 6-digit verification code to\n${widget.email}',
          style: TextStyle(
            color: LinkUpColors.textSecondary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildOTPField() {
    return Consumer<AuthController>(
      builder: (_, auth, __) => Column(
        children: [
          TextFormField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: LinkUpColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 8,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter the verification code';
              }
              if (value.length != 6) {
                return 'Please enter a 6-digit code';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: '000000',
              hintStyle: TextStyle(
                color: LinkUpColors.textTertiary.withOpacity(0.5),
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: 8,
              ),
              filled: true,
              fillColor: LinkUpColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: LinkUpColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: LinkUpColors.error, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: LinkUpColors.error, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
          ),
          if (auth.error != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LinkUpColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LinkUpColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: LinkUpColors.error, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.error!,
                      style: const TextStyle(
                          color: LinkUpColors.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerifyButton() {
    return Consumer<AuthController>(
      builder: (_, auth, __) => GestureDetector(
        onTap: auth.isLoading ? null : _handleVerifyOTP,
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: auth.isLoading
                ? null
                : const LinearGradient(
                    colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                  ),
            color: auth.isLoading
                ? LinkUpColors.textTertiary.withOpacity(0.3)
                : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: auth.isLoading
                ? []
                : [
                    BoxShadow(
                      color: LinkUpColors.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: auth.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Verify Email',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResendSection() {
    return Column(
      children: [
        Text(
          "Didn't receive the code?",
          style: TextStyle(
            color: LinkUpColors.textTertiary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Consumer<AuthController>(
          builder: (_, auth, __) => TextButton(
            onPressed: auth.isLoading ? null : _handleResendOTP,
            child: auth.isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: LinkUpColors.primary,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Resend Code',
                    style: TextStyle(
                      color: LinkUpColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessContent() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [LinkUpColors.primary, LinkUpColors.gradientB],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback: (bounds) =>
              LinkUpColors.logoGradient.createShader(bounds),
          child: Text(
            widget.isRegistration ? 'Email Verified!' : 'Code Verified!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.isRegistration
              ? 'Your email has been verified successfully.\nYou can now login to your account.'
              : 'Email verified successfully.\nYou can now reset your password.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: LinkUpColors.textSecondary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    return GestureDetector(
      onTap: () {
        if (widget.isRegistration) {
          // For registration, navigate back to login screen
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/auth',
            (route) => false,
          );
        } else {
          // For password reset, navigate to reset password screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ResetPasswordScreen(
                email: widget.email,
                otp: _otpCtrl.text.trim(),
              ),
            ),
          );
        }
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [LinkUpColors.primary, LinkUpColors.gradientB],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: LinkUpColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            widget.isRegistration ? 'Go to Login' : 'Continue',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleVerifyOTP() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final success = await auth.verifyOTP(widget.email, _otpCtrl.text.trim());

    if (success) {
      setState(() {
        _isVerified = true;
      });
    }
  }

  Future<void> _handleResendOTP() async {
    final auth = context.read<AuthController>();
    await auth.sendOTP(widget.email);
  }
}
