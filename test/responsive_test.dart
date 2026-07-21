import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/data/readings_repository.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/core/models/sensor_reading.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/main.dart';

/// In-memory repositories so the whole app can be pumped without Firebase.
class _FakeMedicineRepository implements MedicineRepository {
  _FakeMedicineRepository(this._items);
  final List<Medicine> _items;

  @override
  Stream<List<Medicine>> watchMedicinesForUser(String userId) =>
      Stream<List<Medicine>>.value(_items);

  @override
  Future<void> upsertMedicine(Medicine medicine) async {}

  @override
  Future<void> deleteMedicine(String medicineId) async {}
}

class _FakeReadingsRepository implements ReadingsRepository {
  @override
  Stream<SensorReading?> watchLatestReading() =>
      Stream<SensorReading?>.value(null);

  @override
  Stream<List<SensorReading>> watchRecentReadings({int limit = 50}) =>
      Stream<List<SensorReading>>.value(const []);
}

Medicine _medicine(String id, String slot, StorageZone zone) => Medicine(
  id: id,
  userId: 'test-user',
  compartmentId: slot,
  name: 'Medicine $id',
  type: MedicineType.injectable,
  zone: zone,
  expirationDate: DateTime(2027, 1, 1),
  quantity: 8,
  status: StockStatus.inStock,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

void main() {
  final medicines = [
    _medicine('1', 'C1', StorageZone.low),
    _medicine('2', 'N1', StorageZone.ambient),
  ];

  Widget app() => MedCoolApp(
    medicineRepository: _FakeMedicineRepository(medicines),
    readingsRepository: _FakeReadingsRepository(),
    authProvider: AuthProvider.test(authenticated: true),
  );

  Future<void> visitAll(WidgetTester tester, List<String> navLabels) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'initial dashboard');

    for (final label in navLabels) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'after tapping $label');
    }
  }

  testWidgets('every screen lays out on desktop', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await visitAll(tester, ['Inventory', 'Alerts', 'Settings', 'Dashboard']);
  });

  testWidgets('every screen lays out on mobile', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await visitAll(tester, ['INVENTORY', 'ALERTS', 'SETTINGS', 'DASHBOARD']);
  });

  // Tablet width: the desktop shell (side nav) shows, but each screen's inner
  // ResponsiveLayout renders its mobile variant in the narrow content column.
  testWidgets('every screen lays out at tablet width', (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await visitAll(tester, ['Inventory', 'Alerts', 'Settings', 'Dashboard']);
  });

  for (final size in const [Size(1440, 900), Size(390, 900)]) {
    testWidgets('landing page lays out at ${size.width.toInt()}px', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MedCoolApp(
          medicineRepository: _FakeMedicineRepository(medicines),
          readingsRepository: _FakeReadingsRepository(),
          authProvider: AuthProvider.test(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Get Started'), findsWidgets);
    });
  }
}
