import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../repositories/allergy_repository.dart';
import 'allergy_match.dart';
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

/// The names of the allergies of a profile, for the allergy check (the default
/// reads Firestore). Throws when they cannot be read.
typedef AllergenNames = Future<List<String>> Function(String profileId);

/// The allergies of a profile, read from Firestore.
Future<List<String>> allergenNamesFromFirestore(String profileId) {
  return AllergyRepository.instance.allergenNames(profileId);
}

/// What the person chose when the other medicines could not be read.
enum _CheckChoice { retry, skip }

/// The check every new medicine goes through before it is added, whether it
/// was picked from the catalog, scanned or typed: does its name match an
/// allergy on file, is it already taken, and does it have a known interaction
/// with one that is taken? Each finding shows the warning screen.
///
/// Returns true when the medicine may be added (nothing found, or the person
/// chose to go on anyway). If the profile's medicines or allergies cannot be
/// read the check cannot run: the person is told and chooses Try again,
/// Continue without check, or Cancel (false). It is never skipped silently.
Future<bool> runMedicineSafetyCheck(
  BuildContext context, {
  required String profileId,
  required String drugName,
  ActiveMedicineNames? read,
  AllergenNames? allergens,
}) async {
  final facts = await _factsForCheck(context, profileId, read, allergens);
  if (facts == null || !context.mounted) return false;
  final existing = facts.medicines;

  final matched = AllergyMatcher.matching(facts.allergens, drugName);
  if (matched.isNotEmpty) {
    final proceed = await _confirmWarning(
      context,
      InteractionWarningData.allergy(drugName, matched),
    );
    if (!proceed || !context.mounted) return false;
  }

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

/// What the check works from.
typedef _Facts = ({List<String> medicines, List<String> allergens});

/// Reads the medicines and the allergies; null = the person cancelled after a
/// failure.
Future<_Facts?> _factsForCheck(
  BuildContext context,
  String profileId,
  ActiveMedicineNames? read,
  AllergenNames? allergens,
) async {
  final medicineReader = read ?? activeMedicineNamesFromFirestore;
  final allergenReader = allergens ?? allergenNamesFromFirestore;
  while (true) {
    try {
      return (
        medicines: await medicineReader(profileId),
        allergens: await allergenReader(profileId),
      );
    } catch (e) {
      debugPrint('Medicine check: could not read medicines or allergies — $e');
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
      if (choice == _CheckChoice.skip) {
        return (medicines: const <String>[], allergens: const <String>[]);
      }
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
