import 'package:flutter/material.dart';
import 'package:medcool/core/models/alert_item.dart';

class AlertsProvider extends ChangeNotifier {
  int _selectedFilter = 0; // 0=All, 1=Critical, 2=Archive

  int get selectedFilter => _selectedFilter;

  final List<AlertItem> _alerts = const [
    AlertItem(
      id: '1',
      title: 'Temperature Spike Detected',
      description:
          'Unit FR-902 reported a sudden jump to +8.4°C. Immediate intervention required to prevent inventory loss.',
      severity: AlertSeverity.critical,
      timeAgo: '2m ago',
      actionLabel: 'Action Unit',
    ),
    AlertItem(
      id: '2',
      title: 'Gas Sensor Alert',
      description:
          'Zone B sensor detected CO2 concentration above 5,000 ppm. Check ventilation systems in laboratory hallway 4.',
      severity: AlertSeverity.warning,
      timeAgo: '45m ago',
      actionLabel: 'Inspect Log',
    ),
    AlertItem(
      id: '3',
      title: 'Medicine Spoiled',
      description:
          'Batch #XP-449 has exceeded shelf-life at current ambient conditions. Status: Unsafe for clinical use.',
      severity: AlertSeverity.critical,
      timeAgo: '2h ago',
      actionLabel: 'Report Disposal',
    ),
  ];

  List<AlertItem> get alerts {
    if (_selectedFilter == 1) {
      return _alerts
          .where((a) => a.severity == AlertSeverity.critical)
          .toList();
    }
    if (_selectedFilter == 2) {
      return _alerts.where((a) => a.isRead).toList();
    }
    return _alerts;
  }

  int get criticalCount =>
      _alerts.where((a) => a.severity == AlertSeverity.critical).length;
  int get warningCount =>
      _alerts.where((a) => a.severity == AlertSeverity.warning).length;
  int get systemLogCount => 12;

  void setFilter(int index) {
    _selectedFilter = index;
    notifyListeners();
  }
}
