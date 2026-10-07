import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';

/// Greeting line shown at the top of the dashboard.
class DashboardGreeting extends StatelessWidget {
  const DashboardGreeting({super.key, required this.provider});

  final DashboardProvider provider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, ${provider.userName}',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          provider.deviceName,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Row of key medicine numbers. [leading] tiles are shown first (e.g. the
/// inventory page adds a "Boxes filled" tile).
class DashboardStats extends StatelessWidget {
  const DashboardStats({
    super.key,
    required this.provider,
    this.leading = const [],
  });

  final DashboardProvider provider;
  final List<StatTile> leading;

  @override
  Widget build(BuildContext context) {
    return StatRow(
      tiles: [
        ...leading,
        StatTile(label: 'Medicines', value: '${provider.totalMedicines}'),
        StatTile(
          label: 'Expiring ≤ 30d',
          value: '${provider.expiringCount}',
          highlight: provider.expiringCount > 0 ? AppColors.secondary : null,
        ),
        StatTile(
          label: 'Low stock',
          value: '${provider.lowStockCount}',
          highlight: provider.lowStockCount > 0 ? AppColors.secondary : null,
        ),
      ],
    );
  }
}

/// Equal-width stat tiles in one row (two rows on narrow screens when there
/// are more than three).
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.tiles});

  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final columns = tiles.length > 3 && constraints.maxWidth < 560
            ? 2
            : tiles.length;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.highlight,
  });

  final String label;
  final String value;
  final String? caption;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    return DashCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: highlight ?? AppColors.onSurface,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Plain white card with a hairline border — the one surface style used
/// across the dashboard.
class DashCard extends StatelessWidget {
  const DashCard({
    super.key,
    required this.child,
    this.title,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final String? title;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

/// Medicines closest to their expiry date.
class ExpiringList extends StatelessWidget {
  const ExpiringList({super.key, required this.provider});

  final DashboardProvider provider;

  @override
  Widget build(BuildContext context) {
    final items = provider.expiringSoon;
    return DashCard(
      title: 'Expiring next',
      child: items.isEmpty
          ? const _Muted('No medicines yet. Add some from Inventory.')
          : Column(
              children: [
                for (final item in items)
                  _ExpiryRow(
                    name: item['name'] as String,
                    compartment: item['zone'] as String,
                    daysLeft: item['daysLeft'] as int,
                  ),
              ],
            ),
    );
  }
}

class _ExpiryRow extends StatelessWidget {
  const _ExpiryRow({
    required this.name,
    required this.compartment,
    required this.daysLeft,
  });

  final String name;
  final String compartment;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final color = daysLeft < 0
        ? AppColors.error
        : daysLeft <= 30
        ? AppColors.secondary
        : AppColors.onSurfaceVariant;
    final label = daysLeft < 0 ? 'Expired' : '${daysLeft}d left';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  compartment.startsWith('C') ? 'Cooling' : compartment,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.onSurfaceVariant),
    );
  }
}
