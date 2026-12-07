import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../core/constants/app_colors.dart';
import '../../core/email_format.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Sends the password-reset e-mail. A seam so the screen can be tested without
/// Firebase; the default calls Firebase Auth through [AuthRepository].
typedef PasswordResetSender = Future<void> Function(String email);

Future<void> _sendWithFirebase(String email) =>
    AuthRepository.instance.sendPasswordResetEmail(email: email);

/// "Forgot password": asks for the e-mail and sends Firebase's reset link.
///
/// Spark plan, no custom action-code domain yet: Firebase's default e-mail
/// opens a browser page where the password is changed, then the user comes
/// back to the app.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.sendReset = _sendWithFirebase});

  final PasswordResetSender sendReset;

  /// Whether [email] looks like an e-mail address (the same rule the form
  /// uses before it sends anything).
  static bool isValidEmail(String email) => isValidEmailFormat(email);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController();

  bool _emailError = false;
  bool _linkSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final email = _emailController.text.trim();
    final isValid = ResetPasswordScreen.isValidEmail(email);
    setState(() => _emailError = !isValid);
    if (!isValid) return;

    setState(() => _isLoading = true);
    try {
      // No answer is reported as no connection, not an endless "Sending...".
      await widget
          .sendReset(email)
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () => throw const AppException(
              type: AppExceptionType.network,
              message: 'Password reset timed out.',
            ),
          );
      if (mounted) setState(() => _linkSent = true);
    } catch (e) {
      // An unknown e-mail looks the same as a known one: the screen must not
      // tell a stranger which addresses have an account.
      if (e is AppException && e.code == 'user-not-found') {
        if (mounted) setState(() => _linkSent = true);
      } else if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(AppErrorText.of(l10n, e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _back() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const _BrandAppBar(),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = _ResetSizes.of(constraints);

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  left: size.horizontalPadding,
                  right: size.horizontalPadding,
                  bottom: 30,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: size.contentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: IconButton(
                            key: const Key('reset-back'),
                            tooltip: l10n.resetBackTooltip,
                            onPressed: _isLoading ? null : _back,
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
                          ),
                        ),
                        SizedBox(height: size.topGap),
                        Center(child: _ForgetImage(size: size)),
                        SizedBox(height: size.tablet ? 20 : 22),
                        Text(
                          l10n.resetTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: size.titleSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                          ),
                        ),
                        SizedBox(height: size.tablet ? 9 : 10),
                        Text(
                          l10n.resetSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.formSubtitle,
                            fontSize: size.subtitleSize,
                            height: 1.55,
                          ),
                        ),
                        SizedBox(height: size.sectionGap),
                        CustomTextField(
                          controller: _emailController,
                          label: l10n.resetEmailLabel,
                          hint: l10n.resetEmailHint,
                          icon: Icons.mail_outline_rounded,
                          variant: FieldVariant.bordered,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          hasError: _emailError,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(254),
                          ],
                          onSubmitted: (_) => _sendResetLink(),
                          onChanged: (_) {
                            if (_emailError || _linkSent) {
                              setState(() {
                                _emailError = false;
                                _linkSent = false;
                              });
                            }
                          },
                        ),
                        if (_emailError)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 4),
                            child: Text(
                              l10n.resetEmailInvalid,
                              key: const Key('reset-email-error'),
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        const SizedBox(height: 18),
                        CustomButton.classic(
                          label: _isLoading
                              ? l10n.resetSending
                              : l10n.resetSendButton,
                          onPressed: _isLoading ? null : _sendResetLink,
                          radius: 12,
                          elevation: 2,
                          fontSize: 15,
                        ),
                        if (_linkSent) ...[
                          const SizedBox(height: 15),
                          const _SentBanner(),
                        ],
                        SizedBox(height: size.tablet ? 15 : 22),
                        Center(
                          child: TextButton(
                            key: const Key('reset-back-to-login'),
                            onPressed: _isLoading ? null : _back,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.formAccent,
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                            child: Text(
                              l10n.resetBackToLogin,
                              style: const TextStyle(
                                color: AppColors.formAccent,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Sizes that depend on the screen: phone, compact phone, tablet.
class _ResetSizes {
  const _ResetSizes({
    required this.tablet,
    required this.contentWidth,
    required this.imageSize,
    required this.titleSize,
    required this.subtitleSize,
    required this.horizontalPadding,
    required this.topGap,
    required this.sectionGap,
  });

  final bool tablet;
  final double contentWidth;
  final double imageSize;
  final double titleSize;
  final double subtitleSize;
  final double horizontalPadding;
  final double topGap;
  final double sectionGap;

  factory _ResetSizes.of(BoxConstraints c) {
    final shortest = math.min(c.maxWidth, c.maxHeight);
    final tablet = shortest >= 600;
    final largeTablet = shortest >= 800;
    final compactPhone = !tablet && c.maxHeight < 650;

    return _ResetSizes(
      tablet: tablet,
      contentWidth: largeTablet
          ? 520
          : tablet
          ? 500
          : c.maxWidth,
      imageSize: largeTablet
          ? 120
          : tablet
          ? 110
          : compactPhone
          ? 105
          : 130,
      titleSize: largeTablet
          ? 29
          : tablet
          ? 27
          : compactPhone
          ? 25
          : 29,
      subtitleSize: tablet
          ? 14
          : compactPhone
          ? 13
          : 14,
      horizontalPadding: tablet ? 24 : 20,
      topGap: tablet
          ? 18
          : compactPhone
          ? 8
          : 25,
      sectionGap: tablet
          ? 28
          : compactPhone
          ? 22
          : 30,
    );
  }
}

class _BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _BrandAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 60,
      titleSpacing: 20,
      title: Row(
        children: [
          Image.asset(
            'assets/images/med_reminder_logo.png',
            width: 28,
            height: 28,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.formAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.medical_services_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'MedRemind',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgetImage extends StatelessWidget {
  const _ForgetImage({required this.size});

  final _ResetSizes size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size.imageSize,
        height: size.imageSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.formAccent, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/forget.png',
            width: size.imageSize,
            height: size.imageSize,
            fit: BoxFit.cover,
            cacheWidth: (size.imageSize * 2).round(),
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColors.pillPlaceholder,
              alignment: Alignment.center,
              child: Icon(
                Icons.lock_reset_rounded,
                color: AppColors.formAccent,
                size: size.tablet ? 46 : 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Reset link sent": grows with the text (large fonts, long translations)
/// instead of a fixed height.
class _SentBanner extends StatelessWidget {
  const _SentBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('reset-sent-banner'),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: AppColors.successBackground,
          borderRadius: BorderRadius.circular(10),
          border: const BorderDirectional(
            start: BorderSide(color: AppColors.formAccent, width: 4),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.formAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.resetSentTitle,
                    style: const TextStyle(
                      color: AppColors.formAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.resetSentBody,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
