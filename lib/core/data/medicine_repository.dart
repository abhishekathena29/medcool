import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medcool/core/models/medicine.dart';

abstract class MedicineRepository {
  Stream<List<Medicine>> watchMedicinesForUser(String userId);

  Future<void> upsertMedicine(Medicine medicine);

  Future<void> deleteMedicine(String medicineId);
}

class FirestoreMedicineRepository implements MedicineRepository {
  FirestoreMedicineRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('medicines');

  @override
  Stream<List<Medicine>> watchMedicinesForUser(String userId) {
    return _collection.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final items = snapshot.docs
          .map((doc) => Medicine.fromMap(doc.id, doc.data()))
          .toList();
      items.sort((a, b) {
        final byCompartment = a.compartmentId.compareTo(b.compartmentId);
        if (byCompartment != 0) return byCompartment;
        return a.createdAt.compareTo(b.createdAt);
      });
      return items;
    });
  }

  @override
  Future<void> upsertMedicine(Medicine medicine) async {
    // A new medicine (empty id) always gets its own auto-generated document so
    // that a single compartment can hold any number of medicines. Editing an
    // existing medicine updates its own document by id.
    final document = medicine.id.isEmpty
        ? _collection.doc()
        : _collection.doc(medicine.id);
    await document.set(
      medicine.copyWith(id: document.id).toMap(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteMedicine(String medicineId) async {
    if (medicineId.isEmpty) return;
    await _collection.doc(medicineId).delete();
  }
}

class DisabledMedicineRepository implements MedicineRepository {
  DisabledMedicineRepository(this.message);

  final String message;

  @override
  Future<void> upsertMedicine(Medicine medicine) {
    throw StateError(message);
  }

  @override
  Future<void> deleteMedicine(String medicineId) {
    throw StateError(message);
  }

  @override
  Stream<List<Medicine>> watchMedicinesForUser(String userId) {
    return Stream<List<Medicine>>.error(StateError(message));
  }
}
