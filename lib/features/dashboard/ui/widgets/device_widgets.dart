import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/device_reading.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:medcool/features/readings/provider/readings_provider.dart';
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Formatting helpers: turn raw device values into readable text and colours.
// ---------------------------------------------------------------------------

/// `TOO_HOT` → `Too hot`, `SENSOR_ERROR` → `Sensor error`.
String prettyStatus(String raw) {
  if (raw.trim().isEmpty) return 'Unknown';
  final words = raw.trim().toLowerCase().split(RegExp(r'[_\s]+'));
  final text = words.join(' ');
  return text[0].toUpperCase() + text.substring(1);
}

/// Red for problems, orange for warnings, blue for too cold, green for OK.
Color statusColor(String raw) {
  final s = raw.toUpperCase();
  if (s.isEmpty) return AppColors.onSurfaceVariant;
  if (s.contains('COLD') || s.contains('LOW')) return AppColors.zoneVLow;
  if (s.contains('HOT') ||
      s.contains('ERROR') ||
      s.contains('SPOIL') ||
      s.contains('DANGER') ||
      s.contains('HIGH') ||
      s.contains('CRITICAL')) {
    return AppColors.error;
  }
  if (s.contains('WARN') || s.contains('MEDIUM') || s.contains('RISK')) {
    return AppColors.secondary;
  }
  if (s.contains('NORMAL') ||
      s.contains('OK') ||
      s.contains('GOOD') ||
      s.contains('SAFE') ||
      s.contains('STABLE')) {
    return AppColors.zoneLow;
  }
  return AppColors.onSurfaceVariant;
}

String _uptime(int? seconds) {
  if (seconds == null) return '—';
  final d = Duration(seconds: seconds);
  if (d.inDays > 0) return '${d.inDays}d ${d.inHours % 24}h';
  if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes % 60}m';
  if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds % 60}s';
  return '${d.inSeconds}s';
}

String _wifi(int? rssi) {
  if (rssi == null) return 'Wi-Fi —';
  final quality = rssi >= -50
      ? 'Excellent'
      : rssi >= -60
      ? 'Good'
      : rssi >= -70
      ? 'Fair'
      : 'Weak';
  return 'Wi-Fi $quality';
}

String _temp(double? v) => v == null ? '—' : '${v.toStringAsFixed(1)}°C';
String _percent(double? v) => v == null ? '—' : '${v.toStringAsFixed(0)}%';
final _number = NumberFormat.decimalPattern();
String _raw(double? v) => v == null ? '—' : _number.format(v.round());

// ---------------------------------------------------------------------------
// Device status line
// ---------------------------------------------------------------------------

/// One quiet line of device facts: online state, Wi-Fi, uptime and when the
/// last update arrived.
class DeviceStatusBar extends StatelessWidget {
  const DeviceStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final readings = context.watch<ReadingsProvider>();
    final r = readings.latest;
    const muted = TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant);
    if (r == null) {
      return Text(
        readings.errorMessage != null
            ? 'Device data unavailable'
            : readings.isLoading
            ? 'Connecting to device…'
            : 'Waiting for device',
        style: muted,
      );
    }
    final online = r.device.online;
    final statusColor = online ? AppColors.zoneLow : AppColors.error;
    const sep = TextSpan(text: '   ·   ');
    return Text.rich(
      TextSpan(
        style: muted,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          TextSpan(
            text: online ? 'Online' : 'Offline',
            style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
          ),
          sep,
          TextSpan(text: _wifi(r.device.wifiRssi)),
          sep,
          TextSpan(text: 'Up ${_uptime(r.device.uptimeSeconds)}'),
          sep,
          TextSpan(text: 'Updated ${DateFormat.Hms().format(r.receivedAt)}'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Zone cards
// ---------------------------------------------------------------------------

/// The cold and normal zones, side by side on wide screens.
class ZoneSection extends StatelessWidget {
  const ZoneSection({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ReadingsProvider>().latest;
    final cold = ZoneCard(
      title: 'Cold zone',
      icon: Icons.ac_unit_rounded,
      accent: AppColors.zoneVLow,
      zone: r?.coldZone,
    );
    final normal = ZoneCard(
      title: 'Normal zone',
      icon: Icons.inventory_2_outlined,
      accent: AppColors.zoneAmbient,
      zone: r?.normalZone,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(children: [cold, const SizedBox(height: 16), normal]);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cold),
              const SizedBox(width: 16),
              Expanded(child: normal),
            ],
          ),
        );
      },
    );
  }
}

class ZoneCard extends StatelessWidget {
  const ZoneCard({
    super.key,
    required this.title,
    required this.icon,
    required this.accent,
    required this.zone,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final ZoneReading? zone;

  @override
  Widget build(BuildContext context) {
    final z = zone;
    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _BigValue(
                  label: 'Temperature',
                  value: _temp(z?.temperature),
                ),
              ),
              Expanded(
                child: _BigValue(
                  label: 'Humidity',
                  value: _percent(z?.humidity),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Average  ${_temp(z?.averageTemperature)}  ·  '
              '${_percent(z?.averageHumidity)} humidity',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigValue extends StatelessWidget {
  const _BigValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Spoilage monitor
// ---------------------------------------------------------------------------

class SpoilageCard extends StatelessWidget {
  const SpoilageCard({super.key});

  @override
  Widget build(BuildContext context) {
    final readings = context.watch<ReadingsProvider>();
    final r = readings.latest;
    if (r == null) {
      return DashCard(
        title: 'Spoilage monitor',
        child: Text(
          readings.errorMessage ??
              (readings.isLoading ? 'Loading…' : 'Waiting for device data.'),
          style: TextStyle(
            color: readings.errorMessage != null
                ? AppColors.error
                : AppColors.onSurfaceVariant,
          ),
        ),
      );
    }

    final s = r.spoilage;
    final isSensorError = s.status.toUpperCase().contains('ERROR');
    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Spoilage monitor',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              if (s.status.isNotEmpty) StatusBadge(status: s.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isSensorError
                ? 'A gas sensor isn\'t reporting, so this check may be '
                      'incomplete.'
                : 'Gas levels compared to the baseline taken when the device '
                      'started. A big rise can mean medicine is spoiling.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          _GasRow(
            name: 'CO2',
            detail: 'Carbon dioxide',
            unit: 'ppm',
            gas: s.co2,
          ),
          _GasRow(name: 'H2S', detail: 'Hydrogen sulphide', gas: s.h2s),
          _GasRow(
            name: 'NH3',
            detail: 'Ammonia (MQ137)',
            gas: s.ammonia,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _GasRow extends StatelessWidget {
  const _GasRow({
    required this.name,
    required this.detail,
    required this.gas,
    this.unit,
    this.isLast = false,
  });

  final String name;
  final String detail;
  final GasReading gas;
  final String? unit;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final facts = [
      if (gas.average != null) 'Avg ${_raw(gas.average)}',
      if (gas.baseline != null && gas.baseline! > 0)
        'Baseline ${_raw(gas.baseline)}',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                if (facts.isNotEmpty)
                  Text(
                    facts.join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                gas.hasReading
                    ? '${_raw(gas.current)}${unit == null ? '' : ' $unit'}'
                    : 'No reading',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: gas.hasReading ? AppColors.onSurface : AppColors.error,
                ),
              ),
              if (gas.hasReading && gas.status != null)
                Text(
                  prettyStatus(gas.status!),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor(gas.status!),
                  ),
                )
              else if (gas.hasReading && gas.changePercent != null)
                _ChangeText(percent: gas.changePercent!),
            ],
          ),
        ],
      ),
    );
  }
}

/// "↑ 12.5% vs baseline". Rising gas levels are the worrying direction.
class _ChangeText extends StatelessWidget {
  const _ChangeText({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final color = percent > 20
        ? AppColors.error
        : percent > 5
        ? AppColors.secondary
        : AppColors.zoneLow;
    final icon = percent > 0.05
        ? Icons.arrow_upward_rounded
        : percent < -0.05
        ? Icons.arrow_downward_rounded
        : Icons.remove_rounded;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          '${percent.abs().toStringAsFixed(1)}% vs baseline',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Small shared bits
// ---------------------------------------------------------------------------

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        prettyStatus(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
