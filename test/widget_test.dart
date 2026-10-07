import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/models/compartment.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/features/inventory/ui/widgets/compartment_grid.dart';
import 'package:medcool/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MedCoolApp(
        medicineRepository: DisabledMedicineRepository('test'),
        authProvider: AuthProvider.test(),
      ),
    );
    await tester.pumpAndSettle();

    // Unauthenticated users land on the public marketing page.
    expect(find.text('MedCool'), findsWidgets);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Get Started'), findsWidgets);
  });

  testWidgets('CompartmentSections lays out without overflow', (tester) async {
    Compartment slot(String id, CompartmentSection section) =>
        Compartment(slotId: id, state: SlotState.empty, section: section);

    final cooling = slot('C1', CompartmentSection.cooling);
    final normal = [
      for (var i = 1; i <= 9; i++) slot('N$i', CompartmentSection.normal),
    ];

    for (final width in [340.0, 700.0, 1100.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            // Mirrors real usage: the grid lives inside a scroll view.
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: CompartmentSections(
                    cooling: cooling,
                    normalSlots: normal,
                    normalColumns: 3,
                    onSlotTap: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'width=$width');
    }

    // Desktop usage: the grid must fit a bounded box without overflowing.
    for (final size in [
      const Size(600, 320),
      const Size(900, 500),
      const Size(1400, 700),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.fromSize(
                size: size,
                child: CompartmentSections(
                  cooling: cooling,
                  normalSlots: normal,
                  normalColumns: 3,
                  onSlotTap: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'size=$size');
    }
  });
}
