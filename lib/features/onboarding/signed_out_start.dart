import 'package:flutter/widgets.dart';

import '../../core/welcome_seen.dart';
import '../auth/login_screen.dart';
import 'onboarding_screen.dart';

/// Where a signed-out person starts: the welcome slides (then Create Account)
/// the first time on this phone, Log In after that.
Future<Widget> signedOutStart() async =>
    await WelcomeSeen.read() ? const LoginScreen() : const OnboardingScreen();
