import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/account_deletion_policy.dart';
import '../../core/account_deletion_summary.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/services/account_deletion_service.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/firebase_subscription_repository.dart';

/// A way the person can sign in to this account.
enum SignInMethod { password, google, apple }

/// Everything the Account screen reads and does outside itself. The real
/// source uses Firebase; tests use a fake.
abstract class AccountSource {
  /// The name of the account (not of a family member's profile).
  String get name;

  /// The sign-in email (null or empty: none on file).
  String? get email;

  bool get emailVerified;

  /// The ways of signing in that this account really has.
  Set<SignInMethod> get methods;

  /// Saves the account name (throws on failure).
  Future<void> saveName(String name);

  /// Sends the password reset email (throws on failure).
  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Opens the store page where the subscription is managed.
  Future<void> openStore();

  // Account deletion (7-day grace period).
  ValueListenable<DeletionStatus> get deletionStatus;
  void refreshDeletion();
  Future<DeletionSummary?> loadDeletionSummary();
  Future<void> requestDeletion();
  Future<void> cancelDeletion();
}

/// The real source.
class FirebaseAccountSource implements AccountSource {
  const FirebaseAccountSource();

  AuthRepository get _auth => AuthRepository.instance;
  AccountDeletionService get _deletion => AccountDeletionService.instance;

  @override
  String get name {
    final fromAccount = _auth.currentUser?.displayName?.trim() ?? '';
    return fromAccount.isNotEmpty
        ? fromAccount
        : ProfileController.instance.displayName;
  }

  @override
  String? get email => _auth.currentEmail;

  @override
  bool get emailVerified => _auth.currentUser?.emailVerified ?? false;

  @override
  Set<SignInMethod> get methods {
    final user = _auth.currentUser;
    if (user == null) return const {};
    return {
      for (final info in user.providerData)
        switch (info.providerId) {
          'password' => SignInMethod.password,
          'google.com' => SignInMethod.google,
          'apple.com' => SignInMethod.apple,
          _ => null,
        },
    }.whereType<SignInMethod>().toSet();
  }

  @override
  Future<void> saveName(String name) async {
    final previous = this.name;
    // Updates the sign-in account and users/{uid}.
    await _auth.updateDisplayName(displayName: name);
    // The selected profile carries the same name only when it is the
    // account's own profile: a family member's profile is left alone.
    if (ProfileController.instance.displayName == previous) {
      await ProfileController.instance.updateDisplayName(name);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> openStore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseSubscriptionRepository.instance.cancelSubscription(uid);
  }

  @override
  ValueListenable<DeletionStatus> get deletionStatus => _deletion.status;

  @override
  void refreshDeletion() {
    _deletion.refresh();
  }

  @override
  Future<DeletionSummary?> loadDeletionSummary() => _deletion.loadSummary();

  @override
  Future<void> requestDeletion() async {
    await _deletion.request();
  }

  @override
  Future<void> cancelDeletion() async {
    await _deletion.cancel();
  }
}
