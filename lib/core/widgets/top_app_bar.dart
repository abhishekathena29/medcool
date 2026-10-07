import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class MobileTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MobileTopAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 20,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MedCool',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                auth.deviceName.isEmpty ? 'No device linked' : auth.deviceName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  context.read<AuthProvider>().signOut();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(value: 'logout', child: Text('Logout')),
              ],
              child: const Padding(
                padding: EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: AppColors.surfaceContainerHigh,
                  child: Icon(Icons.person_outline, color: AppColors.primary),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class WebTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WebTopAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Container(
          height: preferredSize.height,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.memory_outlined,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  auth.deviceName.isEmpty
                      ? 'No device linked'
                      : auth.deviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton.icon(
                onPressed: () => context.read<AuthProvider>().signOut(),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Logout'),
              ),
            ],
          ),
        );
      },
    );
  }
}
