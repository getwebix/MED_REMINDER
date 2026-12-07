/// Reads a profile's allergies for the medicine safety check.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/allergy.dart';

class AllergyRepository {
  AllergyRepository._();
  static final AllergyRepository instance = AllergyRepository._();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _allergiesRef(String memberId) =>
      _firestore.collection('profiles').doc(memberId).collection('allergies');

  /// One-time fetch of all allergies for a member.
  Future<List<Allergy>> getAllergies(String memberId) async {
    final snapshot = await _allergiesRef(memberId).get();
    return snapshot.docs
        .map((doc) => Allergy.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// The names of all allergies of the profile. Throws when they cannot be
  /// read: a caller that checks medicines must not take that for "none".
  Future<List<String>> allergenNames(String memberId) async {
    final allergies = await getAllergies(memberId);
    return [for (final a in allergies) a.name];
  }
}
