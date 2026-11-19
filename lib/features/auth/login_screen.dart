import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../onboarding/post_auth_router.dart';
import 'login_failure.dart';
import 'reset_password_screen.dart';
import 'resend_verification_dialog.dart';
import 'signup_screen.dart';

/// Signs in with e-mail and password; returns the user's uid.
typedef SignInAction = Future<String> Function(String email, String password);

/// Sends the verification e-mail again.
typedef ResendVerificationAction = Future<void> Function(
  String email,
  String password,
);

/// Where to go after a successful sign-in (Home, or the consent screen first).
typedef HomeResolver = Future<Widget> Function(String uid);

Future<String> _signInWithFirebase(String email, String password) async {
  // AuthRepository also loads the user's selected profile into the
  // ProfileController, so the screen does not read Firestore itself.
  final user = await AuthRepository.instance.signInWithEmailPassword(
    email: email,
    password: password,
  );
  return user.uid;
}

Future<void> _resendWithFirebase(String email, String password) =>
    AuthRepository.instance.resendEmailVerification(
      email: email,
      password: password,
    );

/// "Log In": e-mail + password against Firebase Auth.
///
/// Google and Apple sign-in are not offered yet, so there are no buttons for
/// them (a button that does nothing is worse than none).
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.signIn = _signInWithFirebase,
    this.resendVerification = _resendWithFirebase,
    this.resolveHome = resolvePostAuthHome,
    this.signUpBuilder = _defaultSignUp,
  });

  final SignInAction signIn;
  final ResendVerificationAction resendVerification;
  final HomeResolver resolveHome;

  /// The screen the "Sign Up" link opens when this screen is the only one
  /// (after the account was created, or the session ended).
  final WidgetBuilder signUpBuilder;

  static Widget _defaultSignUp(BuildContext context) => const SignupScreen();

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _emailError = false;
  bool _passwordError = false;
  bool _isLoading = false;

  /// Why the last attempt failed; shown under the form until the person edits.
  Object? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _error = null;
      _emailError = email.isEmpty;
      _passwordError = password.isEmpty;
    });
    if (_emailError || _passwordError) return;

    setState(() => _isLoading = true);
    try {
      final uid = await widget.signIn(email, password);
      messenger.showSnackBar(SnackBar(content: Text(l10n.loginWelcomeBack)));

      // Home, or the legal re-consent screen first.
      final home = await widget.resolveHome(uid);
      if (!mounted) return;
      navigator.pushReplacement(MaterialPageRoute(builder: (_) => home));
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend(String email) async {
    final password = await ResendVerificationDialog.show(context, email);
    if (password == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await widget.resendVerification(email, password);
      if (!mounted) return;
      setState(() => _error = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.resendSent)));
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _openResetPassword() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ResetPasswordScreen()));
  }

  /// Back to Sign Up. This screen is the only route after sign-up finishes or
  /// the session ends, so there may be nothing to go back to: open Sign Up.
  void _openSignUp() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement(
        MaterialPageRoute(builder: widget.signUpBuilder),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: canGoBack
                        ? IconButton(
                            key: const Key('login-back'),
                            tooltip: l10n.resetBackTooltip,
                            onPressed: _isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                              color: AppColors.textPrimary,
                            ),
                          )
                        : const SizedBox(height: 48),
                  ),
                  const SizedBox(height: 20),
                  const Center(child: _LoginLogo()),
                  const SizedBox(height: 24),
                  Text(
                    l10n.loginTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.loginSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: _emailController,
                    icon: Icons.mail_outline_rounded,
                    hint: l10n.loginEmailHint,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    hasError: _emailError,
                    onChanged: (_) {
                      if (_emailError || _error != null) {
                        setState(() {
                          _emailError = false;
                          _error = null;
                        });
                      }
                    },
                  ),
                  if (_emailError)
                    _FieldError(
                      key: const Key('login-email-error'),
                      text: l10n.loginEmailRequired,
                    ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordController,
                    icon: Icons.lock_outline_rounded,
                    hint: l10n.loginPasswordHint,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    hasError: _passwordError,
                    onSubmitted: (_) => _login(),
                    onChanged: (_) {
                      if (_passwordError || _error != null) {
                        setState(() {
                          _passwordError = false;
                          _error = null;
                        });
                      }
                    },
                  ),
                  if (_passwordError)
                    _FieldError(
                      key: const Key('login-password-error'),
                      text: l10n.loginPasswordRequired,
                    ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      key: const Key('login-forgot'),
                      onPressed: _isLoading ? null : _openResetPassword,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(
                        l10n.loginForgot,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTeal,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    _ErrorPanel(
                      error: _error!,
                      onResend: () => _resend(_emailController.text.trim()),
                    ),
                    const SizedBox(height: 16),
                  ] else
                    const SizedBox(height: 16),
                  CustomButton(
                    label: _isLoading ? l10n.loginLoggingIn : l10n.loginButton,
                    onPressed: _isLoading ? null : _login,
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.loginNoAccount,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton(
                          key: const Key('login-signup'),
                          onPressed: _isLoading ? null : _openSignUp,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            l10n.loginSignUp,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reason a sign-in failed, in plain words, under the form. For an
/// unverified e-mail it also offers "Resend Email" (wraps with big text,
/// unlike a SnackBar action).
class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.error, required this.onResend});

  final Object error;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canResend = LoginFailures.classify(error) == LoginFailure.notVerified;

    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('login-error'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LoginFailures.message(l10n, error),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                height: 1.35,
              ),
            ),
            if (canResend)
              TextButton(
                key: const Key('login-resend'),
                onPressed: onResend,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerStart,
                ),
                child: Text(
                  l10n.loginResendAction,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 6, start: 6),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.error, fontSize: 12.5),
      ),
    );
  }
}

class _LoginLogo extends StatelessWidget {
  const _LoginLogo();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Image.asset(
            'assets/images/med_reminder_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.medical_services_rounded,
              size: 34,
              color: AppColors.logoBadge,
            ),
          ),
        ),
      ),
    );
  }
}
