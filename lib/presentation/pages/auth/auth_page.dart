import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/core/utils/app_launch_service.dart';
import 'package:makla_easy/presentation/pages/main_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Whether we came here to UPGRADE an anonymous account or for normal auth.
enum AuthMode { upgrade, normal }

class AuthPage extends ConsumerStatefulWidget {
  final AuthMode mode;
  final bool isFirstLaunch;

  const AuthPage({
    super.key,
    this.mode = AuthMode.normal,
    this.isFirstLaunch = false,
  });

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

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
    final isUpgrade = widget.mode == AuthMode.upgrade;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── Back button ────────────────────────────────────────

                  if (!widget.isFirstLaunch)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                    ),
                  if (widget.isFirstLaunch)
                    TextButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signInAnonymously();
                        await AppLaunchService.setSeenAuth();
                        if (mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => MainScreen()),
                          );
                        }
                      },
                      child: Text(
                        "Continue as Guest",
                        style: TextStyle(color: AppTheme.primaryColor),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8),

              // ── Hero header ────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 190,
                      height: 90,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            blurRadius: 22,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SvgPicture.asset(
                        isDark
                            ? 'assets/images/logo_dark.svg'
                            : 'assets/images/logo_light.svg',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isUpgrade ? 'Save Your Account' : 'Makla Easy',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isUpgrade
                          ? 'Link an email to keep your cart,\nfavorites & orders forever.'
                          : 'Your food, your way.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Tab bar ────────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.3)
                          : Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tab,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusL),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor:
                      isDark ? Colors.white54 : Colors.black54,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Sign In'),
                    Tab(text: 'Register'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Tab views ──────────────────────────────────────────
              SizedBox(
                height: 330,
                child: TabBarView(
                  controller: _tab,
                  children: [
                    _SignInForm(mode: widget.mode),
                    _RegisterForm(mode: widget.mode),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // TextButton(
              //   onPressed: () async {
              //     await FirebaseAuth.instance.signInAnonymously();

              //     await AppLaunchService.setSeenAuth();

              //     if (mounted) {
              //       Navigator.pushReplacement(
              //         context,
              //         MaterialPageRoute(builder: (_) => MainScreen()),
              //       );
              //     }
              //   },
              //   child: const Text("Continue as Guest"),
              // ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sign In Form ─────────────────────────────────────────────────────────────

class _SignInForm extends ConsumerStatefulWidget {
  final AuthMode mode;
  const _SignInForm({required this.mode});

  @override
  ConsumerState<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<_SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      await AppLaunchService.setSeenAuth();
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _friendlyError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _EmailField(controller: _emailCtrl),
          const SizedBox(height: 14),
          _PasswordField(
            controller: _passCtrl,
            obscure: _obscure,
            onToggle: () => setState(() => _obscure = !_obscure),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            _ErrorBanner(message: _error!),
          ],
          const Spacer(),
          _SubmitButton(
            label: 'Sign In',
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

// ── Register Form ─────────────────────────────────────────────────────────────

class _RegisterForm extends ConsumerStatefulWidget {
  final AuthMode mode;
  const _RegisterForm({required this.mode});

  @override
  ConsumerState<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final credential = EmailAuthProvider.credential(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );

      final user = FirebaseAuth.instance.currentUser;

      if (widget.mode == AuthMode.upgrade && user != null && user.isAnonymous) {
        // ── Upgrade anonymous → permanent (preserves UID + all Firestore data)
        await user.linkWithCredential(credential);
      } else {
        // ── Fresh registration
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
      }
      await AppLaunchService.setSeenAuth();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.mode == AuthMode.upgrade
                  ? '✅ Account linked! Your data is safe.'
                  : '✅ Account created successfully!',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _friendlyError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpgrade = widget.mode == AuthMode.upgrade;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          if (isUpgrade)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: isDark
                        ? Colors.blue.withOpacity(0.3)
                        : Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color:
                          isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                      size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your cart, favorites & orders will be kept.',
                      style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          if (isUpgrade) const SizedBox(height: 14),
          _EmailField(controller: _emailCtrl),
          const SizedBox(height: 14),
          _PasswordField(
            controller: _passCtrl,
            obscure: _obscure,
            onToggle: () => setState(() => _obscure = !_obscure),
            label: 'Password',
          ),
          const SizedBox(height: 14),
          _PasswordField(
            controller: _confirmCtrl,
            obscure: _obscure,
            onToggle: () => setState(() => _obscure = !_obscure),
            label: 'Confirm Password',
            validator: (v) =>
                v != _passCtrl.text ? 'Passwords do not match' : null,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            _ErrorBanner(message: _error!),
          ],
          const Spacer(),
          _SubmitButton(
            label: isUpgrade ? 'Link & Save Account' : 'Create Account',
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

// ── Shared field widgets ──────────────────────────────────────────────────────

class _EmailField extends StatelessWidget {
  final TextEditingController controller;
  const _EmailField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      decoration: _fieldDeco(
        context,
        label: 'Email address',
        icon: Icons.email_outlined,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Email is required';
        if (!v.contains('@')) return 'Enter a valid email';
        return null;
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final String label;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.controller,
    required this.obscure,
    required this.onToggle,
    this.label = 'Password',
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: _fieldDeco(
        context,
        label: label,
        icon: Icons.lock_outline_rounded,
        suffix: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
      validator: validator ??
          (v) {
            if (v == null || v.isEmpty) return 'Password is required';
            if (v.length < 6) return 'Minimum 6 characters';
            return null;
          },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.red.withOpacity(0.1) : Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: isDark ? Colors.red.withOpacity(0.3) : Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded,
              color: isDark ? Colors.red.shade300 : Colors.red.shade700,
              size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message,
                  style: TextStyle(
                      color: isDark ? Colors.red.shade300 : Colors.red.shade700,
                      fontSize: 13))),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const _SubmitButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          elevation: 4,
          shadowColor: AppTheme.primaryColor.withOpacity(0.4),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

InputDecoration _fieldDeco(
  BuildContext context, {
  required String label,
  required IconData icon,
  Widget? suffix,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: Colors.grey, size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: Theme.of(context).inputDecorationTheme.fillColor ??
        (isDark ? AppTheme.darkSurface : Colors.white),
    labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
    floatingLabelStyle: const TextStyle(color: AppTheme.primaryColor),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(
          color: isDark ? Colors.transparent : const Color(0xFFE9EBED)),
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.redAccent),
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
    ),
  );
}

String _friendlyError(String code) {
  switch (code) {
    case 'user-not-found':
      return 'No account found with this email.';
    case 'wrong-password':
      return 'Incorrect password. Please try again.';
    case 'email-already-in-use':
      return 'This email is already registered.';
    case 'credential-already-in-use':
      return 'This email is already linked to another account.';
    case 'weak-password':
      return 'Password is too weak — use at least 6 characters.';
    case 'invalid-email':
      return 'The email address is not valid.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait and try again.';
    case 'network-request-failed':
      return 'Network error. Check your connection.';
    default:
      return 'Something went wrong ($code).';
  }
}
