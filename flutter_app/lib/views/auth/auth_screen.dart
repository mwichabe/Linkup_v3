import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';
import 'forgot_password_screen.dart';
import 'otp_verification_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            _Logo(),
            const SizedBox(height: 32),
            TabBar(
              controller: _tab,
              indicatorColor: LinkUpColors.primary,
              indicatorWeight: 2,
              labelColor: LinkUpColors.textPrimary,
              unselectedLabelColor: LinkUpColors.textTertiary,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              tabs: const [Tab(text: 'Log In'), Tab(text: 'Sign Up')],
            ),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _LoginForm(onSwitchToRegister: () => _tab.animateTo(1)),
                  _RegisterForm(onSwitchToLogin: () => _tab.animateTo(0)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
          child: const Text(
            'LinkUp',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Connect · Share · Inspire',
          style: TextStyle(
            color: LinkUpColors.textTertiary,
            fontSize: 13,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _LoginForm extends StatefulWidget {
  final VoidCallback onSwitchToRegister;
  const _LoginForm({required this.onSwitchToRegister});
  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _handleAppleLogin() {
    // TODO: Implement Apple Sign In
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Apple Sign In coming soon!')),
    );
  }

  void _handleGoogleLogin() async {
    final auth = context.read<AuthController>();
    final success = await auth.signInWithGoogle();

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/home',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (_, auth, __) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _Field(
                controller: _emailCtrl,
                hint: 'Username, email or phone',
                icon: Icons.person_outline,
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  if (v.contains('@') &&
                      !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(v)) {
                    return 'Invalid email format';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _passCtrl,
                hint: 'Password',
                icon: Icons.lock_outline,
                obscure: _obscure,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: LinkUpColors.textTertiary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  if (v.length < 8)
                    return 'Password must be at least 8 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) =>
                        setState(() => _rememberMe = value ?? false),
                    activeColor: LinkUpColors.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const Text(
                    'Remember me',
                    style: TextStyle(
                      color: LinkUpColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text('Forgot password?',
                        style: TextStyle(
                            color: LinkUpColors.primary, fontSize: 13)),
                  ),
                ],
              ),
              if (auth.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LinkUpColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: LinkUpColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: LinkUpColors.error, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(auth.error!,
                              style: const TextStyle(
                                  color: LinkUpColors.error, fontSize: 13))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _GradientButton(
                label: auth.isLoading ? 'Logging in...' : 'Log In',
                isLoading: auth.isLoading,
                onTap: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final success =
                      await auth.login(_emailCtrl.text.trim(), _passCtrl.text);

                  if (success) {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (route) => false,
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              const _OrDivider(),
              const SizedBox(height: 20),
              _SocialLogin(
                onAppleLogin: _handleAppleLogin,
                onGoogleLogin: _handleGoogleLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  final VoidCallback onSwitchToLogin;
  const _RegisterForm({required this.onSwitchToLogin});
  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _handleAppleLogin() {
    // TODO: Implement Apple Sign In
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Apple Sign In coming soon!')),
    );
  }

  void _handleGoogleLogin() async {
    final auth = context.read<AuthController>();
    final success = await auth.signInWithGoogle();

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/home',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (_, auth, __) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _Field(
                controller: _nameCtrl,
                hint: 'Full name',
                icon: Icons.badge_outlined,
                validator: (v) => v!.length < 2 ? 'Name too short' : null,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _userCtrl,
                hint: 'Username',
                icon: Icons.alternate_email,
                validator: (v) => v!.length < 3
                    ? 'Min 3 characters'
                    : !RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(v)
                        ? 'Letters, numbers, . and _ only'
                        : null,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _emailCtrl,
                hint: 'Email address',
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
                validator: (v) => !v!.contains('@') ? 'Invalid email' : null,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _passCtrl,
                hint: 'Password (8+ characters)',
                icon: Icons.lock_outline,
                obscure: _obscure,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: LinkUpColors.textTertiary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) => v!.length < 8 ? 'Min 8 characters' : null,
              ),
              const SizedBox(height: 20),
              if (auth.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LinkUpColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(auth.error!,
                      style: const TextStyle(
                          color: LinkUpColors.error, fontSize: 13)),
                ),
                const SizedBox(height: 12),
              ],
              _GradientButton(
                label:
                    auth.isLoading ? 'Creating account...' : 'Create Account',
                isLoading: auth.isLoading,
                onTap: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final success = await auth.register(
                    _userCtrl.text.trim(),
                    _emailCtrl.text.trim(),
                    _passCtrl.text,
                    _nameCtrl.text.trim(),
                  );

                  if (success) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => OTPVerificationScreen(
                          email: _emailCtrl.text.trim(),
                          isRegistration: true,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              const _OrDivider(),
              const SizedBox(height: 20),
              _SocialLogin(
                onAppleLogin: _handleAppleLogin,
                onGoogleLogin: _handleGoogleLogin,
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  text: 'By signing up, you agree to our ',
                  style: const TextStyle(
                      color: LinkUpColors.textTertiary, fontSize: 12),
                  children: [
                    TextSpan(
                      text: 'Terms of Service',
                      style: const TextStyle(color: LinkUpColors.primary),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(color: LinkUpColors.primary),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboard,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      style: const TextStyle(color: LinkUpColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: LinkUpColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LinkUpColors.primary, width: 1.5),
        ),
        prefixIcon: Icon(icon, color: LinkUpColors.textTertiary, size: 20),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  const _GradientButton({
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 50,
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
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: LinkUpColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('or',
              style: TextStyle(color: LinkUpColors.textTertiary, fontSize: 13)),
        ),
        Expanded(child: Divider(color: LinkUpColors.divider)),
      ],
    );
  }
}

class _SocialLogin extends StatelessWidget {
  final VoidCallback? onAppleLogin;
  final VoidCallback? onGoogleLogin;
  const _SocialLogin({
    this.onAppleLogin,
    this.onGoogleLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialBtn(
            icon: Image.asset('assets/images/icons/apple.png',
                width: 20, height: 20),
            label: 'Apple',
            onTap: onAppleLogin),
        const SizedBox(width: 16),
        _SocialBtn(
            icon: Image.asset('assets/images/icons/google.png',
                width: 20, height: 20),
            label: 'Google',
            onTap: onGoogleLogin),
      ],
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  const _SocialBtn({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: LinkUpColors.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                  color: LinkUpColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
