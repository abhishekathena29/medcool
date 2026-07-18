import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class WelcomeAuthScreen extends StatefulWidget {
  const WelcomeAuthScreen({super.key});

  @override
  State<WelcomeAuthScreen> createState() => _WelcomeAuthScreenState();
}

class _WelcomeAuthScreenState extends State<WelcomeAuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  bool _showLogin = true;

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin(AuthProvider auth) async {
    if (!_loginFormKey.currentState!.validate()) return;
    await auth.signIn(
      email: _loginEmailController.text,
      password: _loginPasswordController.text,
    );
  }

  Future<void> _submitRegister(AuthProvider auth) async {
    if (!_registerFormKey.currentState!.validate()) return;
    await auth.createAccount(
      name: _registerNameController.text,
      email: _registerEmailController.text,
      password: _registerPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF9F6EF), Color(0xFFE4F0EC), Color(0xFFDCE8F2)],
          ),
        ),
        child: SafeArea(
          child: Consumer<AuthProvider>(
            builder: (context, auth, _) {
              final authCard = _AuthCard(
                showLogin: _showLogin,
                onToggle: () => setState(() => _showLogin = !_showLogin),
                loginFormKey: _loginFormKey,
                registerFormKey: _registerFormKey,
                loginEmailController: _loginEmailController,
                loginPasswordController: _loginPasswordController,
                registerNameController: _registerNameController,
                registerEmailController: _registerEmailController,
                registerPasswordController: _registerPasswordController,
                errorMessage: auth.errorMessage,
                isSubmitting: auth.isSubmitting,
                onLogin: () => _submitLogin(auth),
                onRegister: () => _submitRegister(auth),
              );

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 20 : 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: isMobile
                        ? Column(
                            children: [
                              const _HeroPanel(isMobile: true),
                              const SizedBox(height: 24),
                              authCard,
                            ],
                          )
                        : IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Expanded(
                                  flex: 11,
                                  child: _HeroPanel(isMobile: false),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 9,
                                  child: Center(child: authCard),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 28 : 40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandDark, AppColors.brandMid],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDark.withValues(alpha: 0.25),
            blurRadius: 40,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -30,
            child: _Blob(180, Colors.white.withValues(alpha: 0.06)),
          ),
          Positioned(
            left: -40,
            bottom: -60,
            child: _Blob(220, AppColors.accent.withValues(alpha: 0.2)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.medication_liquid,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'MedCool',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isMobile ? 32 : 84),
              Text(
                'Keep every medicine cool, tracked, and tied to your account.',
                style:
                    (isMobile
                            ? Theme.of(context).textTheme.headlineMedium
                            : Theme.of(context).textTheme.displaySmall)
                        ?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sign in to manage your smart fridge. Your device is linked to '
                'your account automatically — no setup codes to remember.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFFC7D7D3),
                  height: 1.6,
                ),
              ),
              SizedBox(height: isMobile ? 22 : 32),
              const Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _HeroStat(value: '25', label: 'Compartments'),
                  _HeroStat(value: '∞', label: 'Meds per slot'),
                  _HeroStat(value: 'Live', label: 'Cooling sensors'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob(this.size, this.color);

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC7D7D3),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.showLogin,
    required this.onToggle,
    required this.loginFormKey,
    required this.registerFormKey,
    required this.loginEmailController,
    required this.loginPasswordController,
    required this.registerNameController,
    required this.registerEmailController,
    required this.registerPasswordController,
    required this.errorMessage,
    required this.isSubmitting,
    required this.onLogin,
    required this.onRegister,
  });

  final bool showLogin;
  final VoidCallback onToggle;
  final GlobalKey<FormState> loginFormKey;
  final GlobalKey<FormState> registerFormKey;
  final TextEditingController loginEmailController;
  final TextEditingController loginPasswordController;
  final TextEditingController registerNameController;
  final TextEditingController registerEmailController;
  final TextEditingController registerPasswordController;
  final String? errorMessage;
  final bool isSubmitting;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDark.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EEE4),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                _ModeChip(
                  label: 'Login',
                  selected: showLogin,
                  onTap: showLogin ? null : onToggle,
                ),
                _ModeChip(
                  label: 'Create Account',
                  selected: !showLogin,
                  onTap: showLogin ? onToggle : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            showLogin ? 'Welcome back' : 'Create your workspace',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.brandDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            showLogin
                ? 'Sign in to load the medicines stored on your device.'
                : 'Set up your account — your device links automatically.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF54656A),
              height: 1.5,
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.onErrorContainer,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(
                        color: AppColors.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: showLogin
                ? Form(
                    key: loginFormKey,
                    child: Column(
                      key: const ValueKey('login'),
                      children: [
                        _InputField(
                          controller: loginEmailController,
                          label: 'Email',
                          icon: Icons.mail_outline,
                        ),
                        const SizedBox(height: 16),
                        _InputField(
                          controller: loginPasswordController,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          obscure: true,
                        ),
                      ],
                    ),
                  )
                : Form(
                    key: registerFormKey,
                    child: Column(
                      key: const ValueKey('register'),
                      children: [
                        _InputField(
                          controller: registerNameController,
                          label: 'Full Name',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        _InputField(
                          controller: registerEmailController,
                          label: 'Email',
                          icon: Icons.mail_outline,
                        ),
                        const SizedBox(height: 16),
                        _InputField(
                          controller: registerPasswordController,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          obscure: true,
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : (showLogin ? onLogin : onRegister),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(showLogin ? 'Sign In' : 'Create Account'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.brandDark : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF54656A),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        if (label == 'Password' && value.trim().length < 6) {
          return 'Password should be at least 6 characters';
        }
        return null;
      },
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }
}
