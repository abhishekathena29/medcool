import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/data/medicine_repository.dart';
import 'package:medcool/core/models/compartment.dart';
import 'package:medcool/core/models/medicine.dart';

class InventoryProvider extends ChangeNotifier {
  InventoryProvider(this._repository);

  final MedicineRepository _repository;

  StreamSubscription<List<Medicine>>? _subscription;
  List<Medicine> _medicines = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedSlotId;
  String? _userId;
  String? _deviceName;

  // The device is split into two physically separate sections, mirroring the
  // hardware layout: a narrow cooling block on the left and a wider ambient
  // ("normal") block on the right.
  static const int coolingColumns = 1;
  static const int coolingRows = 3;
  static const int normalColumns = 3;
  static const int normalRows = 3;

  List<Medicine> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedSlotId => _selectedSlotId;
  int get coolingSlotCount => coolingColumns * coolingRows;
  int get normalSlotCount => normalColumns * normalRows;
  int get totalSlots => coolingSlotCount + normalSlotCount;
  int get totalMedicines => _medicines.length;
  int get occupiedSlots =>
      _medicines.map((medicine) => medicine.compartmentId).toSet().length;
  double get occupancyRate => occupiedSlots / totalSlots;
  double get avgTemp => _medicines.isEmpty
      ? 4.2
      : _medicines.map(_temperatureForMedicine).reduce((a, b) => a + b) /
            _medicines.length;
  String get stability =>
      _medicines.any((medicine) => medicine.status == StockStatus.expired)
      ? 'Attention'
      : 'Stable';

  /// Cooling compartments, top to bottom: C1, C2, C3 …
  List<String> get coolingSlotIds =>
      List<String>.generate(coolingSlotCount, (index) => 'C${index + 1}');

  /// Ambient ("normal") compartments, row-major: N1, N2, N3 …
  List<String> get normalSlotIds =>
      List<String>.generate(normalSlotCount, (index) => 'N${index + 1}');

  List<String> get slotIds => [...coolingSlotIds, ...normalSlotIds];

  List<Compartment> get coolingGrid =>
      coolingSlotIds.map(_buildCompartment).toList();

  List<Compartment> get normalGrid =>
      normalSlotIds.map(_buildCompartment).toList();

  List<Compartment> get grid => slotIds.map(_buildCompartment).toList();

  /// Which physical section a slot id belongs to (cooling ids start with 'C').
  CompartmentSection sectionForSlot(String slotId) =>
      slotId.startsWith('C')
          ? CompartmentSection.cooling
          : CompartmentSection.normal;

  Compartment? get selectedCompartment {
    if (_selectedSlotId == null) return null;
    return _buildCompartment(_selectedSlotId!);
  }

  List<Medicine> get selectedMedicines {
    if (_selectedSlotId == null) return const [];
    return medicinesForSlot(_selectedSlotId!);
  }

  void updateSession({required String? userId, required String? deviceName}) {
    final changed = _userId != userId || _deviceName != deviceName;
    _deviceName = deviceName;
    if (!changed) return;
    _userId = userId;
    _subscription?.cancel();
    _subscription = null;

    if (userId == null) {
      _medicines = const [];
      _selectedSlotId = null;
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
            _selectedSlotId ??= slotIds.first;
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

  void selectSlot(String slotId) {
    _selectedSlotId = slotId;
    notifyListeners();
  }

  List<Medicine> medicinesForSlot(String slotId) {
    return _medicines
        .where((medicine) => medicine.compartmentId == slotId)
        .toList();
  }

  /// Saves a medicine into [slotId]. When [medicineId] is null a brand new
  /// medicine is added to the compartment (so a compartment can hold many);
  /// otherwise the existing medicine with that id is updated.
  Future<void> saveMedicine({
    required String slotId,
    required String name,
    required MedicineType type,
    required StorageZone zone,
    required DateTime expirationDate,
    required int quantity,
    String? medicineId,
    String? batchNumber,
    String? subtitle,
  }) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('User is not signed in.');
    }

    final existing = medicineId == null
        ? null
        : _medicines.firstWhere(
            (medicine) => medicine.id == medicineId,
            orElse: () => throw StateError('Medicine not found.'),
          );
    final now = DateTime.now();
    final medicine = Medicine(
      id: existing?.id ?? '',
      userId: userId,
      compartmentId: slotId,
      name: name.trim(),
      subtitle: subtitle?.trim().isEmpty == true ? null : subtitle?.trim(),
      type: type,
      zone: zone,
      expirationDate: expirationDate,
      quantity: quantity,
      unitLabel: type == MedicineType.oralTablet ? 'tabs' : 'units',
      storageLocation: slotId,
      status: _resolveStatus(
        expirationDate: expirationDate,
        quantity: quantity,
      ),
      batchNumber: batchNumber?.trim().isEmpty == true
          ? null
          : batchNumber?.trim(),
      deviceName: existing?.deviceName ?? _deviceName,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _repository.upsertMedicine(medicine);
  }

  Future<void> deleteMedicine(String medicineId) async {
    await _repository.deleteMedicine(medicineId);
  }

  Compartment _buildCompartment(String slotId) {
    final section = sectionForSlot(slotId);
    final medicines = medicinesForSlot(slotId);
    if (medicines.isEmpty) {
      return Compartment(
        slotId: slotId,
        state: SlotState.empty,
        section: section,
      );
    }

    // Surface the most urgent medicine first so the slot dot reflects risk.
    final primary = medicines.reduce(
      (a, b) => _statusPriority(b.status) > _statusPriority(a.status) ? b : a,
    );

    return Compartment(
      slotId: slotId,
      state: _slotStateFromMedicine(primary),
      section: section,
      medicineName: medicines.length == 1
          ? primary.name
          : '${medicines.length} medicines',
      batchNumber: primary.batchNumber,
      expiryDate: DateFormat('dd MMM yyyy').format(primary.expirationDate),
      temperature: _temperatureForMedicine(primary),
      medicineCount: medicines.length,
    );
  }

  int _statusPriority(StockStatus status) {
    switch (status) {
      case StockStatus.expired:
        return 4;
      case StockStatus.expiringSoon:
        return 3;
      case StockStatus.lowStock:
        return 2;
      case StockStatus.inStock:
        return 1;
    }
  }

  SlotState _slotStateFromMedicine(Medicine medicine) {
    if (medicine.status == StockStatus.expired ||
        medicine.status == StockStatus.expiringSoon) {
      return SlotState.alert;
    }
    if (medicine.zone == StorageZone.vLow) {
      return SlotState.occupiedVLow;
    }
    return SlotState.occupiedLow;
  }

  double _temperatureForMedicine(Medicine medicine) {
    switch (medicine.zone) {
      case StorageZone.vLow:
        return medicine.status == StockStatus.expiringSoon ? -15.5 : -19.4;
      case StorageZone.low:
        return medicine.status == StockStatus.expiringSoon ? 7.1 : 4.1;
      case StorageZone.ambient:
        return 21.8;
    }
  }

  StockStatus _resolveStatus({
    required DateTime expirationDate,
    required int quantity,
  }) {
    final now = DateTime.now();
    if (expirationDate.isBefore(now)) return StockStatus.expired;
    if (expirationDate.isBefore(now.add(const Duration(days: 30)))) {
      return StockStatus.expiringSoon;
    }
    if (quantity <= 5) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
