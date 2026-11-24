import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'interaction_checker.dart';
import 'interaction_warning_data.dart';
import 'interaction_warning_screen.dart';

/// The names of the medicines a profile takes now, for the duplicate and
/// interaction check (the default reads Firestore). Throws when they cannot be
/// read.
typedef ActiveMedicineNames = Future<List<String>> Function(String profileId);

/// The active medicines of a profile, read from Firestore. Medicines that were
/// discontinued are not part of the check.
Future<List<String>> activeMedicineNamesFromFirestore(String profileId) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('profiles')
      .doc(profileId)
      .collection('medications')
      .get();
  return [
    for (final doc in snapshot.docs)
      if (doc.data()['status'] != 'archived')
        if (((doc.data()['name'] as String?) ?? '').isNotEmpty)
          doc.data()['name'] as String,
  ];
}

/// What the person chose when the other medicines could not be read.
enum _CheckChoice { retry, skip }

/// The check every new medicine goes through before it is added, whether it
/// was picked from the catalog, scanned or typed: is it already taken, and does
/// it have a known interaction with one that is taken? Each finding shows the
/// warning screen.
///
/// Returns true when the medicine may be added (nothing found, or the person
/// chose to go on anyway). If the profile's medicines cannot be read the check
/// cannot run: the person is told and chooses Try again, Continue without
/// check, or Cancel (false). It is never skipped silently.
Future<bool> runMedicineSafetyCheck(
  BuildContext context, {
  required String profileId,
  required String drugName,
  ActiveMedicineNames? read,
}) async {
  final existing = await _namesForCheck(context, profileId, read);
  if (existing == null || !context.mounted) return false;

  if (InteractionChecker.checkDuplicate(drugName, existing)) {
    final proceed = await _confirmWarning(
      context,
      InteractionWarningData.duplicate(drugName),
    );
    if (!proceed || !context.mounted) return false;
  }

  final interacting = InteractionChecker.checkInteractions(drugName, existing);
  final warning = InteractionChecker.buildWarningData(drugName, interacting);
  if (warning != null) {
    final proceed = await _confirmWarning(context, warning);
    if (!proceed || !context.mounted) return false;
  }

  return true;
}

/// Reads the medicines; null = the person cancelled after a failure.
Future<List<String>?> _namesForCheck(
  BuildContext context,
  String profileId,
  ActiveMedicineNames? read,
) async {
  final reader = read ?? activeMedicineNamesFromFirestore;
  while (true) {
    try {
      return await reader(profileId);
    } catch (e) {
      debugPrint('Medicine check: could not read medicines — $e');
      if (!context.mounted) return null;
      final choice = await showDialog<_CheckChoice>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          return AlertDialog(
            key: const Key('add-med-check-failed'),
            title: Text(l10n.addMedCheckFailedTitle),
            content: Text(l10n.addMedCheckFailedBody),
            actions: [
              TextButton(
                key: const Key('add-med-check-cancel'),
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              TextButton(
                key: const Key('add-med-check-skip'),
                onPressed: () =>
                    Navigator.pop(dialogContext, _CheckChoice.skip),
                child: Text(l10n.addMedCheckSkip),
              ),
              TextButton(
                key: const Key('add-med-check-retry'),
                onPressed: () =>
                    Navigator.pop(dialogContext, _CheckChoice.retry),
                child: Text(l10n.appErrorRetry),
              ),
            ],
          );
        },
      );
      if (choice == _CheckChoice.retry) continue;
      if (choice == _CheckChoice.skip) return const [];
      return null;
    }
  }
}

/// Shows a warning; true when the person went on anyway.
Future<bool> _confirmWarning(
  BuildContext context,
  InteractionWarningData data,
) async {
  final action = await Navigator.of(context).push<InteractionWarningAction>(
    MaterialPageRoute(builder: (_) => InteractionWarningScreen(data: data)),
  );
  return action == InteractionWarningAction.proceed;
}
