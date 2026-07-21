import 'package:flutter/material.dart';
import 'package:medcool/app/app_shell.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:medcool/features/auth/ui/welcome_auth_screen.dart';
import 'package:medcool/features/landing/ui/landing_screen.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Which public (unauthenticated) view is showing.
  bool _showAuth = false;
  bool _authShowLogin = false;

  void _openAuth({required bool showLogin}) {
    setState(() {
      _showAuth = true;
      _authShowLogin = showLogin;
    });
  }

  void _backToLanding() {
    context.read<AuthProvider>().clearError();
    setState(() => _showAuth = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (auth.isAuthenticated) {
          return const AppShell();
        }

        if (_showAuth) {
          return WelcomeAuthScreen(
            initialShowLogin: _authShowLogin,
            onBack: _backToLanding,
          );
        }

        return LandingScreen(
          onLogin: () => _openAuth(showLogin: true),
          onSignup: () => _openAuth(showLogin: false),
        );
      },
    );
  }
}
