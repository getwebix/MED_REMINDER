/// Which features Free, Solo Pro and Family Pro include (the Compare plans
/// matrix). Only stable ids live here; the words come from the app language.
///
/// Column order = availability list order: [free, solo, family].
library;

class CompareGroup {
  const CompareGroup({required this.id, required this.featureIds});

  final String id;
  final List<String> featureIds;
}

class ComparePlansData {
  ComparePlansData._();

  /// Plan column ids in display order (Free / Solo / Family).
  static const List<String> columnIds = ['free', 'solo', 'family'];

  /// Feature groups (display order).
  static const List<CompareGroup> groups = [
    CompareGroup(id: 'daily', featureIds: ['unlimitedMeds', 'adherence']),
    CompareGroup(
      id: 'clinical',
      featureIds: [
        'interactions',
        'inventory',
        'doctorTools',
        'reports',
        'healthSync',
      ],
    ),
    CompareGroup(
      id: 'family',
      featureIds: ['familyLinking', 'missedDose', 'familyDashboard'],
    ),
  ];

  /// Feature availability per column: [free, solo, family].
  static const Map<String, List<bool>> availability = {
    'unlimitedMeds': [true, true, true],
    'adherence': [true, true, true],
    'interactions': [false, true, true],
    'inventory': [false, true, true],
    'doctorTools': [false, true, true],
    'reports': [false, true, true],
    'healthSync': [false, true, true],
    'familyLinking': [false, false, true],
    'missedDose': [false, false, true],
    'familyDashboard': [false, false, true],
  };

  /// Whether [featureId] is in plan column [columnIndex].
  static bool isAvailable(String featureId, int columnIndex) {
    return availability[featureId]?[columnIndex] ?? false;
  }
}
