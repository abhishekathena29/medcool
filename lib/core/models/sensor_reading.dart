import 'package:cloud_firestore/cloud_firestore.dart';

class SensorReading {
  const SensorReading({
    required this.id,
    required this.device,
    required this.co2Ppm,
    required this.h2,
    required this.mq137,
    required this.humidity,
    required this.temperatureC,
    required this.temperatureF,
    required this.targetTempC,
    required this.targetTempF,
    required this.fanStatus,
    required this.spoilageRisk,
    required this.timestampMs,
  });

  final String id;
  final String device;
  final int co2Ppm;
  final int h2;
  final int mq137;
  final double humidity;
  final double temperatureC;
  final double temperatureF;
  final double targetTempC;
  final double targetTempF;
  final String fanStatus;
  final String spoilageRisk;
  final int timestampMs;

  bool get fanOn => fanStatus.toUpperCase() == 'ON';

  SpoilageLevel get spoilageLevel {
    switch (spoilageRisk.toUpperCase()) {
      case 'HIGH':
        return SpoilageLevel.high;
      case 'MEDIUM':
        return SpoilageLevel.medium;
      case 'LOW':
        return SpoilageLevel.low;
      default:
        return SpoilageLevel.unknown;
    }
  }

  factory SensorReading.fromMap(String id, Map<String, dynamic> data) {
    double asDouble(dynamic v, [double fallback = 0]) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? fallback;
      return fallback;
    }

    int asInt(dynamic v, [int fallback = 0]) {
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    String asString(dynamic v, [String fallback = '']) {
      return v?.toString() ?? fallback;
    }

    return SensorReading(
      id: id,
      device: asString(data['device'], 'unknown'),
      co2Ppm: asInt(data['co2ppm']),
      h2: asInt(data['h2']),
      mq137: asInt(data['mq137']),
      humidity: asDouble(data['humidity']),
      temperatureC: asDouble(data['temperatureC']),
      temperatureF: asDouble(data['temperatureF']),
      targetTempC: asDouble(data['targetTempC']),
      targetTempF: asDouble(data['targetTempF']),
      fanStatus: asString(data['fanStatus'], 'OFF'),
      spoilageRisk: asString(data['spoilageRisk'], 'UNKNOWN'),
      timestampMs: asInt(data['timestampMs']),
    );
  }

  factory SensorReading.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    return SensorReading.fromMap(snap.id, snap.data() ?? const {});
  }
}

enum SpoilageLevel { low, medium, high, unknown }
