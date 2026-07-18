import 'package:flutter/material.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/features/dashboard/ui/mobile_dashboard.dart';
import 'package:medcool/features/dashboard/ui/web_dashboard.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: MobileDashboard(),
      desktop: WebDashboard(),
    );
  }
}
