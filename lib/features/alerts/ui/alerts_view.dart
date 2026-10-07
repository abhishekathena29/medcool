import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/alert_item.dart';
import 'package:medcool/features/alerts/provider/alerts_provider.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:provider/provider.dart';

/// Live alerts: summary counts, a severity filter and the alert list.
class AlertsView extends StatelessWidget {
  const AlertsView({super.key, required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertsProvider>(
      builder: (context, provider, _) {
        final alerts = provider.alerts;
        return SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alerts',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Updated live from your device and medicines.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              StatRow(
                tiles: [
                  StatTile(
                    label: 'Critical',
                    value: '${provider.criticalCount}',
                    highlight: provider.criticalCount > 0
                        ? AppColors.error
                        : null,
                  ),
                  StatTile(
                    label: 'Warnings',
                    value: '${provider.warningCount}',
                    highlight: provider.warningCount > 0
                        ? AppColors.secondary
                        : null,
                  ),
                  StatTile(label: 'Info', value: '${provider.infoCount}'),
                ],
              ),
              const SizedBox(height: 16),
              _FilterBar(
                selected: provider.selectedFilter,
                onSelect: provider.setFilter,
              ),
              const SizedBox(height: 12),
              DashCard(
                padding: EdgeInsets.zero,
                child: alerts.isEmpty
                    ? _AllClear(filtered: provider.selectedFilter != 0)
                    : Column(
                        children: [
                          for (var i = 0; i < alerts.length; i++)
                            _AlertRow(
                              alert: alerts[i],
                              isLast: i == alerts.length - 1,
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  static const _labels = ['All', 'Critical', 'Warnings'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: TextButton(
              onPressed: () => onSelect(i),
              style: TextButton.styleFrom(
                backgroundColor: i == selected
                    ? AppColors.surfaceContainerHigh
                    : null,
                foregroundColor: i == selected
                    ? AppColors.onSurface
                    : AppColors.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert, required this.isLast});

  final AlertItem alert;
  final bool isLast;

  Color get _color {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return AppColors.error;
      case AlertSeverity.warning:
        return AppColors.secondary;
      case AlertSeverity.info:
        return AppColors.zoneVLow;
    }
  }

  IconData get _icon {
    switch (alert.category) {
      case AlertCategory.device:
        return Icons.wifi_off_rounded;
      case AlertCategory.temperature:
        return Icons.thermostat_rounded;
      case AlertCategory.spoilage:
        return Icons.science_outlined;
      case AlertCategory.expiry:
        return Icons.event_busy_outlined;
      case AlertCategory.stock:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            alert.when,
            style: const TextStyle(fontSize: 12, color: AppColors.outline),
          ),
        ],
      ),
    );
  }
}

class _AllClear extends StatelessWidget {
  const _AllClear({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 36,
              color: AppColors.zoneLow,
            ),
            const SizedBox(height: 10),
            Text(
              filtered ? 'Nothing in this filter.' : 'All clear',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (!filtered) ...[
              const SizedBox(height: 4),
              const Text(
                'Nothing needs your attention right now.',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
