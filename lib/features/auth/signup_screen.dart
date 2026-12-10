import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/account_setup.dart';
import '../../core/constants/app_colors.dart';
import '../../core/email_format.dart';
import '../../core/password_policy.dart';
import '../../core/setup_flow.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/legal_doc_sheet.dart';
import '../settings/language_sheet.dart';
import '../onboarding/post_auth_router.dart';
import 'auth_widgets.dart';
import 'google_auth.dart';
import 'login_screen.dart';
import 'signup_failure.dart';
import 'verify_email_screen.dart';

/// Creates the account; returns its uid.
typedef SignUpAction = Future<String> Function({
  required String email,
  required String password,
  required String name,
});

/// Runs right after the account exists (marks the first-time setup pending).
typedef AccountCreatedHook = Future<void> Function(String uid);

/// Builds the "verify your e-mail" screen.
typedef VerifyBuilder = Widget Function(
  BuildContext context,
  String email,
  String password,
  bool emailSent,
);

/// Opens a legal document (`terms` or `privacy`).
typedef LegalDocOpener = void Function(BuildContext context, String id);

Future<String> _signUpWithFirebase({
  required String email,
  required String password,
  required String name,
}) async {
  // AuthRepository creates the account, sets the name, sends the verification
  // e-mail and writes the user document and the "self" profile.
  final user = await AuthRepository.instance.signUpWithEmailPassword(
    email: email,
    password: password,
    displayName: name,
  );
  return user.uid;
}

void _openLegalDoc(BuildContext context, String id) =>
    LegalDocSheet.show(context, id);

/// "Create Account": name, e-mail, password and agreement to the terms.
///
/// Google sign-up is offered under the form (Android first; Apple is not
/// offered yet). After the account is created the person is sent to the "verify your
/// e-mail" screen, which leaves for Log In once the address is verified.
class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    this.signUp = _signUpWithFirebase,
    this.onAccountCreated = SetupFlow.markPending,
    this.loginBuilder = _defaultLogin,
    this.verifyBuilder = _defaultVerify,
    this.googleSignIn = googleWithFirebase,
    this.resolveHome = resolvePostAuthHome,
    this.openLegalDoc = _openLegalDoc,
  });

  final SignUpAction signUp;
  final AccountCreatedHook onAccountCreated;

  /// The screen "Log In" opens (and the one shown after the account is made).
  final WidgetBuilder loginBuilder;

  /// The screen shown after the account is made (it gets the address, the
  /// password and whether the first e-mail was sent).
  final VerifyBuilder verifyBuilder;

  /// "Continue with Google" (needs the Terms / Privacy box ticked).
  final GoogleAuthAction googleSignIn;

  /// Where a Google sign-in goes (setup, consent or Home).
  final Future<Widget> Function(String uid) resolveHome;
  final LegalDocOpener openLegalDoc;

  static Widget _defaultVerify(
    BuildContext context,
    String email,
    String password,
    bool emailSent,
  ) => VerifyEmailScreen(
    email: email,
    password: password,
    emailSent: emailSent,
    loginBuilder: (_) => const LoginScreen(),
  );

  static Widget _defaultLogin(BuildContext context) => const LoginScreen();

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _agreeToTerms = false;
  bool _nameError = false;
  bool _emailError = false;
  bool _passwordError = false;
  bool _isLoading = false;
  bool _googleLoading = false;
  bool _precacheDone = false;

  /// Why the last attempt failed; shown under the form until the person edits.
  Object? _error;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => widget.openLegalDoc(context, 'terms');
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => widget.openLegalDoc(context, 'privacy');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheDone) return;
    _precacheDone = true;

    for (final asset in const [
      'assets/images/signup_pill1.jpg',
      'assets/images/signup_pill2.jpg',
      'assets/images/signup_pill3.jpg',
    ]) {
      precacheImage(AssetImage(asset), context, onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _error = null;
      _nameError = name.isEmpty;
      _emailError = !isValidEmailFormat(email);
      _passwordError = !PasswordPolicy.isAcceptable(password);
    });
    if (_nameError || _emailError || _passwordError) return;

    setState(() => _isLoading = true);
    try {
      var emailSent = true;
      String uid;
      try {
        uid = await widget.signUp(email: email, password: password, name: name);
      } on VerificationNotSent catch (e) {
        uid = e.uid;
        emailSent = false;
      }
      // The first-time setup runs at the first sign-in after verification.
      await widget.onAccountCreated(uid);
      if (!mounted) return;

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) =>
              widget.verifyBuilder(context, email, password, emailSent),
        ),
        (route) => false,
      );
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _continueWithGoogle() async {
    if (_isLoading || _googleLoading) return;
    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context);
    setState(() {
      _googleLoading = true;
      _error = null;
    });
    try {
      final result = await widget.googleSignIn(acceptedTerms: true);
      if (result.isNew) await widget.onAccountCreated(result.uid);
      final home = await widget.resolveHome(result.uid);
      if (!mounted) return;
      // Nothing from before signing in stays underneath.
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => home),
        (route) => false,
      );
    } catch (e) {
      if (mounted && !isGoogleCancel(e)) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  void _openLogin() {
    Navigator.of(context).push(MaterialPageRoute(builder: widget.loginBuilder));
  }

  void _clearErrorsOnEdit({
    bool name = false,
    bool email = false,
    bool password = false,
  }) {
    if ((name && _nameError) ||
        (email && _emailError) ||
        (password && _passwordError) ||
        _error != null) {
      setState(() {
        if (name) _nameError = false;
        if (email) _emailError = false;
        if (password) _passwordError = false;
        _error = null;
      });
    }
  }

  /// "I agree to the {terms} and the {privacy}" with the two names as links,
  /// in the word order of the current language.
  List<InlineSpan> _agreeSpans(AppLocalizations l10n) {
    const termsMark = '\u0001';
    const privacyMark = '\u0002';
    final template = l10n.signupAgree(termsMark, privacyMark);

    const base = TextStyle(
      fontSize: 13,
      color: AppColors.textPrimary,
      height: 1.4,
    );
    const link = TextStyle(
      fontSize: 13,
      height: 1.4,
      color: AppColors.formAccent,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.formAccent,
    );

    final spans = <InlineSpan>[];
    var rest = template;
    while (rest.isNotEmpty) {
      final t = rest.indexOf(termsMark);
      final p = rest.indexOf(privacyMark);
      final next = [
        t,
        p,
      ].where((i) => i >= 0).fold<int>(-1, (a, b) => a < 0 || b < a ? b : a);
      if (next < 0) {
        spans.add(TextSpan(text: rest, style: base));
        break;
      }
      if (next > 0) {
        spans.add(TextSpan(text: rest.substring(0, next), style: base));
      }
      final isTerms = next == t;
      spans.add(
        TextSpan(
          text: isTerms ? l10n.aboutTerms : l10n.aboutPrivacy,
          style: link,
          recognizer: isTerms ? _termsTap : _privacyTap,
        ),
      );
      rest = rest.substring(next + 1);
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    // Dark status-bar icons on this light screen, whatever the last one used.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  if (canGoBack)
                    IconButton(
                      key: const Key('signup-back'),
                      tooltip: l10n.resetBackTooltip,
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 27,
                      ),
                    )
                  else
                    const SizedBox(height: 24),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Expanded(child: _BrandRow()),
                      SizedBox(width: 12),
                      LanguageChip(),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    l10n.signupTitle,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 30,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.signupSubtitle,
                    style: const TextStyle(
                      color: AppColors.formSubtitle,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _PillRow(),
                  const SizedBox(height: 18),
                  CustomTextField(
                    controller: _nameController,
                    label: l10n.signupNameLabel,
                    hint: l10n.signupNameHint,
                    icon: Icons.person_outline_rounded,
                    variant: FieldVariant.bordered,
                    textInputAction: TextInputAction.next,
                    hasError: _nameError,
                    inputFormatters: [LengthLimitingTextInputFormatter(100)],
                    onChanged: (_) => _clearErrorsOnEdit(name: true),
                  ),
                  if (_nameError)
                    AuthFieldError(
                      key: const Key('signup-name-error'),
                      text: l10n.signupNameRequired,
                    ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _emailController,
                    label: l10n.signupEmailLabel,
                    hint: l10n.signupEmailHint,
                    icon: Icons.mail_outline_rounded,
                    variant: FieldVariant.bordered,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    hasError: _emailError,
                    inputFormatters: [LengthLimitingTextInputFormatter(254)],
                    onChanged: (_) => _clearErrorsOnEdit(email: true),
                  ),
                  if (_emailError)
                    AuthFieldError(
                      key: const Key('signup-email-error'),
                      text: l10n.resetEmailInvalid,
                    ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordController,
                    label: l10n.signupPasswordLabel,
                    hint: l10n.signupPasswordHint,
                    icon: Icons.lock_outline_rounded,
                    variant: FieldVariant.bordered,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    hasError: _passwordError,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        PasswordPolicy.maxLength,
                      ),
                    ],
                    onSubmitted: (_) {
                      if (_agreeToTerms) _createAccount();
                    },
                    onChanged: (_) {
                      // Rebuilds the strength bar too.
                      setState(() {
                        _passwordError = false;
                        _error = null;
                      });
                    },
                  ),
                  if (_passwordError)
                    AuthFieldError(
                      key: const Key('signup-password-error'),
                      text: l10n.signupPasswordRule,
                    ),
                  const SizedBox(height: 10),
                  _StrengthMeter(
                    strength: PasswordPolicy.strength(_passwordController.text),
                  ),
                  const SizedBox(height: 22),
                  _AgreeRow(
                    value: _agreeToTerms,
                    enabled: !_isLoading,
                    spans: _agreeSpans(l10n),
                    label: l10n.signupAgree(l10n.aboutTerms, l10n.aboutPrivacy),
                    onChanged: (v) => setState(() => _agreeToTerms = v),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    AuthMessagePanel(
                      key: const Key('signup-error'),
                      message: SignupFailures.message(l10n, _error!),
                    ),
                    const SizedBox(height: 16),
                  ],
                  CustomButton.classic(
                    label: _isLoading ? l10n.signupCreating : l10n.signupButton,
                    onPressed: (_agreeToTerms && !_isLoading && !_googleLoading)
                        ? _createAccount
                        : null,
                  ),
                  const SizedBox(height: 18),
                  const AuthOrDivider(),
                  const SizedBox(height: 18),
                  GoogleAuthButton(
                    key: const Key('signup-google'),
                    loading: _googleLoading,
                    onPressed: (_agreeToTerms && !_isLoading)
                        ? _continueWithGoogle
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.signupHaveAccount,
                          style: const TextStyle(
                            color: AppColors.formSubtitle,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          key: const Key('signup-login'),
                          onPressed: _isLoading ? null : _openLogin,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            l10n.signupLogIn,
                            style: const TextStyle(
                              color: AppColors.formAccent,
                              fontSize: 14,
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

class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ExcludeSemantics(child: BrandLogo(size: 30, radius: 8)),
        const SizedBox(width: 12),
        const Flexible(
          child: Text(
            'MedRemind',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
        ),
      ],
    );
  }
}

/// Three overlapping pill photos (decoration only).
class _PillRow extends StatelessWidget {
  const _PillRow();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          _circle('assets/images/signup_pill1.jpg'),
          Transform.translate(
            offset: const Offset(-7, 0),
            child: _circle('assets/images/signup_pill2.jpg'),
          ),
          Transform.translate(
            offset: const Offset(-14, 0),
            child: _circle('assets/images/signup_pill3.jpg'),
          ),
        ],
      ),
    );
  }

  Widget _circle(String asset) {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          asset,
          width: 42,
          height: 42,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppColors.pillPlaceholder,
            child: const Icon(
              Icons.medication_rounded,
              size: 23,
              color: AppColors.formAccent,
            ),
          ),
        ),
      ),
    );
  }
}

/// The live three-step bar under the password field, with its word.
class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = strength.index; // none 0, weak 1, good 2, strong 3

    final color = switch (strength) {
      PasswordStrength.none => AppColors.barEmpty,
      PasswordStrength.weak => AppColors.error,
      PasswordStrength.good => AppColors.accentOrange,
      PasswordStrength.strong => AppColors.formAccent,
    };
    final label = switch (strength) {
      PasswordStrength.none => '',
      PasswordStrength.weak => l10n.signupStrengthWeak,
      PasswordStrength.good => l10n.signupStrengthGood,
      PasswordStrength.strong => l10n.signupStrengthStrong,
    };

    return Row(
      key: const Key('signup-strength'),
      children: [
        for (var i = 1; i <= 3; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 4,
              decoration: BoxDecoration(
                color: level >= i ? color : AppColors.barEmpty,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        const SizedBox(width: 10),
        // Room for the longest word; shrinks instead of overflowing.
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52, maxWidth: 110),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// The agreement checkbox and its sentence (the two documents are links).
class _AgreeRow extends StatelessWidget {
  const _AgreeRow({
    required this.value,
    required this.enabled,
    required this.spans,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final bool enabled;
  final List<InlineSpan> spans;

  /// What a screen reader says for the checkbox.
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 48 dp touch area around the small box.
        SizedBox(
          width: 48,
          height: 48,
          child: Checkbox(
            key: const Key('signup-agree'),
            value: value,
            semanticLabel: label,
            activeColor: AppColors.formAccent,
            checkColor: Colors.white,
            side: const BorderSide(color: AppColors.formIcon, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            onChanged: enabled ? (v) => onChanged(v ?? false) : null,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 13),
            child: Text.rich(TextSpan(children: spans)),
          ),
        ),
      ],
    );
  }
}
