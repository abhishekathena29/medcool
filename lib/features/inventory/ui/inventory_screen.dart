import 'package:flutter/material.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/features/inventory/ui/mobile_inventory.dart';
import 'package:medcool/features/inventory/ui/web_inventory.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: MobileInventory(),
      desktop: WebInventory(),
    );
  }
}
