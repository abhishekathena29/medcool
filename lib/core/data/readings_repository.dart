import 'package:firebase_database/firebase_database.dart';
import 'package:medcool/core/models/device_reading.dart';

abstract class ReadingsRepository {
  /// Emits a fresh [DeviceReading] every time the device updates its data,
  /// or null when nothing has been written yet.
  Stream<DeviceReading?> watchLatestReading();
}

class RealtimeReadingsRepository implements ReadingsRepository {
  RealtimeReadingsRepository(this._database);

  final FirebaseDatabase _database;

  static const String _path = 'medcool';

  @override
  Stream<DeviceReading?> watchLatestReading() {
    return _database.ref(_path).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return DeviceReading.fromMap(Map<String, dynamic>.from(value));
    });
  }
}
