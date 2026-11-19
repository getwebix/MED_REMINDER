import '../../models/medication.dart';

/// The search of the Meds list.
///
/// A medicine matches when EVERY word typed is found in its name or strength
/// (any case, any order), so "metformin 500" finds "Metformin" with strength
/// "500mg", and extra spaces do not matter. An empty search matches all.
class MedsListFilter {
  MedsListFilter._();

  static List<String> words(String query) {
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  static bool matches(Medication medication, String query) {
    final needed = words(query);
    if (needed.isEmpty) return true;

    final haystack = '${medication.name} ${medication.strength ?? ''}'
        .toLowerCase();
    return needed.every(haystack.contains);
  }

  static List<Medication> apply(List<Medication> medications, String query) {
    if (words(query).isEmpty) return medications;
    return medications.where((m) => matches(m, query)).toList();
  }
}
