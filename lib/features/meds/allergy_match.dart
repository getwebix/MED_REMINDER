import 'interaction_checker.dart';

/// Whether a medicine is one the person is allergic to, by NAME.
///
/// A name matches when it says the same medicine once strengths, forms and
/// salt words are left out, and brand names count as their generic name
/// ("Aspirin 81 MG Oral Tablet" matches an allergy to "Aspirin"; "Glucophage"
/// matches "metformin"), or when all the words of the shorter name are in the
/// longer one ("Penicillin" matches "Penicillin V Potassium").
///
/// It does NOT know families of medicines: an allergy to penicillin does not
/// match amoxicillin. The screens say so; the person's doctor or pharmacist
/// knows the related medicines.
class AllergyMatcher {
  AllergyMatcher._();

  /// Whether [medicine] is the same as the allergen [allergen].
  static bool matches(String allergen, String medicine) {
    final a = InteractionChecker.baseName(allergen);
    final m = InteractionChecker.baseName(medicine);
    if (a.isEmpty || m.isEmpty) return false;
    if (a == m) return true;

    final aWords = a.split(' ').toSet();
    final mWords = m.split(' ').toSet();
    final shorter = aWords.length <= mWords.length ? aWords : mWords;
    final longer = identical(shorter, aWords) ? mWords : aWords;

    // Very short words ("a", "of") would match almost anything.
    if (shorter.any((w) => w.length < 3)) return a == m;
    return shorter.every(longer.contains);
  }

  /// The allergens (as the person wrote them) that [medicine] matches.
  static List<String> matching(Iterable<String> allergens, String medicine) {
    return [
      for (final allergen in allergens)
        if (allergen.trim().isNotEmpty && matches(allergen, medicine))
          allergen.trim(),
    ];
  }
}
