import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/core/models/sensor_reading.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/readings/provider/readings_provider.dart';
import 'package:provider/provider.dart';

class WebDashboard extends StatelessWidget {
  const WebDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF12323A),
                      Color(0xFF285F59),
                      Color(0xFFCC9250),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 18,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 420,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.deviceName,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Welcome back, ${provider.userName}',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Dashboard shows medicines for the signed-in user and live sensor readings from your device.',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                ),
                          ),
                        ],
                      ),
                    ),
                    _MetricBox(
                      label: 'Medicines',
                      value: '${provider.totalMedicines}',
                    ),
                    _MetricBox(
                      label: 'Expiring Soon',
                      value: '${provider.expiringCount}',
                    ),
                    _MetricBox(
                      label: 'Low Stock',
                      value: '${provider.lowStockCount}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 1080;
                  final left = Column(
                    children: [
                      _Panel(
                        title: 'Inventory preview',
                        child: provider.inventoryItems.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(8),
                                child: Text(
                                  'No medicines yet. Open Inventory and click an empty compartment to add one.',
                                ),
                              )
                            : Column(
                                children: provider.inventoryItems.map((
                                  medicine,
                                ) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 14,
                                    ),
                                    child: _MedicineRow(medicine: medicine),
                                  );
                                }).toList(),
                              ),
                      ),
                      const SizedBox(height: 24),
                      _Panel(
                        title: 'Expiry watchlist',
                        child: provider.expiringSoon.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(8),
                                child: Text('Nothing scheduled yet.'),
                              )
                            : Column(
                                children: provider.expiringSoon.map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 14,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 54,
                                          height: 54,
                                          decoration: BoxDecoration(
                                            color:
                                                (item['daysLeft'] as int) <= 30
                                                ? AppColors.errorContainer
                                                : AppColors
                                                      .surfaceContainerLow,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                          child: const Icon(
                                            Icons.hourglass_bottom_outlined,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['name'] as String,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Text(
                                                '${item['zone']} • ${item['daysLeft']} days remaining',
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                    ],
                  );
                  final right = Column(
                    children: [
                      _Panel(
                        title: 'Live cooling sensors',
                        child: Consumer<ReadingsProvider>(
                          builder: (context, readings, _) {
                            return _ReadingsBlock(
                              reading: readings.latest,
                              isLoading: readings.isLoading,
                              error: readings.errorMessage,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      _Panel(
                        title: 'Next action',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.nextIntake['name'] ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(provider.nextIntake['dosage'] ?? ''),
                            const SizedBox(height: 6),
                            Text(provider.nextIntake['time'] ?? ''),
                            const SizedBox(height: 12),
                            Text(provider.nextIntake['note'] ?? ''),
                          ],
                        ),
                      ),
                    ],
                  );
                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        left,
                        const SizedBox(height: 24),
                        right,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: left),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: right),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _MedicineRow extends StatelessWidget {
  const _MedicineRow({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.medication_outlined),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                medicine.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '${medicine.compartmentId} • ${medicine.typeLabel} • ${medicine.quantity} ${medicine.unitLabel ?? 'units'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          DateFormat('dd MMM yyyy').format(medicine.expirationDate),
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

class _ReadingsBlock extends StatelessWidget {
  const _ReadingsBlock({
    required this.reading,
    required this.isLoading,
    required this.error,
  });

  final SensorReading? reading;
  final bool isLoading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return _StatusRow(
        label: 'Sensor error',
        value: error!,
        valueColor: AppColors.error,
      );
    }
    if (reading == null) {
      return _StatusRow(
        label: isLoading ? 'Loading…' : 'No readings',
        value: isLoading ? '—' : 'Waiting for device',
      );
    }

    final r = reading!;
    final spoilageColor = switch (r.spoilageLevel) {
      SpoilageLevel.high => AppColors.error,
      SpoilageLevel.medium => const Color(0xFFCC9250),
      SpoilageLevel.low => const Color(0xFF2E7D32),
      _ => AppColors.onSurfaceVariant,
    };
    return Column(
      children: [
        _StatusRow(
          label: 'Temperature',
          value: '${r.temperatureC.toStringAsFixed(1)}°C',
          subtitle: 'Target ${r.targetTempC.toStringAsFixed(1)}°C',
        ),
        const SizedBox(height: 10),
        _StatusRow(
          label: 'Humidity',
          value: '${r.humidity.toStringAsFixed(1)}%',
        ),
        const SizedBox(height: 10),
        _StatusRow(label: 'CO₂', value: '${r.co2Ppm} ppm'),
        const SizedBox(height: 10),
        _StatusRow(label: 'H₂', value: '${r.h2}'),
        const SizedBox(height: 10),
        _StatusRow(label: 'NH₃ (MQ137)', value: '${r.mq137}'),
        const SizedBox(height: 10),
        _StatusRow(
          label: 'Fan',
          value: r.fanStatus.toUpperCase(),
          valueColor: r.fanOn ? const Color(0xFF2E7D32) : AppColors.outline,
        ),
        const SizedBox(height: 10),
        _StatusRow(
          label: 'Spoilage risk',
          value: r.spoilageRisk.toUpperCase(),
          valueColor: spoilageColor,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Device: ${r.device}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
