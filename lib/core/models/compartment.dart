enum SlotState { empty, occupiedVLow, occupiedLow, alert }

/// Physical section a compartment belongs to. The device is split into a
/// dedicated [cooling] block (left) and a larger [normal] block (right) used
/// for ambient medicine storage.
enum CompartmentSection { cooling, normal }

class Compartment {
  final String slotId;
  final SlotState state;
  final CompartmentSection section;
  final String? medicineName;
  final String? batchNumber;
  final String? expiryDate;
  final double? temperature;
  final int medicineCount;
  final List<String> medicineNames;

  const Compartment({
    required this.slotId,
    required this.state,
    this.section = CompartmentSection.normal,
    this.medicineName,
    this.batchNumber,
    this.expiryDate,
    this.temperature,
    this.medicineCount = 0,
    this.medicineNames = const [],
  });
}
