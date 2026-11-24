/// The known-interaction rules and the check against a profile's medicines
/// (see [InteractionChecker]).
library;

import 'interaction_warning_data.dart';

/// The known interactions: 'term-term' with how serious it is. A term is a
/// generic name or a class name (see the tables below). Spark-compatible: the
/// check runs on the phone.
final Map<String, InteractionSeverity> _severityMap = {
  'warfarin-aspirin': InteractionSeverity.severe,
  'warfarin-ibuprofen': InteractionSeverity.severe,
  'warfarin-naproxen': InteractionSeverity.severe,
  'warfarin-diclofenac': InteractionSeverity.severe,
  'warfarin-clopidogrel': InteractionSeverity.severe,
  'aspirin-clopidogrel': InteractionSeverity.severe,
  'aspirin-methotrexate': InteractionSeverity.severe,
  'digoxin-furosemide': InteractionSeverity.severe,
  'digoxin-amiodarone': InteractionSeverity.severe,
  'digoxin-verapamil': InteractionSeverity.severe,
  'fluoxetine-maois': InteractionSeverity.severe,
  'sertraline-maois': InteractionSeverity.severe,
  'tramadol-maois': InteractionSeverity.severe,
  'amitriptyline-maois': InteractionSeverity.severe,
  'carbamazepine-maois': InteractionSeverity.severe,
  'birth control-rifampin': InteractionSeverity.severe,
  'st johns wort-maois': InteractionSeverity.severe,
  'lithium-furosemide': InteractionSeverity.severe,
  'lithium-hydrochlorothiazide': InteractionSeverity.severe,
  'metoprolol-verapamil': InteractionSeverity.severe,
  'metoprolol-diltiazem': InteractionSeverity.severe,
  'verapamil-simvastatin': InteractionSeverity.severe,
  'diltiazem-simvastatin': InteractionSeverity.severe,
  'quinolone antibiotics-warfarin': InteractionSeverity.severe,
  'rifampin-birth control': InteractionSeverity.severe,
  'rifampin-oral contraceptives': InteractionSeverity.severe,
  'st johns wort-birth control': InteractionSeverity.severe,
  'st johns wort-oral contraceptives': InteractionSeverity.severe,
  'st johns wort-ssris': InteractionSeverity.severe,
  'st johns wort-warfarin': InteractionSeverity.severe,
  'ssris-maois': InteractionSeverity.severe,
  'ssris-tramadol': InteractionSeverity.moderate,
  'ssris-warfarin': InteractionSeverity.moderate,
  'ssris-aspirin': InteractionSeverity.moderate,
  'fluoxetine-tramadol': InteractionSeverity.moderate,
  'sertraline-tramadol': InteractionSeverity.moderate,
  'tramadol-amitriptyline': InteractionSeverity.moderate,
  'tramadol-carbamazepine': InteractionSeverity.moderate,
  'carbamazepine-valproate': InteractionSeverity.moderate,
  'carbamazepine-phenytoin': InteractionSeverity.moderate,
  'valproate-phenytoin': InteractionSeverity.moderate,
  'phenytoin-warfarin': InteractionSeverity.moderate,
  'phenytoin-birth control': InteractionSeverity.moderate,
  'valproate-warfarin': InteractionSeverity.moderate,
  'valproate-birth control': InteractionSeverity.moderate,
  'carbamazepine-birth control': InteractionSeverity.moderate,
  'carbamazepine-warfarin': InteractionSeverity.moderate,
  'metformin-furosemide': InteractionSeverity.moderate,
  'lisinopril-potassium': InteractionSeverity.moderate,
  'lisinopril-spironolactone': InteractionSeverity.moderate,
  'lisinopril-ibuprofen': InteractionSeverity.moderate,
  'lisinopril-naproxen': InteractionSeverity.moderate,
  'furosemide-lithium': InteractionSeverity.moderate,
  'furosemide-ibuprofen': InteractionSeverity.moderate,
  'furosemide-naproxen': InteractionSeverity.moderate,
  'furosemide-aspirin': InteractionSeverity.moderate,
  'hydrochlorothiazide-digoxin': InteractionSeverity.moderate,
  'hydrochlorothiazide-lithium': InteractionSeverity.moderate,
  'hydrochlorothiazide-nsaids': InteractionSeverity.moderate,
  'hydrochlorothiazide-prednisone': InteractionSeverity.moderate,
  'spironolactone-potassium': InteractionSeverity.moderate,
  'spironolactone-nsaids': InteractionSeverity.moderate,
  'potassium-nsaids': InteractionSeverity.moderate,
  'lithium-nsaids': InteractionSeverity.moderate,
  'lithium-ace inhibitors': InteractionSeverity.moderate,
  'prednisone-ibuprofen': InteractionSeverity.moderate,
  'prednisone-naproxen': InteractionSeverity.moderate,
  'prednisone-aspirin': InteractionSeverity.moderate,
  'prednisone-diabetes meds': InteractionSeverity.moderate,
  'insulin-beta blockers': InteractionSeverity.moderate,
  'insulin-sulfonylureas': InteractionSeverity.moderate,
  'metoprolol-clonidine': InteractionSeverity.moderate,
  'metoprolol-insulin': InteractionSeverity.moderate,
  'omeprazole-clopidogrel': InteractionSeverity.moderate,
  'omeprazole-digoxin': InteractionSeverity.moderate,
  'omeprazole-phenytoin': InteractionSeverity.moderate,
  'clopidogrel-fluoxetine': InteractionSeverity.moderate,
  'digoxin-hydrochlorothiazide': InteractionSeverity.moderate,
  'levothyroxine-calcium': InteractionSeverity.moderate,
  'levothyroxine-iron': InteractionSeverity.moderate,
  'levothyroxine-aluminum hydroxide': InteractionSeverity.moderate,
  'levothyroxine-omeprazole': InteractionSeverity.moderate,
  'calcium-iron': InteractionSeverity.moderate,
  'calcium-quinolone antibiotics': InteractionSeverity.moderate,
  'iron-tetracycline': InteractionSeverity.moderate,
  'iron-quinolone antibiotics': InteractionSeverity.moderate,
  'aluminum hydroxide-tetracycline': InteractionSeverity.moderate,
  'aluminum hydroxide-quinolone antibiotics': InteractionSeverity.moderate,
  'nsaids-prednisone': InteractionSeverity.moderate,
  'nsaids-diabetes meds': InteractionSeverity.moderate,
  'beta blockers-insulin': InteractionSeverity.moderate,
  'ace inhibitors-potassium': InteractionSeverity.moderate,
  'ace inhibitors-spironolactone': InteractionSeverity.moderate,
  'ace inhibitors-nsaids': InteractionSeverity.moderate,
  'birth control-carbamazepine': InteractionSeverity.moderate,
  'birth control-phenytoin': InteractionSeverity.moderate,
  'birth control-st johns wort': InteractionSeverity.moderate,
  'oral contraceptives-rifampin': InteractionSeverity.moderate,
  'oral contraceptives-carbamazepine': InteractionSeverity.moderate,
  'oral contraceptives-phenytoin': InteractionSeverity.moderate,
  'oral contraceptives-st johns wort': InteractionSeverity.moderate,
};

/// The generic names that belong to a class used in the rules above.
const Map<String, List<String>> _classMembers = {
  'ssris': [
    'fluoxetine',
    'sertraline',
    'paroxetine',
    'citalopram',
    'escitalopram',
    'fluvoxamine',
  ],
  'maois': [
    'phenelzine',
    'tranylcypromine',
    'isocarboxazid',
    'selegiline',
    'moclobemide',
  ],
  'nsaids': [
    'ibuprofen',
    'naproxen',
    'diclofenac',
    'ketorolac',
    'meloxicam',
    'indomethacin',
    'celecoxib',
  ],
  'beta blockers': [
    'metoprolol',
    'atenolol',
    'propranolol',
    'bisoprolol',
    'carvedilol',
    'nebivolol',
  ],
  'ace inhibitors': [
    'lisinopril',
    'enalapril',
    'ramipril',
    'captopril',
    'perindopril',
  ],
  'sulfonylureas': ['glimepiride', 'glipizide', 'glibenclamide', 'gliclazide'],
  'quinolone antibiotics': [
    'ciprofloxacin',
    'levofloxacin',
    'moxifloxacin',
    'ofloxacin',
  ],
  'diabetes meds': [
    'metformin',
    'insulin',
    'glimepiride',
    'glipizide',
    'glibenclamide',
    'gliclazide',
    'sitagliptin',
    'pioglitazone',
  ],
  'birth control': [
    'levonorgestrel',
    'norethindrone',
    'ethinyl estradiol',
    'drospirenone',
    'desogestrel',
    'norgestimate',
    'contraceptive',
  ],
  'oral contraceptives': [
    'levonorgestrel',
    'norethindrone',
    'ethinyl estradiol',
    'drospirenone',
    'desogestrel',
    'norgestimate',
    'contraceptive',
  ],
};

/// Brand names that stand for a generic name used in the rules.
const Map<String, String> _brands = {
  'coumadin': 'warfarin',
  'jantoven': 'warfarin',
  'ecosprin': 'aspirin',
  'disprin': 'aspirin',
  'brufen': 'ibuprofen',
  'advil': 'ibuprofen',
  'motrin': 'ibuprofen',
  'aleve': 'naproxen',
  'voltaren': 'diclofenac',
  'glucophage': 'metformin',
  'lasix': 'furosemide',
  'zestril': 'lisinopril',
  'prinivil': 'lisinopril',
  'prozac': 'fluoxetine',
  'zoloft': 'sertraline',
  'plavix': 'clopidogrel',
  'lanoxin': 'digoxin',
  'tegretol': 'carbamazepine',
  'dilantin': 'phenytoin',
  'norvasc': 'amlodipine',
  'zocor': 'simvastatin',
  'prilosec': 'omeprazole',
  'losec': 'omeprazole',
  'synthroid': 'levothyroxine',
  'euthyrox': 'levothyroxine',
  'ultram': 'tramadol',
  'lopressor': 'metoprolol',
  'rifadin': 'rifampin',
  'rifampicin': 'rifampin',
  'depakote': 'valproate',
  'epilim': 'valproate',
  'sodium valproate': 'valproate',
  'aldactone': 'spironolactone',
  'deltasone': 'prednisone',
  'cordarone': 'amiodarone',
  'calan': 'verapamil',
  'cardizem': 'diltiazem',
  'catapres': 'clonidine',
  'eskalith': 'lithium',
  'ciprobay': 'ciprofloxacin',
  'cipro': 'ciprofloxacin',
};

/// Words that say how much or in what form, not which medicine. They are left
/// out when two names are compared.
const Set<String> _noise = {
  'oral',
  'tablet',
  'tablets',
  'tab',
  'tabs',
  'capsule',
  'capsules',
  'cap',
  'caps',
  'solution',
  'suspension',
  'syrup',
  'injection',
  'injectable',
  'cream',
  'ointment',
  'drops',
  'extended',
  'release',
  'er',
  'xr',
  'sr',
  'mr',
  'dr',
  'hcl',
  'hydrochloride',
  'sulfate',
  'sulphate',
  'besylate',
  'maleate',
  'tartrate',
  'succinate',
  'mesylate',
  'film',
  'coated',
  'delayed',
};

/// Checks a medicine against the others a profile takes now: a duplicate, or
/// an interaction the rules above know about.
///
/// This is a short, hand-written list of well-known interactions. It does NOT
/// cover every interaction: no warning is not a guarantee. The screens say so,
/// and the list should be reviewed by a pharmacist.
///
/// Names are compared by what they say about the medicine: strength, form and
/// salt words are ignored ("Warfarin 5 MG Oral Tablet" is warfarin), common
/// brand names count as their generic name, and class names in the rules
/// ("NSAIDs", "SSRIs", ...) match the medicines of that class.
class InteractionChecker {
  InteractionChecker._();

  /// The rules as (term, term, severity), read once from the table above.
  static final List<(String, String, InteractionSeverity)> _rules = [
    for (final entry in _severityMap.entries)
      (entry.key.split('-').first, entry.key.split('-').last, entry.value),
  ];

  static final Set<String> _terms = {
    for (final rule in _rules) ...[rule.$1, rule.$2],
  };

  /// Letters and digits only, lower case, single spaces ("St. John's Wort" ->
  /// "st johns wort").
  static String _clean(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r"['’`.]"), '')
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// The name without strengths, forms and salt words, brands turned into the
  /// generic name: the same medicine gives the same text.
  static String baseName(String name) {
    var text = _clean(name);
    // 500mg, 5 mg, 250mg/5ml, 0.5 g, 1000 IU...
    text = text.replaceAll(
      RegExp(r'\b\d+\s*(mg|mcg|ug|g|ml|iu|units?|%)\b'),
      ' ',
    );
    text = text.replaceAll(RegExp(r'\b\d+\b'), ' ');
    final words = [
      for (final word in text.split(' '))
        if (word.isNotEmpty && !_noise.contains(word)) word,
    ];
    var base = words.join(' ');
    for (final entry in _brands.entries) {
      if (base == entry.key) return entry.value;
    }
    // A brand as the first word ("Glucophage 500 MG").
    if (words.isNotEmpty && _brands.containsKey(words.first)) {
      return [_brands[words.first]!, ...words.skip(1)].join(' ');
    }
    return base;
  }

  /// Every term of the rules this name stands for, directly, as a brand, or
  /// through a class.
  static Set<String> _termsOf(String name) {
    final text = ' ${_clean(name)} ';
    final found = <String>{};

    bool has(String term) => text.contains(' $term ');

    for (final term in _terms) {
      if (has(term)) found.add(term);
    }
    for (final entry in _brands.entries) {
      if (has(entry.key) && _terms.contains(entry.value)) {
        found.add(entry.value);
      }
    }
    // A class matches when any of its members is in the name (or was found).
    for (final entry in _classMembers.entries) {
      if (!_terms.contains(entry.key)) continue;
      for (final member in entry.value) {
        if (has(member) || found.contains(member)) {
          found.add(entry.key);
          break;
        }
      }
    }
    return found;
  }

  /// The severity of the interaction between two medicines, or null when the
  /// rules know none.
  static InteractionSeverity? _severityBetween(String a, String b) {
    final termsA = _termsOf(a);
    final termsB = _termsOf(b);
    InteractionSeverity? worst;
    for (final rule in _rules) {
      final match =
          (termsA.contains(rule.$1) && termsB.contains(rule.$2)) ||
          (termsA.contains(rule.$2) && termsB.contains(rule.$1));
      if (!match) continue;
      if (rule.$3 == InteractionSeverity.severe) {
        return InteractionSeverity.severe;
      }
      worst = InteractionSeverity.moderate;
    }
    return worst;
  }

  /// The names in [existingMeds] that [selectedDrug] interacts with.
  static List<String> checkInteractions(
    String selectedDrug,
    List<String> existingMeds,
  ) {
    return [
      for (final med in existingMeds)
        if (_severityBetween(selectedDrug, med) != null) med,
    ];
  }

  /// The most serious interaction of [drug] with any of [others] (moderate
  /// when none is known).
  static InteractionSeverity getSeverity(String drug, List<String> others) {
    var worst = InteractionSeverity.moderate;
    for (final other in others) {
      if (_severityBetween(drug, other) == InteractionSeverity.severe) {
        worst = InteractionSeverity.severe;
      }
    }
    return worst;
  }

  /// Whether [selectedDrug] is the same medicine as one in [existingMeds]
  /// (the strength, form and brand do not matter).
  static bool checkDuplicate(String selectedDrug, List<String> existingMeds) {
    final selected = baseName(selectedDrug);
    if (selected.isEmpty) return false;
    return existingMeds.any((med) => baseName(med) == selected);
  }

  /// The warning for [selectedDrug] and the medicines it interacts with
  /// (null when there are none).
  static InteractionWarningData? buildWarningData(
    String selectedDrug,
    List<String> interactingMeds,
  ) {
    if (interactingMeds.isEmpty) return null;

    return InteractionWarningData(
      kind: InteractionWarningKind.interaction,
      severity: getSeverity(selectedDrug, interactingMeds),
      drugName: selectedDrug,
      others: interactingMeds,
    );
  }
}
