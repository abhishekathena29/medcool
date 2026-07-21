import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:medcool/app/theme/app_theme.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/data/readings_repository.dart';
import 'package:medcool/features/alerts/provider/alerts_provider.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/features/auth/ui/auth_gate.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:medcool/features/readings/provider/readings_provider.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final medicineRepository = await _createMedicineRepository();
  runApp(MedCoolApp(medicineRepository: medicineRepository));
}

Future<MedicineRepository> _createMedicineRepository() async {
  try {
    return FirestoreMedicineRepository(FirebaseFirestore.instance);
  } catch (error) {
    return DisabledMedicineRepository(
      'Firebase is not configured yet. Add your Firebase app config '
      '(FlutterFire `firebase_options.dart` or platform config files) and rerun.',
    );
  }
}

class MedCoolApp extends StatelessWidget {
  const MedCoolApp({
    super.key,
    required this.medicineRepository,
    this.readingsRepository,
    this.authProvider,
  });

  final MedicineRepository medicineRepository;

  /// Optional override for the sensor-readings source. Production uses
  /// Firestore; tests inject a fake so they don't need a live Firebase app.
  final ReadingsRepository? readingsRepository;
  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MedicineRepository>.value(value: medicineRepository),
        Provider<ReadingsRepository>(
          create: (_) =>
              readingsRepository ??
              FirestoreReadingsRepository(FirebaseFirestore.instance),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(),
        ),
        ChangeNotifierProvider<AlertsProvider>(
          create: (_) => AlertsProvider(),
        ),
        ChangeNotifierProvider<ReadingsProvider>(
          create: (context) =>
              ReadingsProvider(context.read<ReadingsRepository>())..start(),
        ),
        ChangeNotifierProxyProvider2<
          MedicineRepository,
          AuthProvider,
          DashboardProvider
        >(
          create: (context) =>
              DashboardProvider(context.read<MedicineRepository>()),
          update: (context, repository, auth, provider) {
            final dashboard = provider ?? DashboardProvider(repository);
            dashboard.updateSession(
              userId: auth.userId,
              deviceName: auth.deviceName,
              userName: auth.displayName,
            );
            return dashboard;
          },
        ),
        ChangeNotifierProxyProvider2<
          MedicineRepository,
          AuthProvider,
          InventoryProvider
        >(
          create: (context) =>
              InventoryProvider(context.read<MedicineRepository>()),
          update: (context, repository, auth, provider) {
            final inventory = provider ?? InventoryProvider(repository);
            inventory.updateSession(
              userId: auth.userId,
              deviceName: auth.deviceName,
            );
            return inventory;
          },
        ),
      ],
      child: MaterialApp(
        title: 'MedCool Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
