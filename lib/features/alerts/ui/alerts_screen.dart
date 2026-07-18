import 'package:flutter/material.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/features/alerts/ui/mobile_alerts.dart';
import 'package:medcool/features/alerts/ui/web_alerts.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(mobile: MobileAlerts(), desktop: WebAlerts());
  }
}
