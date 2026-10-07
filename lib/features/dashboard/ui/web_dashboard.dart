import 'package:flutter/material.dart';
import 'package:medcool/features/dashboard/provider/dashboard_provider.dart';
import 'package:medcool/features/dashboard/ui/widgets/dashboard_widgets.dart';
import 'package:medcool/features/dashboard/ui/widgets/device_widgets.dart';
import 'package:provider/provider.dart';

class WebDashboard extends StatelessWidget {
  const WebDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardGreeting(provider: provider),
              const SizedBox(height: 12),
              const DeviceStatusBar(),
              const SizedBox(height: 20),
              const ZoneSection(),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final medicines = Column(
                    children: [
                      DashboardStats(provider: provider),
                      const SizedBox(height: 16),
                      ExpiringList(provider: provider),
                    ],
                  );
                  const spoilage = SpoilageCard();
                  if (constraints.maxWidth < 900) {
                    return Column(
                      children: [
                        spoilage,
                        const SizedBox(height: 16),
                        medicines,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(child: spoilage),
                      const SizedBox(width: 16),
                      Expanded(child: medicines),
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
