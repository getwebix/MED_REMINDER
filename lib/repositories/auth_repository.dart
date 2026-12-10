import 'dart:async';

import '../core/dose_zone.dart';
import '../core/services/session_guard.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/account_setup.dart';
import '../core/app_exception.dart';
import '../core/services/push_service.dart';
import '../core/services/reminder_scheduler.dart';
import '../config/remote_config_service.dart';
import '../core/profile/profile_controller.dart';

/// Result of a Google sign-in attempt.
class GoogleSignInResult {
  final User user;
  final bool isNewUser;
  GoogleSignInResult({required this.user, required this.isNewUser});
}

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn _googleSignIn;

  static AuthRepository? _instance;
  static AuthRepository get instance => _instance ??= AuthRepository._(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );

  AuthRepository._(this._auth, this._db, [GoogleSignIn? googleSignIn])
    : _googleSignIn = googleSignIn ?? GoogleSignIn();

  AuthRepository(this._auth, this._db, [GoogleSignIn? googleSignIn])
    : _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  String? get currentUid => _auth.currentUser?.uid;
  String? get currentEmail => _auth.currentUser?.email;
  String? get currentDisplayName => _auth.currentUser?.displayName;
  String? get currentPhotoURL => _auth.currentUser?.photoURL;

  Future<User> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = cred.user;
      if (user == null) {
        throw AppException.unknown('Firebase account could not be created.');
      }

      final name = displayName?.trim() ?? '';
      final address = user.email ?? email.trim();

      final sent = await finishNewAccount(
        sendVerification: user.sendEmailVerification,
        saveData: () async {
          if (name.isNotEmpty) await user.updateDisplayName(name);
          await _createUserDocument(
            uid: user.uid,
            email: address,
            displayName: name,
            photoURL: '',
            authProvider: 'password',
          );
          final profileId = await _createSelfProfile(
            uid: user.uid,
            displayName: name,
            email: address,
          );
          await _initProfileController(uid: user.uid, profileId: profileId);
        },
        signOut: _signOutExpected,
      );
      if (!sent) throw VerificationNotSent(user.uid);

      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } on AppException {
      rethrow;
    } on VerificationNotSent {
      rethrow;
    } catch (e) {
      throw AppException.unknown('Signup failed: $e');
    }
  }

  Future<User> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;

      await completeSignIn(
        signOut: _signOutExpected,
        steps: () async {
          // The latest "e-mail verified" state.
          await user.reload();
          // `user` is a snapshot from before the reload.
          if (!(_auth.currentUser ?? user).emailVerified) {
            throw const AppException(
              type: AppExceptionType.validation,
              message: 'Email not verified.',
              code: emailNotVerifiedCode,
            );
          }
          final profileId = await _loadSelectedProfileId(uid: user.uid);
          await _initProfileController(uid: user.uid, profileId: profileId);
        },
      );
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } on AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw AppException(type: AppExceptionType.network, message: '$e');
    } catch (e) {
      throw AppException.unknown('Sign-in failed: $e');
    }
  }

  /// Google sign-in. A Google address is already verified, so the person is
  /// in at once. A first sign-in creates the user document and the "self"
  /// profile; [acceptedTerms] says whether the Terms / Privacy box was ticked
  /// (from Log In it was not, and the consent screen asks first). When a step
  /// after Firebase fails the person is signed out again.
  Future<GoogleSignInResult> signInWithGoogle({
    bool acceptedTerms = false,
  }) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AppException(
          type: AppExceptionType.validation,
          message: 'Google sign-in was cancelled.',
          code: googleCancelledCode,
        );
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final UserCredential userCred = await _auth.signInWithCredential(
        credential,
      );
      final user = userCred.user!;
      final isNewUser = await completeSignIn(
        signOut: _signOutGoogle,
        steps: () async {
          final email = user.email;
          if (email == null) {
            throw AppException.unknown('Google account has no email');
          }
          final userDoc = await _db.collection('users').doc(user.uid).get();
          if (userDoc.exists) {
            final profileId = await _loadSelectedProfileId(uid: user.uid);
            await _initProfileController(uid: user.uid, profileId: profileId);
            return false;
          }
          await _createUserDocument(
            uid: user.uid,
            email: email,
            displayName: user.displayName ?? '',
            photoURL: user.photoURL ?? '',
            authProvider: 'google.com',
            acceptedTerms: acceptedTerms,
          );
          final profileId = await _createSelfProfile(
            uid: user.uid,
            displayName: user.displayName ?? '',
            email: email,
          );
          await _initProfileController(uid: user.uid, profileId: profileId);
          return true;
        },
      );
      return GoogleSignInResult(user: user, isNewUser: isNewUser);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } on PlatformException catch (e) {
      // The Google chooser itself failed (no network, Play services, setup).
      throw AppException(
        type: e.code == 'network_error'
            ? AppExceptionType.network
            : AppExceptionType.unknown,
        message: 'Google sign-in failed (${e.code}).',
        code: e.code,
        originalError: e,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException.unknown('Google sign-in failed: $e');
    }
  }

  Future<void> _signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _signOutExpected();
  }

  /// Signs out on purpose: tells [SessionGuard] this is not a lost session.
  Future<void> _signOutExpected() {
    SessionGuard.expectSignOut();
    return _auth.signOut();
  }

  Future<void> signOut() async {
    // Leaving on purpose: this account's reminders stop on this phone.
    await ReminderScheduler.instance.cancelEverything();
    // This phone no longer belongs to the account for push messages. Needs the
    // sign-in, so it is done first; offline it is given up after a moment.
    final uid = currentUid;
    if (uid != null) {
      try {
        await LocalOnlyPushService()
            .removeToken(uid)
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint('Sign-out: push token not removed (${e.runtimeType})');
      }
    }
    try {
      await _googleSignIn.signOut();
      await _signOutExpected();
    } catch (e) {
      try {
        await _signOutExpected();
      } catch (_) {}
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw AppException.unknown('Password reset failed: $e');
    }
  }

  /// Sends the verification e-mail again. Firebase only allows this for a
  /// signed-in user, so it signs in for a moment and out again.
  Future<void> resendEmailVerification({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in (temporarily) to access currentUser
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;

      try {
        await user.reload();
        if ((_auth.currentUser ?? user).emailVerified) {
          throw const AppException(
            type: AppExceptionType.validation,
            message: 'Email is already verified.',
            code: emailAlreadyVerifiedCode,
          );
        }
        await user.sendEmailVerification();
      } finally {
        await _signOutExpected();
      }
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException.unknown('Failed to resend verification: $e');
    }
  }

  /// Whether the address of this account is verified now. Firebase can only
  /// tell for a signed-in user, so it signs in for a moment and out again.
  Future<bool> isEmailVerified({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      try {
        await user.reload();
        return (_auth.currentUser ?? user).emailVerified;
      } finally {
        await _signOutExpected();
      }
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException.unknown('Verification check failed: $e');
    }
  }

  Future<void> updateDisplayName({required String displayName}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw AppException.permission('Not signed in');
      await user.updateDisplayName(displayName.trim());
      await _db.collection('users').doc(user.uid).update({
        'displayName': displayName.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } catch (e) {
      throw AppException.unknown('Update failed: $e');
    }
  }

  // ============================================================
  // LEGAL ACCEPTANCE (M13 step 2)
  // ============================================================

  /// Versions of the Terms / Privacy Policy the user last accepted.
  /// Reads `users/{uid}.legal` and falls back to the older
  /// `legalVersions` map. Missing values are returned as null.
  Future<({String? terms, String? privacy})> getAcceptedLegal(
    String uid,
  ) async {
    try {
      final snap = await _db.collection('users').doc(uid).get();
      final data = snap.data() ?? const <String, dynamic>{};
      final legal = data['legal'] as Map<String, dynamic>?;
      final old = data['legalVersions'] as Map<String, dynamic>?;
      return (
        terms: (legal?['termsVersion'] ?? old?['terms']) as String?,
        privacy: (legal?['privacyVersion'] ?? old?['privacy']) as String?,
      );
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    }
  }

  /// Records that the user accepted the given Terms / Privacy versions.
  Future<void> acceptLegal({
    required String uid,
    required String termsVersion,
    required String privacyVersion,
  }) async {
    try {
      await _db.collection('users').doc(uid).update({
        'legal': {
          'termsVersion': termsVersion,
          'privacyVersion': privacyVersion,
          'acceptedAt': FieldValue.serverTimestamp(),
        },
        'legalVersions': {'terms': termsVersion, 'privacy': privacyVersion},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    }
  }

  Future<void> _createUserDocument({
    required String uid,
    required String email,
    required String displayName,
    required String photoURL,
    required String authProvider,
    bool acceptedTerms = true,
  }) async {
    final now = FieldValue.serverTimestamp();
    // An IANA name ("Asia/Karachi"): doses are generated in this zone.
    final timezone = await DoseZone.phoneZoneNameOrUtc();

    await _db.collection('users').doc(uid).set({
      'email': email,
      'displayName': displayName,
      'timezone': timezone,
      'settings': {},
      'aiConsentAt': null,
      // Only recorded when the person has just agreed. Without it the app
      // asks once (LegalGate).
      if (acceptedTerms) ...{
        'legalVersions': {
          'terms': RemoteConfigService.instance.termsVersion,
          'privacy': RemoteConfigService.instance.privacyVersion,
        },
        'legal': {
          'termsVersion': RemoteConfigService.instance.termsVersion,
          'privacyVersion': RemoteConfigService.instance.privacyVersion,
          'acceptedAt': now,
        },
      },
      'selectedMemberId': null,
      'selectedDisplayName': null,
      'selectedProfileImageUrl': photoURL,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<String> _createSelfProfile({
    required String uid,
    required String displayName,
    required String email,
  }) async {
    final now = FieldValue.serverTimestamp();
    // An IANA name ("Asia/Karachi"): doses are generated in this zone.
    final timezone = await DoseZone.phoneZoneNameOrUtc();
    final profileRef = _db.collection('profiles').doc();
    final profileId = profileRef.id;

    await profileRef.set({
      'ownerUid': uid,
      'kind': 'self',
      'name': displayName.isEmpty ? 'Me' : displayName,
      'timezone': timezone,
      'roles': {uid: 'owner'},
      'memberUids': [uid],
      'healthUids': [uid],
      'permissions': {},
      'dob': null,
      'relationship': null,
      'color': '#4F46E5',
      'missedAfterMin': 30,
      'conditions': <String>[],
      'archivedAt': null,
      'createdAt': now,
      'updatedAt': now,
    });

    await _db.collection('users').doc(uid).update({
      'selectedMemberId': profileId,
      'selectedDisplayName': displayName.isEmpty ? 'Me' : displayName,
      'updatedAt': now,
    });

    return profileId;
  }

  Future<String> _loadSelectedProfileId({required String uid}) async {
    try {
      final userDoc = await _db.collection('users').doc(uid).get();
      // Sign-up may have been cut off after the account was made: create the
      // missing document now (only when the server says it is missing).
      if (!userDoc.exists && !userDoc.metadata.isFromCache) {
        final user = _auth.currentUser;
        await _createUserDocument(
          uid: uid,
          email: user?.email ?? '',
          displayName: user?.displayName ?? '',
          photoURL: '',
          authProvider: 'password',
          acceptedTerms: false,
        );
      }
      final data = userDoc.data() ?? {};
      final selectedId = data['selectedMemberId'] as String?;
      if (selectedId != null && selectedId.isNotEmpty) return selectedId;

      final q = await _db
          .collection('profiles')
          .where('ownerUid', isEqualTo: uid)
          .limit(5)
          .get();
      // kind filter done here so no composite index is required.
      final selfDocs = q.docs.where((d) => d.data()['kind'] == 'self').toList();
      if (selfDocs.isEmpty) {
        return await _createSelfProfile(
          uid: uid,
          displayName: _auth.currentUser?.displayName ?? 'Me',
          email: _auth.currentUser?.email ?? '',
        );
      }
      final fallbackId = selfDocs.first.id;
      await _db.collection('users').doc(uid).update({
        'selectedMemberId': fallbackId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return fallbackId;
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    } catch (e) {
      throw AppException.unknown('Could not load profile: $e');
    }
  }

  /// Bootstraps [ProfileController] from the signed-in account at app start.
  ///
  /// Without this the app keeps whatever memberId was stored locally (e.g. a
  /// legacy `local_*` demo profile) and every Firestore write for that profile
  /// is rejected by the rules.
  Future<void> restoreSelectedProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      // A valid Firestore-backed selection is kept; only stale/legacy ids
      // (and fresh installs) are replaced.
      final current = ProfileController.instance.memberId;
      if (current != null &&
          current.isNotEmpty &&
          !current.startsWith('local_')) {
        final existing = await _db.collection('profiles').doc(current).get();
        if (existing.exists) return;
      }

      final profileId = await _loadSelectedProfileId(uid: uid);
      await _initProfileController(uid: uid, profileId: profileId);
    } catch (e) {
      debugPrint('AuthRepository: profile restore failed: $e');
    }
  }

  Future<void> _initProfileController({
    required String uid,
    required String profileId,
  }) async {
    try {
      final doc = await _db.collection('profiles').doc(profileId).get();
      final name = (doc.data()?['name'] as String?)?.trim();
      await ProfileController.instance.syncFromBackend(
        memberId: profileId,
        displayName: (name == null || name.isEmpty)
            ? (_auth.currentUser?.displayName ?? 'Me')
            : name,
        profileImageUrl: _auth.currentUser?.photoURL,
      );
    } catch (e) {
      debugPrint('AuthRepository: profile bootstrap failed: $e');
    }
  }

  /// Firebase Auth error -> typed error. The Firebase `code` is KEPT so a
  /// screen can tell "wrong password" from "too many attempts" and show the
  /// right words (it used to be dropped here).
  AppException _mapAuthException(FirebaseAuthException e) {
    final message = e.message ?? e.code;
    AppException make(AppExceptionType type) => AppException(
      type: type,
      message: message,
      code: e.code,
      originalError: e,
    );

    switch (e.code) {
      case 'invalid-email':
      case 'email-already-in-use':
      case 'operation-not-allowed':
      case 'weak-password':
      case 'wrong-password':
      case 'invalid-credential':
        return make(AppExceptionType.validation);
      case 'user-not-found':
      case 'user-disabled':
      case 'account-exists-with-different-credential':
        return make(AppExceptionType.notFound);
      case 'network-request-failed':
      case 'too-many-requests':
        return make(AppExceptionType.network);
      case 'permission-denied':
        return make(AppExceptionType.permission);
      default:
        return AppException(
          type: AppExceptionType.unknown,
          message: '${e.code}: ${e.message}',
          code: e.code,
          originalError: e,
        );
    }
  }
}
