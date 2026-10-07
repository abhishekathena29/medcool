/// Live state of the MedCool device, as written by the hardware to the
/// Realtime Database under `/medcool`.
class DeviceReading {
  const DeviceReading({
    required this.coldZone,
    required this.normalZone,
    required this.spoilage,
    required this.device,
    required this.receivedAt,
  });

  final ZoneReading coldZone;
  final ZoneReading normalZone;
  final SpoilageMonitor spoilage;
  final DeviceInfo device;

  /// When this snapshot reached the app (the device doesn't send a timestamp).
  final DateTime receivedAt;

  factory DeviceReading.fromMap(Map<String, dynamic> data, {DateTime? now}) {
    return DeviceReading(
      coldZone: ZoneReading.fromMap(_map(data['cold_zone'])),
      normalZone: ZoneReading.fromMap(_map(data['normal_zone'])),
      spoilage: SpoilageMonitor.fromMap(_map(data['spoilage_monitor'])),
      device: DeviceInfo.fromMap(_map(data['device'])),
      receivedAt: now ?? DateTime.now(),
    );
  }
}

class ZoneReading {
  const ZoneReading({
    this.temperature,
    this.humidity,
    this.averageTemperature,
    this.averageHumidity,
    this.status = '',
  });

  final double? temperature;
  final double? humidity;
  final double? averageTemperature;
  final double? averageHumidity;

  /// Raw status from the device, e.g. `TOO_HOT`, `NORMAL`, `TOO_COLD`.
  final String status;

  factory ZoneReading.fromMap(Map<String, dynamic> data) {
    return ZoneReading(
      temperature: _double(data['temperature']),
      humidity: _double(data['humidity']),
      averageTemperature: _double(data['average_temperature']),
      averageHumidity: _double(data['average_humidity']),
      status: data['status']?.toString() ?? '',
    );
  }
}

/// One gas channel of the spoilage monitor (current, rolling average and the
/// baseline captured at start-up).
class GasReading {
  const GasReading({
    this.current,
    this.average,
    this.baseline,
    this.changePercent,
    this.status,
  });

  final double? current;
  final double? average;
  final double? baseline;
  final double? changePercent;
  final String? status;

  /// The firmware reports negative values when a sensor can't be read.
  bool get hasReading => current != null && current! >= 0;
}

class SpoilageMonitor {
  const SpoilageMonitor({
    required this.co2,
    required this.h2s,
    required this.ammonia,
    this.status = '',
  });

  /// CO₂ in ppm.
  final GasReading co2;

  /// Hydrogen sulphide (raw sensor value).
  final GasReading h2s;

  /// Ammonia via the MQ137 sensor (raw sensor value).
  final GasReading ammonia;

  /// Overall verdict, e.g. `NORMAL`, `SPOILAGE_DETECTED`, `SENSOR_ERROR`.
  final String status;

  factory SpoilageMonitor.fromMap(Map<String, dynamic> data) {
    return SpoilageMonitor(
      co2: GasReading(
        current: _double(data['co2_ppm']),
        baseline: _double(data['co2_baseline']),
        changePercent: _double(data['co2_change_percent']),
      ),
      h2s: GasReading(
        current: _double(data['h2s_raw']),
        average: _double(data['h2s_average']),
        baseline: _double(data['h2s_baseline']),
        changePercent: _double(data['h2s_change_percent']),
        status: data['h2s_status']?.toString(),
      ),
      ammonia: GasReading(
        current: _double(data['mq137_raw']),
        average: _double(data['mq137_average']),
        baseline: _double(data['mq137_baseline']),
        changePercent: _double(data['mq137_change_percent']),
      ),
      status: data['status']?.toString() ?? '',
    );
  }
}

class DeviceInfo {
  const DeviceInfo({this.online = false, this.uptimeSeconds, this.wifiRssi});

  final bool online;
  final int? uptimeSeconds;

  /// Wi-Fi signal strength in dBm (closer to 0 is stronger).
  final int? wifiRssi;

  factory DeviceInfo.fromMap(Map<String, dynamic> data) {
    final online = data['online'];
    return DeviceInfo(
      online: online == true || online.toString() == 'true',
      uptimeSeconds: _int(data['uptime_seconds']),
      wifiRssi: _int(data['wifi_rssi']),
    );
  }
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

double? _double(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _int(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
