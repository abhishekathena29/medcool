import 'package:flutter/material.dart';
import 'package:medcool/app/app_shell.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/features/auth/ui/welcome_auth_screen.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!auth.isAuthenticated) {
          return const WelcomeAuthScreen();
        }

        return const AppShell();
      },
    );
  }
}
