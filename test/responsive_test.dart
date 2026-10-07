import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/data/readings_repository.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/core/models/device_reading.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/features/inventory/ui/widgets/compartment_grid.dart';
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
  Stream<DeviceReading?> watchLatestReading() =>
      Stream<DeviceReading?>.value(DeviceReading.fromMap(sampleDevicePayload));
}

/// Mirrors the `/medcool` node the hardware writes to the Realtime Database.
const sampleDevicePayload = <String, dynamic>{
  'air_quality': {'mq6_raw': 1633},
  'cold_zone': {
    'average_humidity': 51.83,
    'average_temperature': 28.8,
    'humidity': 61,
    'status': 'TOO_HOT',
    'temperature': 29.3,
  },
  'device': {'online': true, 'uptime_seconds': 364, 'wifi_rssi': -53},
  'normal_zone': {
    'average_humidity': 55.83,
    'average_temperature': 27.21,
    'humidity': 54.6,
    'status': 'TOO_HOT',
    'temperature': 27.3,
  },
  'spoilage_monitor': {
    'co2_baseline': 0,
    'co2_change_percent': 0,
    'co2_ppm': -1,
    'h2s_average': 2873.42,
    'h2s_baseline': 3814.43,
    'h2s_change_percent': -24.67,
    'h2s_raw': 2822,
    'h2s_status': 'NORMAL',
    'mq137_average': 1079.25,
    'mq137_baseline': 1591,
    'mq137_change_percent': -32.17,
    'mq137_raw': 1031,
    'status': 'SENSOR_ERROR',
  },
};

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

  testWidgets('dashboard shows live zone and spoilage data', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Cold zone'), findsOneWidget);
    expect(find.text('Normal zone'), findsOneWidget);
    expect(find.text('29.3°C'), findsOneWidget);
    expect(find.text('27.3°C'), findsOneWidget);
    // Zone cards show readings only — no target range or status tag.
    expect(find.text('Too hot'), findsNothing);
    expect(find.textContaining('Target'), findsNothing);
    expect(find.text('Sensor error'), findsOneWidget);
    // CO2 reports -1 when its sensor can't be read.
    expect(find.text('No reading'), findsOneWidget);
    expect(find.textContaining('MQ6'), findsNothing);
    expect(find.textContaining('Online'), findsOneWidget);
    expect(find.textContaining('Up 6m 4s'), findsOneWidget);
  });

  testWidgets('alerts are generated from live data', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();

    expect(find.text('Cold zone: too hot'), findsOneWidget);
    expect(find.text('Normal zone: too hot'), findsOneWidget);
    expect(find.text('Spoilage sensor error'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Critical'));
    await tester.pumpAndSettle();
    expect(find.text('Cold zone: too hot'), findsOneWidget);
    expect(find.text('Normal zone: too hot'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inventory shows stats, live temps and expiry list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.text('Boxes filled'), findsOneWidget);
    expect(find.text('29.3°C'), findsOneWidget);
    expect(find.text('27.3°C'), findsOneWidget);
    expect(find.text('Expiring next'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a compartment opens the medicine popup', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    // Filled cooling box: opens the list with its medicine.
    await tester.tap(
      find.descendant(
        of: find.byType(CompartmentSections),
        matching: find.text('Medicine 1'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Cooling compartment'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    // Empty box: opens straight into the add form.
    await tester.tap(find.text('N5'));
    await tester.pumpAndSettle();
    expect(find.text('Add medicine'), findsOneWidget);
    expect(find.text('Compartment N5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('side nav collapses and expands', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Inventory'), findsOneWidget);

    await tester.tap(find.byTooltip('Collapse menu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Inventory'), findsNothing);

    await tester.tap(find.byTooltip('Expand menu'));
    await tester.pumpAndSettle();
    expect(find.text('Inventory'), findsOneWidget);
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
