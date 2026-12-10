import '../../core/app_exception.dart';
import '../../repositories/auth_repository.dart';

/// Who signed in with Google, and whether the account is new.
class GoogleAuthResult {
  const GoogleAuthResult({required this.uid, required this.isNew});

  final String uid;
  final bool isNew;
}

/// Signs in with Google. [acceptedTerms]: the Terms / Privacy box was ticked.
typedef GoogleAuthAction = Future<GoogleAuthResult> Function({
  required bool acceptedTerms,
});

Future<GoogleAuthResult> googleWithFirebase({
  required bool acceptedTerms,
}) async {
  final result = await AuthRepository.instance.signInWithGoogle(
    acceptedTerms: acceptedTerms,
  );
  return GoogleAuthResult(uid: result.user.uid, isNew: result.isNewUser);
}

/// The person closed the Google chooser: nothing to report.
bool isGoogleCancel(Object error) =>
    error is AppException && error.code == googleCancelledCode;
