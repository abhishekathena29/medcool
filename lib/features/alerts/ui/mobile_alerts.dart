import 'package:flutter/material.dart';
import 'package:medcool/features/alerts/ui/alerts_view.dart';

class MobileAlerts extends StatelessWidget {
  const MobileAlerts({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlertsView(padding: EdgeInsets.fromLTRB(16, 12, 16, 100));
  }
}
