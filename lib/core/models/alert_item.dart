enum AlertSeverity { critical, warning, info }

/// What an alert is about — used to pick its icon.
enum AlertCategory { device, temperature, spoilage, expiry, stock }

class AlertItem {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertCategory category;

  /// Short time hint, e.g. `Live`, `3d ago`, `in 12d`.
  final String when;

  const AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.when,
  });
}
