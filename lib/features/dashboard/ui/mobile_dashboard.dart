import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/readings/provider/readings_provider.dart';
import 'package:provider/provider.dart';

class MobileDashboard extends StatelessWidget {
  const MobileDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        final expiringSoon = provider.expiringSoon;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCard(provider: provider),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Medicines',
                      value: '${provider.totalMedicines}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Expiring',
                      value: '${provider.expiringCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Soonest expiry',
                child: expiringSoon.isEmpty
                    ? const Text('No medicines linked to this user yet.')
                    : Column(
                        children: expiringSoon.map((item) {
                          final isUrgent = (item['daysLeft'] as int) <= 30;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: isUrgent
                                        ? AppColors.errorContainer
                                        : AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.schedule, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] as String,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${item['zone']} • ${item['daysLeft']} days left',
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
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Recent compartments',
                child: provider.inventoryItems.isEmpty
                    ? const Text(
                        'Inventory will appear here after you fill a compartment.',
                      )
                    : Column(
                        children: provider.inventoryItems.map((medicine) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MedicineTile(medicine: medicine),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.provider});

  final DashboardProvider provider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12323A), Color(0xFF285F59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provider.deviceName,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: const Color(0xFFD8E8E3)),
          ),
          const SizedBox(height: 8),
          Text(
            provider.userName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            provider.nextIntake['note'] ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 20),
          Consumer<ReadingsProvider>(
            builder: (context, readings, _) {
              final r = readings.latest;
              final chips = <Widget>[];
              if (r != null) {
                chips.addAll([
                  _Chip(label: 'Temp ${r.temperatureC.toStringAsFixed(1)}°C'),
                  _Chip(label: 'Humidity ${r.humidity.toStringAsFixed(0)}%'),
                  _Chip(label: 'CO₂ ${r.co2Ppm} ppm'),
                  _Chip(label: 'Fan ${r.fanStatus}'),
                  _Chip(label: 'Risk ${r.spoilageRisk}'),
                ]);
              } else {
                chips.add(_Chip(
                    label: readings.isLoading
                        ? 'Loading sensors…'
                        : 'No live readings'));
              }
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: chips,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _MedicineTile extends StatelessWidget {
  const _MedicineTile({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.medication_outlined),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                medicine.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${medicine.compartmentId} • ${DateFormat('dd MMM yyyy').format(medicine.expirationDate)}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
