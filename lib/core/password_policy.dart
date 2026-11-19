/// How strong a password looks (for the live bar on the Sign Up screen).
enum PasswordStrength { none, weak, good, strong }

/// The rules for a new password and a simple strength estimate.
///
/// Length only (8 to 64): no forced symbols, and long passwords or passphrases
/// from a password manager are accepted. Firebase itself needs at least 6.
class PasswordPolicy {
  PasswordPolicy._();

  static const int minLength = 8;
  static const int maxLength = 64;

  /// Whether [password] may be used for a new account.
  static bool isAcceptable(String password) =>
      password.length >= minLength && password.length <= maxLength;

  /// A rough 3-step estimate. Anything shorter than [minLength] is weak; a
  /// strong one needs length as well as variety.
  static PasswordStrength strength(String password) {
    if (password.isEmpty) return PasswordStrength.none;
    if (password.length < minLength) return PasswordStrength.weak;

    var score = 1; // long enough
    if (password.length >= 12) score++;
    if (password.length >= 16) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9\s]').hasMatch(password)) score++;

    if (score <= 2) return PasswordStrength.weak;
    if (score <= 4) return PasswordStrength.good;
    return PasswordStrength.strong;
  }
}
