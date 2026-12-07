import 'package:flutter/foundation.dart';

/// The steps that follow once Firebase has created an account.
///
/// From that moment the account EXISTS, so none of these steps may report
/// "sign-up failed": trying again would only answer "e-mail already in use".
/// Whatever could not be saved is created at the first sign-in instead.
///
/// Returns whether the verification e-mail was sent. Always signs out (the
/// e-mail must be verified before using the app).
Future<bool> finishNewAccount({
  required Future<void> Function() sendVerification,
  required Future<void> Function() saveData,
  required Future<void> Function() signOut,
  Duration limit = const Duration(seconds: 15),
}) async {
  var sent = false;
  try {
    await sendVerification().timeout(limit);
    sent = true;
  } catch (e) {
    debugPrint('New account: verification e-mail not sent — ${e.runtimeType}');
  }
  try {
    // Offline a Firestore write does not answer, hence the time limit.
    await saveData().timeout(limit);
  } catch (e) {
    debugPrint('New account: data not saved yet — ${e.runtimeType}');
  }
  try {
    await signOut();
  } catch (e) {
    debugPrint('New account: sign-out failed — ${e.runtimeType}');
  }
  return sent;
}

/// The account was created, but the verification e-mail could not be sent.
/// Log In offers to send it again.
class VerificationNotSent implements Exception {
  const VerificationNotSent(this.uid);

  final String uid;

  @override
  String toString() => 'VerificationNotSent';
}
