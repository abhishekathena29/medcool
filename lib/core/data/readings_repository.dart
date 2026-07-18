import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medcool/core/models/sensor_reading.dart';

abstract class ReadingsRepository {
  Stream<SensorReading?> watchLatestReading();
  Stream<List<SensorReading>> watchRecentReadings({int limit = 50});
}

class FirestoreReadingsRepository implements ReadingsRepository {
  FirestoreReadingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('readings');

  @override
  Stream<SensorReading?> watchLatestReading() {
    return _collection
        .orderBy('timestampMs', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return SensorReading.fromSnapshot(snap.docs.first);
        });
  }

  @override
  Stream<List<SensorReading>> watchRecentReadings({int limit = 50}) {
    return _collection
        .orderBy('timestampMs', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => SensorReading.fromSnapshot(d)).toList(),
        );
  }
}
