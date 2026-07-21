import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:medcool/features/inventory/ui/widgets/compartment_grid.dart';
import 'package:medcool/features/inventory/ui/widgets/medicine_slot_panel.dart';
import 'package:provider/provider.dart';

class MobileInventory extends StatelessWidget {
  const MobileInventory({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, _) {
        final selectedSlotId =
            provider.selectedSlotId ?? provider.slotIds.first;
        final selectedMedicines = provider.medicinesForSlot(selectedSlotId);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryCard(provider: provider),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Compartment Matrix',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    selectedSlotId,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: CompartmentSections(
                  coolingSlots: provider.coolingGrid,
                  normalSlots: provider.normalGrid,
                  coolingColumns: InventoryProvider.coolingColumns,
                  normalColumns: InventoryProvider.normalColumns,
                  selectedSlotId: selectedSlotId,
                  onSlotTap: provider.selectSlot,
                  spacing: 8,
                ),
              ),
              const SizedBox(height: 20),
              MedicineSlotPanel(
                slotId: selectedSlotId,
                medicines: selectedMedicines,
                compact: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.provider});

  final InventoryProvider provider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brandDark, AppColors.brandMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap any box to add medicine',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${provider.occupiedSlots}/${provider.totalSlots} compartments filled • Stability ${provider.stability}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: provider.occupancyRate,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
