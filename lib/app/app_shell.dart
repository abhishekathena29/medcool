import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/widgets/bottom_nav_bar.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/core/widgets/side_nav_bar.dart';
import 'package:medcool/core/widgets/top_app_bar.dart';
import 'package:medcool/features/alerts/ui/alerts_screen.dart';
import 'package:medcool/features/dashboard/ui/dashboard_screen.dart';
import 'package:medcool/features/inventory/ui/inventory_screen.dart';
import 'package:medcool/features/settings/ui/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  bool _navCollapsed = false;

  final _screens = const [
    DashboardScreen(),
    InventoryScreen(),
    AlertsScreen(),
    SettingsScreen(),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _MobileShell(
        currentIndex: _currentIndex,
        onNavTap: _onNavTap,
        child: _screens[_currentIndex],
      ),
      desktop: _DesktopShell(
        currentIndex: _currentIndex,
        onNavTap: _onNavTap,
        navCollapsed: _navCollapsed,
        onToggleNav: () => setState(() => _navCollapsed = !_navCollapsed),
        child: _screens[_currentIndex],
      ),
    );
  }
}

class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.currentIndex,
    required this.onNavTap,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onNavTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MobileTopAppBar(),
      body: child,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentIndex,
        onTap: onNavTap,
      ),
    );
  }
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.currentIndex,
    required this.onNavTap,
    required this.navCollapsed,
    required this.onToggleNav,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onNavTap;
  final bool navCollapsed;
  final VoidCallback onToggleNav;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navWidth = navCollapsed
        ? SideNavBar.collapsedWidth
        : SideNavBar.expandedWidth;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Row(
            children: [
              SideNavBar(
                currentIndex: currentIndex,
                onTap: onNavTap,
                collapsed: navCollapsed,
              ),
              Expanded(
                child: Column(
                  children: [
                    const WebTopAppBar(),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
          // Handle straddling the nav's right edge.
          AnimatedPositioned(
            duration: SideNavBar.animationDuration,
            curve: Curves.easeOutCubic,
            left: navWidth - 12,
            top: 32,
            child: SideNavToggle(
              collapsed: navCollapsed,
              onPressed: onToggleNav,
            ),
          ),
        ],
      ),
    );
  }
}
