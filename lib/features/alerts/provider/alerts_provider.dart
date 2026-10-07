import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/models/alert_item.dart';
import 'package:medcool/core/models/device_reading.dart';
import 'package:medcool/core/models/medicine.dart';

/// Alerts derived live from the device reading and the user's medicines.
/// Re-computed whenever either source changes (see the proxy provider in
/// main.dart).
class AlertsProvider extends ChangeNotifier {
  int _selectedFilter = 0; // 0 = All, 1 = Critical, 2 = Warnings

  List<AlertItem> _alerts = const [];

  int get selectedFilter => _selectedFilter;
  List<AlertItem> get allAlerts => _alerts;

  List<AlertItem> get alerts {
    switch (_selectedFilter) {
      case 1:
        return _bySeverity(AlertSeverity.critical);
      case 2:
        return _bySeverity(AlertSeverity.warning);
      default:
        return _alerts;
    }
  }

  int get criticalCount => _bySeverity(AlertSeverity.critical).length;
  int get warningCount => _bySeverity(AlertSeverity.warning).length;
  int get infoCount => _bySeverity(AlertSeverity.info).length;

  List<AlertItem> _bySeverity(AlertSeverity severity) =>
      _alerts.where((a) => a.severity == severity).toList();

  void setFilter(int index) {
    _selectedFilter = index;
    notifyListeners();
  }

  void update({
    required DeviceReading? reading,
    required String? readingsError,
    required List<Medicine> medicines,
  }) {
    _alerts = buildAlerts(
      reading: reading,
      readingsError: readingsError,
      medicines: medicines,
      now: DateTime.now(),
    );
    notifyListeners();
  }
}

/// Pure alert rules, kept separate so they're easy to test.
List<AlertItem> buildAlerts({
  required DeviceReading? reading,
  required String? readingsError,
  required List<Medicine> medicines,
  required DateTime now,
}) {
  final alerts = <AlertItem>[
    ..._deviceAlerts(reading, readingsError),
    ..._medicineAlerts(medicines, now),
  ];
  alerts.sort((a, b) => a.severity.index.compareTo(b.severity.index));
  return alerts;
}

const _live = 'Live';

List<AlertItem> _deviceAlerts(DeviceReading? r, String? error) {
  if (error != null) {
    return [
      AlertItem(
        id: 'device-error',
        title: 'Can\'t reach device data',
        description: error,
        severity: AlertSeverity.warning,
        category: AlertCategory.device,
        when: _live,
      ),
    ];
  }
  if (r == null) return const [];

  final alerts = <AlertItem>[];

  if (!r.device.online) {
    alerts.add(
      const AlertItem(
        id: 'device-offline',
        title: 'Device offline',
        description:
            'The device isn\'t connected. Readings below may be out of date.',
        severity: AlertSeverity.critical,
        category: AlertCategory.device,
        when: _live,
      ),
    );
  }

  void zone(String id, String name, ZoneReading z, AlertSeverity severity) {
    if (z.status.isEmpty || _isOk(z.status)) return;
    final temp = z.temperature == null
        ? ''
        : 'Currently ${z.temperature!.toStringAsFixed(1)}°C';
    final humidity = z.humidity == null
        ? ''
        : ', ${z.humidity!.toStringAsFixed(0)}% humidity';
    alerts.add(
      AlertItem(
        id: id,
        title: '$name: ${_pretty(z.status).toLowerCase()}',
        description: '$temp$humidity.',
        severity: severity,
        category: AlertCategory.temperature,
        when: _live,
      ),
    );
  }

  zone('cold-zone', 'Cold zone', r.coldZone, AlertSeverity.critical);
  zone('normal-zone', 'Normal zone', r.normalZone, AlertSeverity.warning);

  final s = r.spoilage;
  final gases = {'CO2': s.co2, 'H2S': s.h2s, 'NH3 (ammonia)': s.ammonia};
  final silent = [
    for (final e in gases.entries)
      if (e.value.current != null && !e.value.hasReading) e.key,
  ];
  final status = s.status.toUpperCase();
  if (status.contains('ERROR') || silent.isNotEmpty) {
    alerts.add(
      AlertItem(
        id: 'spoilage-sensor',
        title: 'Spoilage sensor error',
        description: silent.isEmpty
            ? 'A gas sensor isn\'t reporting, so spoilage can\'t be fully '
                  'checked.'
            : '${silent.join(', ')} ${silent.length == 1 ? 'isn\'t' : 'aren\'t'} '
                  'reporting, so spoilage can\'t be fully checked.',
        severity: AlertSeverity.warning,
        category: AlertCategory.spoilage,
        when: _live,
      ),
    );
  } else if (status.isNotEmpty && !_isOk(status)) {
    alerts.add(
      AlertItem(
        id: 'spoilage',
        title: 'Possible spoilage: ${_pretty(s.status).toLowerCase()}',
        description:
            'Gas levels suggest medicine may be spoiling. '
            'Check the stored medicines.',
        severity: AlertSeverity.critical,
        category: AlertCategory.spoilage,
        when: _live,
      ),
    );
  }

  final h2sStatus = s.h2s.status;
  if (h2sStatus != null && h2sStatus.isNotEmpty && !_isOk(h2sStatus)) {
    alerts.add(
      AlertItem(
        id: 'h2s',
        title: 'H2S level: ${_pretty(h2sStatus).toLowerCase()}',
        description: 'Hydrogen sulphide is outside its normal range.',
        severity: AlertSeverity.critical,
        category: AlertCategory.spoilage,
        when: _live,
      ),
    );
  }

  for (final e in gases.entries) {
    final change = e.value.changePercent;
    if (!e.value.hasReading || change == null || change <= 20) continue;
    alerts.add(
      AlertItem(
        id: 'rise-${e.key}',
        title: '${e.key} rising',
        description:
            'Up ${change.toStringAsFixed(1)}% from the baseline taken when '
            'the device started.',
        severity: AlertSeverity.warning,
        category: AlertCategory.spoilage,
        when: _live,
      ),
    );
  }

  final rssi = r.device.wifiRssi;
  if (rssi != null && rssi < -75) {
    alerts.add(
      AlertItem(
        id: 'wifi',
        title: 'Weak Wi-Fi signal',
        description: 'Signal is $rssi dBm. Updates may be delayed or dropped.',
        severity: AlertSeverity.info,
        category: AlertCategory.device,
        when: _live,
      ),
    );
  }

  return alerts;
}

List<AlertItem> _medicineAlerts(List<Medicine> medicines, DateTime now) {
  final date = DateFormat('dd MMM yyyy');
  final today = DateTime(now.year, now.month, now.day);
  final alerts = <AlertItem>[];
  for (final m in medicines) {
    final expiry = DateTime(
      m.expirationDate.year,
      m.expirationDate.month,
      m.expirationDate.day,
    );
    final days = expiry.difference(today).inDays;
    final place = _place(m.compartmentId);
    if (days < 0) {
      alerts.add(
        AlertItem(
          id: 'expired-${m.id}',
          title: 'Expired: ${m.name}',
          description:
              'Expired on ${date.format(m.expirationDate)}. Stored in $place.',
          severity: AlertSeverity.critical,
          category: AlertCategory.expiry,
          when: '${-days}d ago',
        ),
      );
    } else if (days <= 30) {
      alerts.add(
        AlertItem(
          id: 'expiring-${m.id}',
          title: 'Expiring soon: ${m.name}',
          description:
              'Expires on ${date.format(m.expirationDate)}. Stored in $place.',
          severity: AlertSeverity.warning,
          category: AlertCategory.expiry,
          when: days == 0 ? 'Today' : 'in ${days}d',
        ),
      );
    }
    if (m.quantity <= 5) {
      alerts.add(
        AlertItem(
          id: 'stock-${m.id}',
          title: 'Low stock: ${m.name}',
          description:
              'Only ${m.quantity} ${m.unitLabel ?? 'units'} left in $place.',
          severity: AlertSeverity.info,
          category: AlertCategory.stock,
          when: 'Now',
        ),
      );
    }
  }
  return alerts;
}

bool _isOk(String status) {
  final s = status.toUpperCase();
  return s.contains('NORMAL') ||
      s.contains('OK') ||
      s.contains('GOOD') ||
      s.contains('SAFE') ||
      s.contains('STABLE');
}

String _pretty(String raw) {
  final text = raw.trim().toLowerCase().replaceAll(RegExp(r'[_\s]+'), ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

String _place(String compartmentId) =>
    compartmentId.startsWith('C') ? 'Cooling' : compartmentId;
