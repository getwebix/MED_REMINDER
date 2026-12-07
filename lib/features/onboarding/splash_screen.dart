import 'dart:async';
import 'dart:math' as math;

import '../../config/remote_config_service.dart';
import '../../core/account_setup.dart';
import '../../core/app_gate.dart';
import '../../core/constants/app_colors.dart';
import '../../repositories/auth_repository.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/welcome_seen.dart';
import '../../l10n/app_localizations.dart';
import 'app_blocked_screen.dart';
import 'post_auth_router.dart';
import 'signed_out_start.dart';

/// The first screen. It waits for Firebase Auth and then opens:
///   - the update / maintenance screen when Remote Config says so,
///   - the app for a signed-in user,
///   - the welcome slides the first time, Log In after that.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.authChanges, this.signedOutPage});

  /// For tests: the auth stream (default: Firebase).
  @visibleForTesting
  final Stream<User?>? authChanges;

  /// For tests: what a signed-out person sees.
  @visibleForTesting
  final Future<Widget> Function()? signedOutPage;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription<User?>? _authSubscription;
  bool _hasNavigated = false;

  /// The splash stays at least this long.
  static const Duration _brandingDelay = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _listenToAuthState();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _listenToAuthState() {
    final changes =
        widget.authChanges ?? AuthRepository.instance.authStateChanges;
    _authSubscription = changes.listen(
      _onAuthStateChanged,
      onError: (Object error) {
        // Treated as signed out.
        debugPrint('⚠️ Auth state stream error: $error');
        _navigateSignedOut();
      },
    );
  }

  void _onAuthStateChanged(User? user) {
    if (_hasNavigated) return;

    // Wait for branding duration, then route based on auth state
    Timer(_brandingDelay, () {
      if (!mounted || _hasNavigated) return;

      // M13: Remote Config gate (force update / maintenance) comes first.
      final gate = RemoteConfigService.instance.gateStatus;
      if (gate != AppGateStatus.ok) {
        debugPrint('🔒 App gate: $gate → blocked screen');
        _hasNavigated = true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => AppBlockedScreen(status: gate)),
        );
        return;
      }

      if (user != null &&
          needsEmailVerification(
            emailVerified: user.emailVerified,
            providers: user.providerData.map((p) => p.providerId),
          )) {
        debugPrint('🔥 Auth state: e-mail not verified');
        AuthRepository.instance.signOut();
        _navigateSignedOut();
      } else if (user != null) {
        debugPrint('🔥 Auth state: user signed in');
        _navigateToDashboard(user.uid);
      } else {
        debugPrint('🔥 Auth state: no user');
        _navigateSignedOut();
      }
    });
  }

  Future<void> _navigateToDashboard(String uid) async {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    // Someone already uses this phone: no welcome slides after signing out.
    await WelcomeSeen.mark();

    // The app, or the legal re-consent screen first.
    final home = await resolvePostAuthHome(uid);
    if (!mounted) return;

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => home));
  }

  Future<void> _navigateSignedOut() async {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final page = await (widget.signedOutPage ?? signedOutStart)();
    if (!mounted) return;

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Centred when there is room, scrolls when there is not.
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: box.maxHeight,
                minWidth: box.maxWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),

                  // Logo card
                  Center(
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Image.asset(
                          'assets/images/med_reminder_logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.shield_rounded,
                                size: 72,
                                color: AppColors.brandTeal,
                              ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Tagline
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      l10n.splashTagline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandTeal,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const _LoadingDots(),

                  const SizedBox(height: 48),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                    child: Text(
                      l10n.splashFooter,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.permissionsSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three dots that bounce one after another.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final phase = (_controller.value + i / 3) % 1.0;
            final wave = math.sin(phase * math.pi);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Opacity(
                opacity: 0.3 + 0.7 * wave,
                child: Transform.translate(
                  offset: Offset(0, -6 * wave),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.brandTeal,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
