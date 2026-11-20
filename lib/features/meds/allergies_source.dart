import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_exception.dart';
import 'allergies_data.dart';

/// Where the Allergies screen gets its data from and saves it to. A seam, so
/// the screen can be tested without Firebase.
abstract class AllergiesSource {
  /// The allergies of [profileId], newest first, live.
  Stream<List<AllergyRecord>> watch(String profileId);

  /// Creates an allergy ([id] null) or changes an existing one.
  Future<void> save({
    required String profileId,
    String? id,
    required String name,
    required AllergyCategory category,
    required AllergySeverity severity,
    required String symptoms,
  });

  Future<void> remove({required String profileId, required String id});
}

/// The real source: `profiles/{profileId}/allergies` in Firestore.
class FirebaseAllergiesSource implements AllergiesSource {
  FirebaseAllergiesSource({
    FirebaseFirestore? firestore,
    DateTime Function()? now,
  }) : _firestore = firestore,
       _now = now ?? DateTime.now;

  final FirebaseFirestore? _firestore;
  final DateTime Function() _now;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String profileId) =>
      _db.collection('profiles').doc(profileId).collection('allergies');

  @override
  Stream<List<AllergyRecord>> watch(String profileId) {
    return _collection(profileId).snapshots().map((snapshot) {
      final records = [
        for (final doc in snapshot.docs)
          AllergyRecord.fromMap(doc.id, doc.data(), now: _now),
      ];
      records.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      return records;
    });
  }

  @override
  Future<void> save({
    required String profileId,
    String? id,
    required String name,
    required AllergyCategory category,
    required AllergySeverity severity,
    required String symptoms,
  }) async {
    final fields = {
      'name': name,
      'category': category.name,
      'severity': severity.name,
      'symptoms': symptoms,
    };
    try {
      if (id == null) {
        await _collection(profileId)
            .add({...fields, 'addedAt': FieldValue.serverTimestamp()});
      } else {
        await _collection(profileId)
            .doc(id)
            .update({...fields, 'updatedAt': FieldValue.serverTimestamp()});
      }
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    }
  }

  @override
  Future<void> remove({required String profileId, required String id}) async {
    try {
      await _collection(profileId).doc(id).delete();
    } on FirebaseException catch (e) {
      throw AppException.fromFirebaseException(e);
    }
  }
}
