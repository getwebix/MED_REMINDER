import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import 'login_failure.dart';
import 'login_screen.dart';

/// Tells whether the address is verified now.
typedef VerifyCheckAction = Future<bool> Function(
  String email,
  String password,
);

/// Sends the verification e-mail again.
typedef VerifyResendAction = Future<void> Function(
  String email,
  String password,
);

Future<bool> _checkWithFirebase(String email, String password) =>
    AuthRepository.instance.isEmailVerified(email: email, password: password);

Future<void> _resendWithFirebase(String email, String password) =>
    AuthRepository.instance.resendEmailVerification(
      email: email,
      password: password,
    );

Widget _defaultLogin(BuildContext context) => const LoginScreen();

/// Shown right after "Create Account": asks the person to open the link in the
/// e-mail, and leaves for Log In by itself once the address is verified.
///
/// The password only lives in this screen (it is needed to look up whether the
/// address is verified); it is gone as soon as the screen closes.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.password,
    this.emailSent = true,
    this.check = _checkWithFirebase,
    this.resend = _resendWithFirebase,
    this.loginBuilder = _defaultLogin,
    this.pollEvery = const Duration(seconds: 6),
    this.resendWait = const Duration(seconds: 60),
  });

  final String email;
  final String password;

  /// False when the first e-mail could not be sent.
  final bool emailSent;
  final VerifyCheckAction check;
  final VerifyResendAction resend;
  final WidgetBuilder loginBuilder;
  final Duration pollEvery;
  final Duration resendWait;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  Timer? _poll;
  Timer? _tick;
  bool _checking = false;
  bool _resending = false;
  bool _left = false;
  int _waitLeft = 0;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(widget.pollEvery, (_) => _check(silent: true));
    // A first e-mail that could not be sent is not a reason to wait.
    if (widget.emailSent) _startWait();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the mail app.
    if (state == AppLifecycleState.resumed) _check(silent: true);
  }

  void _startWait() {
    _tick?.cancel();
    setState(() => _waitLeft = widget.resendWait.inSeconds);
    if (_waitLeft <= 0) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _waitLeft--);
      if (_waitLeft <= 0) timer.cancel();
    });
  }

  void _leave({required bool verified}) {
    if (_left || !mounted) return;
    _left = true;
    _poll?.cancel();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (verified) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.verifyDone)));
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: widget.loginBuilder),
      (route) => false,
    );
  }

  Future<void> _check({required bool silent}) async {
    if (_checking || _resending || _left) return;
    setState(() {
      _checking = true;
      if (!silent) _message = null;
    });
    try {
      final verified = await widget.check(widget.email, widget.password);
      if (!mounted) return;
      if (verified) {
        _leave(verified: true);
        return;
      }
      if (!silent) {
        setState(() {
          _message = AppLocalizations.of(context).verifyNotYet;
          _messageIsError = false;
        });
      }
    } catch (e) {
      if (!mounted || silent) return;
      setState(() {
        _message = LoginFailures.message(AppLocalizations.of(context), e);
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    if (_checking || _resending || _waitLeft > 0 || _left) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _resending = true;
      _message = null;
    });
    try {
      await widget.resend(widget.email, widget.password);
      if (!mounted) return;
      setState(() {
        _message = l10n.resendSent;
        _messageIsError = false;
      });
      _startWait();
    } catch (e) {
      if (!mounted) return;
      if (e is AppException && e.code == emailAlreadyVerifiedCode) {
        _leave(verified: true);
        return;
      }
      setState(() {
        _message = LoginFailures.message(l10n, e);
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = _checking || _resending;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(verified: false);
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 92,
                        height: 92,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.formAccent.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.mark_email_unread_outlined,
                          size: 44,
                          color: AppColors.formAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.verifyTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.emailSent
                          ? l10n.verifyBody(widget.email)
                          : l10n.verifyBodyNotSent(widget.email),
                      key: const Key('verify-body'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.verifySpamHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _message!,
                          key: const Key('verify-message'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: _messageIsError
                                ? AppColors.error
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    CustomButton(
                      key: const Key('verify-check'),
                      label: l10n.verifyCheckButton,
                      isEnabled: !busy,
                      onPressed: busy ? null : () => _check(silent: false),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('verify-resend'),
                      onPressed: busy || _waitLeft > 0 ? null : _resend,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        _waitLeft > 0
                            ? l10n.verifyResendWait(_waitLeft)
                            : l10n.verifyResend,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      key: const Key('verify-login'),
                      onPressed: () => _leave(verified: false),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        l10n.verifyBackToLogin,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
