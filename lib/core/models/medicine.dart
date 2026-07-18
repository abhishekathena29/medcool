enum MedicineType {
  injectable,
  oralTablet,
  topicalGel,
  inhalation,
  ophthalmic,
  capsule,
  syrup,
}

enum StorageZone { vLow, low, ambient }

enum StockStatus { inStock, lowStock, expiringSoon, expired }

class Medicine {
  final String id;
  final String userId;
  final String compartmentId;
  final String name;
  final String? subtitle;
  final MedicineType type;
  final StorageZone zone;
  final DateTime expirationDate;
  final int quantity;
  final String? unitLabel;
  final String? storageLocation;
  final StockStatus status;
  final String? batchNumber;
  final String? deviceName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Medicine({
    required this.id,
    required this.userId,
    required this.compartmentId,
    required this.name,
    this.subtitle,
    required this.type,
    required this.zone,
    required this.expirationDate,
    required this.quantity,
    this.unitLabel,
    this.storageLocation,
    required this.status,
    this.batchNumber,
    this.deviceName,
    required this.createdAt,
    required this.updatedAt,
  });

  Medicine copyWith({
    String? id,
    String? userId,
    String? compartmentId,
    String? name,
    String? subtitle,
    MedicineType? type,
    StorageZone? zone,
    DateTime? expirationDate,
    int? quantity,
    String? unitLabel,
    String? storageLocation,
    StockStatus? status,
    String? batchNumber,
    String? deviceName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      compartmentId: compartmentId ?? this.compartmentId,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      zone: zone ?? this.zone,
      expirationDate: expirationDate ?? this.expirationDate,
      quantity: quantity ?? this.quantity,
      unitLabel: unitLabel ?? this.unitLabel,
      storageLocation: storageLocation ?? this.storageLocation,
      status: status ?? this.status,
      batchNumber: batchNumber ?? this.batchNumber,
      deviceName: deviceName ?? this.deviceName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get typeLabel {
    switch (type) {
      case MedicineType.injectable:
        return 'Injectable';
      case MedicineType.oralTablet:
        return 'Oral Tablet';
      case MedicineType.topicalGel:
        return 'Topical Gel';
      case MedicineType.inhalation:
        return 'Inhalation';
      case MedicineType.ophthalmic:
        return 'Ophthalmic';
      case MedicineType.capsule:
        return 'Capsule';
      case MedicineType.syrup:
        return 'Syrup';
    }
  }

  String get zoneLabel {
    switch (zone) {
      case StorageZone.vLow:
        return 'V-Low (-80°C to -60°C)';
      case StorageZone.low:
        return 'Low (2°C to 8°C)';
      case StorageZone.ambient:
        return 'Ambient (15°C - 25°C)';
    }
  }

  String get statusLabel {
    switch (status) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.expiringSoon:
        return 'Expiring Soon';
      case StockStatus.expired:
        return 'Expired';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'compartmentId': compartmentId,
      'name': name,
      'subtitle': subtitle,
      'type': type.name,
      'zone': zone.name,
      'expirationDate': expirationDate.toIso8601String(),
      'quantity': quantity,
      'unitLabel': unitLabel,
      'storageLocation': storageLocation,
      'status': status.name,
      'batchNumber': batchNumber,
      'deviceName': deviceName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      id: id,
      userId: map['userId'] as String? ?? '',
      compartmentId: map['compartmentId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      subtitle: map['subtitle'] as String?,
      type: _medicineTypeFromName(map['type'] as String?),
      zone: _storageZoneFromName(map['zone'] as String?),
      expirationDate:
          DateTime.tryParse(map['expirationDate'] as String? ?? '') ??
          DateTime.now(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      unitLabel: map['unitLabel'] as String?,
      storageLocation: map['storageLocation'] as String?,
      status: _stockStatusFromName(map['status'] as String?),
      batchNumber: map['batchNumber'] as String?,
      deviceName: map['deviceName'] as String?,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static MedicineType _medicineTypeFromName(String? value) {
    return MedicineType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => MedicineType.injectable,
    );
  }

  static StorageZone _storageZoneFromName(String? value) {
    return StorageZone.values.firstWhere(
      (zone) => zone.name == value,
      orElse: () => StorageZone.vLow,
    );
  }

  static StockStatus _stockStatusFromName(String? value) {
    return StockStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => StockStatus.inStock,
    );
  }
}
