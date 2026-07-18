import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/models/medicine.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._repository);

  final MedicineRepository _repository;

  StreamSubscription<List<Medicine>>? _subscription;
  List<Medicine> _medicines = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;
  String? _deviceName;
  String? _userName;

  List<Medicine> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get deviceName => _deviceName?.trim().isNotEmpty == true
      ? _deviceName!.trim()
      : 'No device linked';
  String get userName =>
      _userName?.trim().isNotEmpty == true ? _userName!.trim() : 'MedCool User';

  double get vLowTemp =>
      medicinesForZone(StorageZone.vLow).isEmpty ? -18.4 : -19.2;
  double get lowTemp => medicinesForZone(StorageZone.low).isEmpty ? 4.2 : 4.0;
  int get co2Ppm => 412 + (_medicines.length * 2);
  bool get isSystemOnline => _userId != null;

  Map<String, String> get nextIntake {
    final medicine = _medicines.isNotEmpty ? _medicines.first : null;
    return {
      'name': medicine?.name ?? 'No medicines added yet',
      'dosage': medicine == null
          ? 'Populate a compartment to start tracking'
          : '${medicine.quantity} ${medicine.unitLabel ?? 'units'}',
      'time': medicine == null
          ? '--:--'
          : 'Linked to ${medicine.compartmentId}',
      'note': medicine == null
          ? 'Choose a compartment in inventory and add a medicine.'
          : 'Stored in ${medicine.compartmentId} on $deviceName',
    };
  }

  List<Map<String, dynamic>> get expiringSoon {
    final sorted = [..._medicines]
      ..sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    return sorted.take(4).map((medicine) {
      final daysLeft = medicine.expirationDate
          .difference(DateTime.now())
          .inDays;
      return {
        'name': medicine.name,
        'zone': medicine.compartmentId,
        'daysLeft': daysLeft,
        'icon': Icons.medication,
      };
    }).toList();
  }

  List<Medicine> get inventoryItems {
    final items = [..._medicines];
    items.sort((a, b) => a.compartmentId.compareTo(b.compartmentId));
    return items.take(6).toList();
  }

  int get totalMedicines => _medicines.length;
  int get expiringCount => _medicines.where((medicine) {
    final daysLeft = medicine.expirationDate.difference(DateTime.now()).inDays;
    return daysLeft <= 30;
  }).length;

  int get lowStockCount =>
      _medicines.where((medicine) => medicine.quantity <= 5).length;

  List<Medicine> medicinesForZone(StorageZone zone) =>
      _medicines.where((medicine) => medicine.zone == zone).toList();

  void updateSession({
    required String? userId,
    required String? deviceName,
    required String? userName,
  }) {
    final hasChanged =
        _userId != userId || _deviceName != deviceName || _userName != userName;
    _deviceName = deviceName;
    _userName = userName;
    if (_userId == userId && !hasChanged) {
      return;
    }
    _userId = userId;
    _subscription?.cancel();
    _subscription = null;

    if (userId == null) {
      _medicines = const [];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _repository
        .watchMedicinesForUser(userId)
        .listen(
          (items) {
            _medicines = items;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            _medicines = const [];
            _isLoading = false;
            _errorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
