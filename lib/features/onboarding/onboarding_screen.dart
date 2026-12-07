import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/welcome_seen.dart';
import '../../l10n/app_localizations.dart';
import '../auth/signup_screen.dart';

/// The welcome slides, shown the first time on this phone.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.signUpBuilder});

  /// For tests: what Skip / Get Started opens (default: Create Account).
  @visibleForTesting
  final WidgetBuilder? signUpBuilder;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _precacheDone = false;

  static const List<String> _images = [
    'assets/images/onboarding_1.jpg',
    'assets/images/onboarding_2.jpg',
    'assets/images/onboarding_3.jpg',
    'assets/images/onboarding_4.jpg',
  ];

  /// Title and text of slide [i] in the app language.
  (String, String) _words(AppLocalizations l10n, int i) => switch (i) {
    0 => (l10n.onboardTitle1, l10n.onboardBody1),
    1 => (l10n.onboardTitle2, l10n.onboardBody2),
    2 => (l10n.onboardTitle3, l10n.onboardBody3),
    _ => (l10n.onboardTitle4, l10n.onboardBody4),
  };

  bool get _isLastPage => _currentPage == _images.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_precacheDone) return;

    _precacheDone = true;

    for (final image in _images) {
      precacheImage(AssetImage(image), context);
    }

    precacheImage(
      const AssetImage('assets/images/med_reminder_logo.png'),
      context,
    );

    for (final asset in [
      'assets/images/signup_pill1.jpg',
      'assets/images/signup_pill2.jpg',
      'assets/images/signup_pill3.jpg',
    ]) {
      precacheImage(AssetImage(asset), context);
    }
  }

  bool _leaving = false;

  Future<void> _goToSignup() async {
    if (_leaving) return;
    _leaving = true;
    final navigator = Navigator.of(context);
    await WelcomeSeen.mark();
    if (!mounted) return;
    navigator.pushReplacement(
      MaterialPageRoute(
        builder: widget.signUpBuilder ?? (_) => const SignupScreen(),
      ),
    );
  }

  void _nextPage() {
    if (_isLastPage) {
      _goToSignup();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);

          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          final double topSafe = media.padding.top;
          final double bottomSafe = media.padding.bottom;

          // =====================================================
          // DEVICE
          // =====================================================

          final bool landscape = width > height;

          final double shortestSide = math.min(width, height);

          final bool tablet = shortestSide >= 600;
          final bool largeTablet = shortestSide >= 800;

          final bool compactPhone = !tablet && height < 700;

          // =====================================================
          // HERO
          // =====================================================

          final double heroWidth = width;

          double heroHeight;

          if (tablet) {
            if (landscape) {
              heroHeight = height * 0.58;
            } else {
              heroHeight = height * 0.54;
            }
          } else if (compactPhone) {
            heroHeight = height * 0.43;
          } else {
            heroHeight = height * 0.48;
          }

          if (!tablet) {
            heroHeight = heroHeight.clamp(230.0, 440.0);
          }

          // =====================================================
          // TEXT
          // =====================================================

          final double titleSize = largeTablet
              ? 38
              : tablet
              ? 34
              : compactPhone
              ? 24
              : 28;

          final double subtitleSize = largeTablet
              ? 19
              : tablet
              ? 17
              : compactPhone
              ? 14
              : 15.5;

          // =====================================================
          // TEXT WIDTH
          // =====================================================

          final double titleMaxWidth;

          final double subtitleMaxWidth;

          if (largeTablet) {
            titleMaxWidth = math.min(width * 0.72, 800);
            subtitleMaxWidth = math.min(width * 0.70, 720);
          } else if (tablet) {
            titleMaxWidth = math.min(width * 0.78, 680);
            subtitleMaxWidth = math.min(width * 0.72, 620);
          } else {
            titleMaxWidth = width - 40;
            subtitleMaxWidth = math.min(width - 48, 430);
          }

          // =====================================================
          // BUTTON
          // =====================================================

          final double buttonWidth;

          if (largeTablet) {
            buttonWidth = math.min(width * 0.55, 620);
          } else if (tablet) {
            buttonWidth = math.min(width * 0.65, 560);
          } else {
            buttonWidth = width - 48;
          }

          final double buttonHeight = largeTablet
              ? 64
              : tablet
              ? 60
              : compactPhone
              ? 50
              : 56;

          // =====================================================
          // OVERLAY
          // =====================================================

          final double horizontalMargin = largeTablet
              ? 40
              : tablet
              ? 32
              : 20;

          final double overlayTop = topSafe + (tablet ? 18 : 14);

          // =====================================================
          // SPACING
          // =====================================================

          final double dotsGap = tablet ? 10 : 7;

          final double titleGap = largeTablet
              ? 26
              : tablet
              ? 22
              : compactPhone
              ? 13
              : 20;

          final double subtitleGap = tablet ? 14 : 11;

          return Stack(
            children: [
              // =================================================
              // PAGES
              // =================================================
              PageView.builder(
                controller: _pageController,
                itemCount: _images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final (title, subtitle) = _words(l10n, index);

                  return Column(
                    children: [
                      // ==========================================
                      // HERO IMAGE
                      // ==========================================

                      SizedBox(
                        width: heroWidth,
                        height: heroHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            // ====================================
                            // IMAGE
                            // ====================================

                            Image.asset(
                              _images[index],
                              width: heroWidth,
                              height: heroHeight,

                              fit: BoxFit.cover,

                              alignment: Alignment.center,

                              filterQuality: FilterQuality.medium,

                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.primaryLight,
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.medication_rounded,
                                    color: AppColors.primary,
                                    size: tablet ? 120 : 90,
                                  ),
                                );
                              },
                            ),

                            // ====================================
                            // BOTTOM FADE
                            // ====================================
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: -4,
                              height: largeTablet
                                  ? 160
                                  : tablet
                                  ? 135
                                  : 100,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const [0.0, 0.48, 0.82, 1.0],
                                      colors: [
                                        AppColors.background.withValues(
                                          alpha: 0,
                                        ),
                                        AppColors.background.withValues(
                                          alpha: 0.35,
                                        ),
                                        AppColors.background.withValues(
                                          alpha: 0.94,
                                        ),
                                        AppColors.background,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              SizedBox(height: dotsGap),

                              // Position marker; swipe or Next moves between slides.
                              Semantics(
                                label: l10n.onboardPage(
                                  index + 1,
                                  _images.length,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(_images.length, (i) {
                                    final active = i == _currentPage;
                                    final dot = largeTablet
                                        ? 11.0
                                        : tablet
                                        ? 9.0
                                        : 8.0;

                                    return AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      curve: Curves.easeOut,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: tablet ? 5 : 4,
                                      ),
                                      width: active ? dot * 3.4 : dot,
                                      height: dot,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppColors.primary
                                            : AppColors.dotInactive,
                                        borderRadius: BorderRadius.circular(
                                          100,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),

                              SizedBox(height: titleGap),

                              // ==========================================
                              // TITLE
                              // ==========================================
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: titleMaxWidth,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: titleSize,
                                      height: 1.1,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.8,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: subtitleGap),

                              // ==========================================
                              // SUBTITLE
                              // ==========================================
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: subtitleMaxWidth,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    subtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textTeal,
                                      fontSize: subtitleSize,
                                      height: 1.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ==========================================
                      // BUTTON
                      // ==========================================
                      SafeArea(
                        top: false,
                        minimum: EdgeInsets.only(
                          bottom: math.max(tablet ? 20 : 12, bottomSafe),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: buttonWidth,
                            maxWidth: buttonWidth,
                            minHeight: buttonHeight,
                          ),
                          child: ElevatedButton(
                            key: const Key('onboard-next'),
                            onPressed: _nextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: AppColors.primaryDark.withValues(
                                alpha: 0.22,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  tablet ? 18 : 15,
                                ),
                              ),
                            ),
                            // The arrow follows the text direction.
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    _isLastPage
                                        ? l10n.onboardStart
                                        : l10n.onboardNext,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: largeTablet
                                          ? 20
                                          : tablet
                                          ? 18
                                          : 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              // =================================================
              // BRAND
              // =================================================
              PositionedDirectional(
                top: overlayTop,
                start: horizontalMargin,
                child: Container(
                  height: largeTablet
                      ? 58
                      : tablet
                      ? 52
                      : 47,
                  constraints: BoxConstraints(maxWidth: width * 0.55),
                  padding: EdgeInsets.symmetric(
                    horizontal: largeTablet
                        ? 20
                        : tablet
                        ? 18
                        : 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/med_reminder_logo.png',
                        width: largeTablet
                            ? 31
                            : tablet
                            ? 27
                            : 24,
                        height: largeTablet
                            ? 31
                            : tablet
                            ? 27
                            : 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.medical_services_rounded,
                            color: AppColors.primary,
                            size: tablet ? 27 : 24,
                          );
                        },
                      ),
                      SizedBox(width: tablet ? 11 : 9),
                      Flexible(
                        child: Text(
                          'MedRemind',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: largeTablet
                                ? 20
                                : tablet
                                ? 17
                                : 15.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // =================================================
              // SKIP
              // =================================================
              PositionedDirectional(
                top: overlayTop + 1,
                end: horizontalMargin,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const Key('onboard-skip'),
                    onTap: _goToSignup,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: largeTablet ? 48 : 45,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: largeTablet
                            ? 21
                            : tablet
                            ? 18
                            : 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          l10n.onboardSkip,
                          style: TextStyle(
                            color: AppColors.textTeal,
                            fontSize: largeTablet
                                ? 17
                                : tablet
                                ? 15
                                : 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
