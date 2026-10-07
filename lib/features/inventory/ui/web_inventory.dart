import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:medcool/features/inventory/ui/widgets/compartment_grid.dart';
import 'package:medcool/features/inventory/ui/widgets/medicine_slot_panel.dart';
import 'package:medcool/features/readings/provider/readings_provider.dart';
import 'package:provider/provider.dart';

class WebInventory extends StatelessWidget {
  const WebInventory({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final dashboard = context.watch<DashboardProvider>();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Give the grid most of the viewport so it stays large, while the
        // stats above and the expiry list below remain a short scroll away.
        final gridHeight = (constraints.maxHeight * 0.62).clamp(360.0, 640.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InventoryHeader(),
              const SizedBox(height: 16),
              DashboardStats(
                provider: dashboard,
                leading: [boxesFilledTile(inventory)],
              ),
              const SizedBox(height: 16),
              Container(
                height: gridHeight,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: InventoryGrid(provider: inventory),
              ),
              const SizedBox(height: 8),
              const Text(
                'Click a box to add or manage its medicines.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              ExpiringList(provider: dashboard),
            ],
          ),
        );
      },
    );
  }
}

/// Page title for the inventory screen.
class InventoryHeader extends StatelessWidget {
  const InventoryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Inventory',
      style: Theme.of(
        context,
      ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

StatTile boxesFilledTile(InventoryProvider provider) => StatTile(
  label: 'Boxes filled',
  value: '${provider.occupiedSlots}/${provider.totalSlots}',
);

/// The compartment grid with live zone temperatures under each section name.
class InventoryGrid extends StatelessWidget {
  const InventoryGrid({
    super.key,
    required this.provider,
    this.compact = false,
  });

  final InventoryProvider provider;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final reading = context.watch<ReadingsProvider>().latest;
    String? temp(double? value) =>
        value == null ? null : '${value.toStringAsFixed(1)}°C';
    return CompartmentSections(
      cooling: provider.coolingCompartment,
      normalSlots: provider.normalGrid,
      normalColumns: InventoryProvider.normalColumns,
      spacing: compact ? 8 : 12,
      coolingInfo: temp(reading?.coldZone.temperature),
      normalInfo: temp(reading?.normalZone.temperature),
      onSlotTap: (slotId) =>
          showCompartmentSheet(context, slotId: slotId, compact: compact),
    );
  }
}
