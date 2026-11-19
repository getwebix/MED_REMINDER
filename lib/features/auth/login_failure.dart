import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../l10n/app_localizations.dart';

/// Why a sign-in (or a "resend verification") did not work, as far as the
/// person needs to know.
enum LoginFailure {
  /// Wrong password, or no such account. One answer for both, so the screen
  /// never tells a stranger which e-mails have an account.
  badCredentials,

  /// The e-mail address was never verified: offer "Resend".
  notVerified,

  /// "Resend" was asked for an address that is already verified.
  alreadyVerified,

  /// Firebase paused the account for a while after many wrong tries.
  tooManyAttempts,

  /// The account was disabled.
  disabled,

  /// Anything else: shown through [AppErrorText].
  other,
}

/// Sorts a thrown error into a [LoginFailure] and words it in the user's
/// language.
class LoginFailures {
  LoginFailures._();

  static LoginFailure classify(Object error) {
    if (error is! AppException) return LoginFailure.other;
    switch (error.code) {
      case emailNotVerifiedCode:
        return LoginFailure.notVerified;
      case emailAlreadyVerifiedCode:
        return LoginFailure.alreadyVerified;
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found':
      case 'invalid-email':
        return LoginFailure.badCredentials;
      case 'too-many-requests':
        return LoginFailure.tooManyAttempts;
      case 'user-disabled':
        return LoginFailure.disabled;
    }
    return LoginFailure.other;
  }

  static String message(AppLocalizations l10n, Object error) {
    return switch (classify(error)) {
      LoginFailure.badCredentials => l10n.loginBadCredentials,
      LoginFailure.notVerified => l10n.loginNotVerified,
      LoginFailure.alreadyVerified => l10n.resendAlreadyVerified,
      LoginFailure.tooManyAttempts => l10n.loginTooManyAttempts,
      LoginFailure.disabled => l10n.loginAccountDisabled,
      LoginFailure.other => AppErrorText.of(l10n, error),
    };
  }
}
