import 'package:flutter_test/flutter_test.dart';
import 'package:medcool/core/models/alert_item.dart';
import 'package:medcool/core/models/device_reading.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/features/alerts/provider/alerts_provider.dart';

Medicine _med(String id, DateTime expiry, {int quantity = 10}) => Medicine(
  id: id,
  userId: 'u',
  compartmentId: 'C1',
  name: 'Med $id',
  type: MedicineType.injectable,
  zone: StorageZone.low,
  expirationDate: expiry,
  quantity: quantity,
  status: StockStatus.inStock,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  final now = DateTime(2026, 10, 7, 12);

  DeviceReading reading(Map<String, dynamic> overrides) =>
      DeviceReading.fromMap({
        'device': {'online': true, 'wifi_rssi': -50},
        'cold_zone': {'status': 'NORMAL', 'temperature': 5.0},
        'normal_zone': {'status': 'NORMAL', 'temperature': 20.0},
        'spoilage_monitor': {'status': 'NORMAL', 'co2_ppm': 400},
        ...overrides,
      });

  test('healthy device and fresh stock produce no alerts', () {
    final alerts = buildAlerts(
      reading: reading({}),
      readingsError: null,
      medicines: [_med('1', DateTime(2027))],
      now: now,
    );
    expect(alerts, isEmpty);
  });

  test('device problems become alerts, most severe first', () {
    final alerts = buildAlerts(
      reading: reading({
        'device': {'online': false, 'wifi_rssi': -82},
        'cold_zone': {'status': 'TOO_HOT', 'temperature': 12.4},
        'spoilage_monitor': {
          'status': 'SENSOR_ERROR',
          'co2_ppm': -1,
          'mq137_raw': 1300,
          'mq137_change_percent': 32.5,
        },
      }),
      readingsError: null,
      medicines: const [],
      now: now,
    );
    expect(alerts.map((a) => a.id), [
      'device-offline',
      'cold-zone',
      'spoilage-sensor',
      'rise-NH3 (ammonia)',
      'wifi',
    ]);
    expect(alerts[1].description, contains('12.4°C'));
    expect(alerts[2].description, startsWith('CO2'));
  });

  test('medicine expiry and stock alerts', () {
    final alerts = buildAlerts(
      reading: null,
      readingsError: null,
      medicines: [
        _med('old', DateTime(2026, 10, 1)),
        _med('soon', DateTime(2026, 10, 20)),
        _med('low', DateTime(2027), quantity: 2),
      ],
      now: now,
    );
    final byId = {for (final a in alerts) a.id: a};
    expect(byId['expired-old']!.severity, AlertSeverity.critical);
    expect(byId['expired-old']!.when, '6d ago');
    expect(byId['expiring-soon']!.when, 'in 13d');
    expect(byId['stock-low']!.severity, AlertSeverity.info);
  });
}
