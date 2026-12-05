import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/reminder_scheduler.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/onboarding_header.dart';
import 'family_setup_screen.dart';

/// Profile setup, step 2 of 3: asks for the notification permission.
///
/// Allow shows the phone's own prompt. When it is granted the setup goes on;
/// when it is refused the screen says plainly that the reminders will not
/// sound (and where to change it) before the user goes on, instead of moving
/// on as if nothing happened. "Not now" goes on without asking.
///
/// [requestPermission] and [onContinue] are for tests (null = the real prompt
/// and the next setup screen).
class NotificationSetupScreen extends StatefulWidget {
  const NotificationSetupScreen({
    super.key,
    this.requestPermission,
    this.onContinue,
  });

  /// Asks the system; true when notifications are allowed.
  final Future<bool> Function()? requestPermission;

  /// Goes on to the next setup step.
  final VoidCallback? onContinue;

  @override
  State<NotificationSetupScreen> createState() =>
      _NotificationSetupScreenState();
}

class _NotificationSetupScreenState extends State<NotificationSetupScreen> {
  bool _isRequesting = false;

  /// null = not asked yet.
  bool? _granted;
  bool _failed = false;

  void _goOn() {
    final callback = widget.onContinue;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FamilySetupScreen()));
  }

  Future<void> _allow() async {
    if (_isRequesting) return;
    setState(() {
      _isRequesting = true;
      _failed = false;
    });

    try {
      final ask =
          widget.requestPermission ??
          ReminderScheduler.instance.requestPermissions;
      final granted = await ask();
      if (!mounted) return;
      setState(() {
        _granted = granted;
        _isRequesting = false;
      });
      if (granted) _goOn();
    } catch (e) {
      debugPrint('NotificationSetup: permission request failed — $e');
      if (!mounted) return;
      setState(() {
        _isRequesting = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 700;
    final titleSize = isCompact ? 22.0 : 26.0;
    final subtitleSize = isCompact ? 13.5 : 14.5;
    final refused = _granted == false;

    final benefits = <(IconData, String)>[
      (Icons.alarm_rounded, l10n.nsBenefitDose),
      (Icons.medical_services_rounded, l10n.nsBenefitRefill),
      (Icons.event_available_rounded, l10n.nsBenefitAppointment),
      (Icons.notifications_active_rounded, l10n.nsBenefitRepeat),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OnboardingHeader(
                    step: 2,
                    totalSteps: 3,
                    onBack: () => Navigator.of(context).maybePop(),
                    onSkip: _goOn,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                'assets/images/notification.png',
                                width: screenHeight * 0.26,
                                height: screenHeight * 0.26,
                                fit: BoxFit.cover,
                                cacheWidth: 600,
                                excludeFromSemantics: true,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: screenHeight * 0.26,
                                      height: screenHeight * 0.26,
                                      color: AppColors.primaryLight,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.notifications_active_rounded,
                                        size: 64,
                                        color: AppColors.formAccent,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.nsTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.nsSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: subtitleSize,
                              height: 1.5,
                              color: AppColors.formSubtitle,
                            ),
                          ),
                          SizedBox(height: isCompact ? 14 : 20),
                          for (final (icon, text) in benefits)
                            _BenefitRow(icon: icon, text: text),
                          SizedBox(height: isCompact ? 10 : 16),
                          if (refused || _failed)
                            _Notice(
                              key: const Key('ns-notice'),
                              text: refused ? l10n.nsDenied : l10n.nsFailed,
                            )
                          else
                            _Notice(text: l10n.nsHint),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (refused)
                    CustomButton.classic(
                      label: l10n.hpContinue,
                      trailingIcon: Icons.arrow_forward,
                      radius: 16,
                      elevation: 0,
                      onPressed: _goOn,
                    )
                  else
                    CustomButton.classic(
                      label: l10n.nsAllow,
                      radius: 16,
                      elevation: 0,
                      onPressed: _isRequesting ? null : _allow,
                    ),
                  if (!refused)
                    TextButton(
                      key: const Key('ns-not-now'),
                      onPressed: _isRequesting ? null : _goOn,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 48),
                      ),
                      child: Text(
                        l10n.nsNotNow,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.formAccent,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A benefit: icon badge and text.
class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).height < 700;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 1),
            decoration: const BoxDecoration(
              color: AppColors.formAccent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 13, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: isCompact ? 13.5 : 15,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The yellow note at the bottom (a hint, or what the refusal means).
class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.hintBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: AppColors.hintAccent,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(14),
                  bottomStart: Radius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.warning_amber_rounded,
              size: 22,
              color: AppColors.hintAccent,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppColors.hintText,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
