import '../../core/app_error_text.dart';
import '../../core/app_exception.dart';
import '../../l10n/app_localizations.dart';

/// Why creating an account did not work, as far as the person needs to know.
enum SignupFailure { emailInUse, weakPassword, invalidEmail, other }

/// Sorts a thrown error into a [SignupFailure] and words it in the user's
/// language.
class SignupFailures {
  SignupFailures._();

  static SignupFailure classify(Object error) {
    if (error is! AppException) return SignupFailure.other;
    return switch (error.code) {
      'email-already-in-use' => SignupFailure.emailInUse,
      'weak-password' => SignupFailure.weakPassword,
      'invalid-email' => SignupFailure.invalidEmail,
      _ => SignupFailure.other,
    };
  }

  static String message(AppLocalizations l10n, Object error) {
    return switch (classify(error)) {
      SignupFailure.emailInUse => l10n.signupEmailInUse,
      SignupFailure.weakPassword => l10n.signupWeakPassword,
      SignupFailure.invalidEmail => l10n.resetEmailInvalid,
      SignupFailure.other => AppErrorText.of(l10n, error),
    };
  }
}
