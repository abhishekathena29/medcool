import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:medcool/features/inventory/ui/web_inventory.dart';
import 'package:provider/provider.dart';

class MobileInventory extends StatelessWidget {
  const MobileInventory({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final dashboard = context.watch<DashboardProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const InventoryHeader(),
          const SizedBox(height: 12),
          DashboardStats(
            provider: dashboard,
            leading: [boxesFilledTile(inventory)],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: InventoryGrid(provider: inventory, compact: true),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap a box to add or manage its medicines.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          ExpiringList(provider: dashboard),
        ],
      ),
    );
  }
}
