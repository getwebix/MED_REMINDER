/// The pharmacies of a profile: profiles/{memberId}/pharmacies/{pharmacyId}.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class Pharmacy {
  final String id;
  final String memberId;
  final String name;
  final String phone;
  final String? address;
  final bool isPrimary;
  final List<String> linkedMedicationIds;
  final List<Map<String, dynamic>>?
  openingHours; // [{label, openTime, closeTime, isClosed}, ...]
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Pharmacy({
    required this.id,
    required this.memberId,
    required this.name,
    required this.phone,
    this.address,
    required this.isPrimary,
    required this.linkedMedicationIds,
    this.openingHours,
    this.createdAt,
    this.updatedAt,
  });

  factory Pharmacy.fromMap(String id, Map<String, dynamic> data) {
    final hours = (data['openingHours'] as List?)
        ?.map(
          (h) => {
            'label': h['label'] as String?,
            'openTime': h['openTime'] as String?,
            'closeTime': h['closeTime'] as String?,
            'isClosed': h['isClosed'] as bool?,
          },
        )
        .toList();

    return Pharmacy(
      id: id,
      memberId: data['memberId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String?,
      isPrimary: data['isPrimary'] as bool? ?? false,
      linkedMedicationIds:
          ((data['linkedMedicationIds'] as List?)
              ?.map((m) => m as String?)
              .where((m) => m != null)
              .map((m) => m!)
              .toList() ??
          []),
      openingHours: hours,
      createdAt: _asDate(data['createdAt']),
      updatedAt: _asDate(data['updatedAt']),
    );
  }

  /// Firestore gives a [Timestamp] (a server time written with
  /// `FieldValue.serverTimestamp()`); older data may hold a [DateTime] or text.
  /// Anything else is not a date (null), never a crash that breaks the list.
  static DateTime? _asDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Map<String, dynamic> toMap() {
    final hours = openingHours
        ?.map(
          (h) => {
            'label': h['label'],
            'openTime': h['openTime'],
            'closeTime': h['closeTime'],
            'isClosed': h['isClosed'],
          },
        )
        .toList();

    return {
      'id': id,
      'memberId': memberId,
      'name': name,
      'phone': phone,
      'address': address,
      'isPrimary': isPrimary,
      'linkedMedicationIds': linkedMedicationIds,
      'openingHours': hours,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Pharmacy copyWith({
    String? id,
    String? memberId,
    String? name,
    String? phone,
    String? address,
    bool? isPrimary,
    List<String>? linkedMedicationIds,
    List<Map<String, dynamic>>? openingHours,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Pharmacy(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isPrimary: isPrimary ?? this.isPrimary,
      linkedMedicationIds: linkedMedicationIds ?? this.linkedMedicationIds,
      openingHours: openingHours ?? this.openingHours,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PharmacyRepository {
  PharmacyRepository._();
  static final PharmacyRepository instance = PharmacyRepository._();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _pharmaciesRef(String memberId) =>
      _firestore.collection('profiles').doc(memberId).collection('pharmacies');

  /// Watch all pharmacies for a member (realtime stream).
  Stream<List<Pharmacy>> watchPharmacies(String memberId) {
    return _pharmaciesRef(memberId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Pharmacy.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  /// One-time fetch of all pharmacies for a member.
  Future<List<Pharmacy>> getPharmacies(String memberId) async {
    final snapshot = await _pharmaciesRef(memberId).get();
    return snapshot.docs
        .map((doc) => Pharmacy.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Which `isPrimary` flags have to change so that only [chosenId] is the
  /// primary one. [chosenId] itself is always included.
  static Map<String, bool> primaryChanges(
    List<Pharmacy> existing,
    String chosenId,
  ) => {
    for (final p in existing)
      if (p.isPrimary && p.id != chosenId) p.id: false,
    chosenId: true,
  };

  /// Adds a pharmacy and returns its id. With [makePrimary] the others stop
  /// being primary in the same write, so a save that waits for the connection
  /// cannot leave two primaries or lose the choice.
  Future<String> createPharmacy(
    String memberId,
    Pharmacy pharmacy, {
    List<Pharmacy> existing = const [],
    bool makePrimary = false,
  }) async {
    final ref = _pharmaciesRef(memberId).doc();
    final batch = _firestore.batch();
    batch.set(
      ref,
      pharmacy
          .copyWith(
            memberId: memberId,
            isPrimary: makePrimary || pharmacy.isPrimary,
          )
          .toMap(),
    );
    if (makePrimary) {
      for (final change in primaryChanges(existing, ref.id).entries) {
        if (change.key == ref.id) continue;
        batch.update(_pharmaciesRef(memberId).doc(change.key), {
          'isPrimary': change.value,
        });
      }
    }
    await batch.commit();
    return ref.id;
  }

  /// Changes a pharmacy; with [makePrimary], in the same write, it becomes the
  /// only primary one.
  Future<void> updatePharmacy(
    String memberId,
    String pharmacyId,
    Map<String, dynamic> data, {
    List<Pharmacy> existing = const [],
    bool makePrimary = false,
  }) async {
    final batch = _firestore.batch();
    batch.update(_pharmaciesRef(memberId).doc(pharmacyId), {
      ...data,
      if (makePrimary) 'isPrimary': true,
    });
    if (makePrimary) {
      for (final change in primaryChanges(existing, pharmacyId).entries) {
        if (change.key == pharmacyId) continue;
        batch.update(_pharmaciesRef(memberId).doc(change.key), {
          'isPrimary': change.value,
        });
      }
    }
    await batch.commit();
  }
}
