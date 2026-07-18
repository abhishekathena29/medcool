enum AlertSeverity { critical, warning, info }

class AlertItem {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final String timeAgo;
  final String? actionLabel;
  final bool isRead;

  const AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.timeAgo,
    this.actionLabel,
    this.isRead = false,
  });

  AlertItem copyWith({bool? isRead}) {
    return AlertItem(
      id: id,
      title: title,
      description: description,
      severity: severity,
      timeAgo: timeAgo,
      actionLabel: actionLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}
