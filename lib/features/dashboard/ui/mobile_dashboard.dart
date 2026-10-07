import 'package:flutter/material.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:medcool/features/dashboard/ui/widgets/device_widgets.dart';
import 'package:provider/provider.dart';

class MobileDashboard extends StatelessWidget {
  const MobileDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardGreeting(provider: provider),
              const SizedBox(height: 12),
              const DeviceStatusBar(),
              const SizedBox(height: 16),
              const ZoneSection(),
              const SizedBox(height: 16),
              const SpoilageCard(),
              const SizedBox(height: 16),
              DashboardStats(provider: provider),
              const SizedBox(height: 16),
              ExpiringList(provider: provider),
            ],
          ),
        );
      },
    );
  }
}
