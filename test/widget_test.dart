import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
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

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
