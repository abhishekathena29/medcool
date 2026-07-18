import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:medcool/features/inventory/ui/widgets/compartment_grid.dart';
import 'package:medcool/features/inventory/ui/widgets/medicine_slot_panel.dart';
import 'package:provider/provider.dart';

class WebInventory extends StatelessWidget {
  const WebInventory({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, _) {
        final selectedSlotId =
            provider.selectedSlotId ?? provider.slotIds.first;
        final selectedMedicines = provider.medicinesForSlot(selectedSlotId);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 24,
                runSpacing: 24,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 420,
                    child: Text(
                      'Tap a compartment to view or fill it. Coloured dots indicate zone and stock status.',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                    ),
                  ),
                  _InventoryStat(
                    label: 'Occupied',
                    value: '${provider.occupiedSlots}/${provider.totalSlots}',
                  ),
                  _InventoryStat(
                    label: 'Avg Temp',
                    value: '${provider.avgTemp.toStringAsFixed(1)}°C',
                  ),
                  _InventoryStat(label: 'Stability', value: provider.stability),
                ],
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final gridCard = Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 26,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: CompartmentSections(
                      coolingSlots: provider.coolingGrid,
                      normalSlots: provider.normalGrid,
                      coolingColumns: InventoryProvider.coolingColumns,
                      normalColumns: InventoryProvider.normalColumns,
                      selectedSlotId: selectedSlotId,
                      onSlotTap: provider.selectSlot,
                      spacing: 12,
                    ),
                  );
                  final panel = MedicineSlotPanel(
                    slotId: selectedSlotId,
                    medicines: selectedMedicines,
                  );
                  if (constraints.maxWidth < 1080) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        gridCard,
                        const SizedBox(height: 24),
                        panel,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: gridCard),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: panel),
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

class _InventoryStat extends StatelessWidget {
  const _InventoryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 10),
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
