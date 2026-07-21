import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';
import 'package:medcool/features/auth/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class WelcomeAuthScreen extends StatefulWidget {
  const WelcomeAuthScreen({
    super.key,
    this.initialShowLogin = false,
    this.onBack,
  });

  final bool initialShowLogin;
  final VoidCallback? onBack;

  @override
  State<WelcomeAuthScreen> createState() => _WelcomeAuthScreenState();
}

class _WelcomeAuthScreenState extends State<WelcomeAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late bool _showLogin = widget.initialShowLogin;
  bool _obscure = true;
  bool _acceptsTips = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _showLogin = !_showLogin;
      context.read<AuthProvider>().clearError();
    });
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    if (_showLogin) {
      await auth.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await auth.createAccount(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  void _comingSoon(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider sign-in is coming soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            final form = _AuthForm(
              formKey: _formKey,
              showLogin: _showLogin,
              obscure: _obscure,
              acceptsTips: _acceptsTips,
              nameController: _nameController,
              emailController: _emailController,
              passwordController: _passwordController,
              errorMessage: auth.errorMessage,
              isSubmitting: auth.isSubmitting,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onToggleTips: () => setState(() => _acceptsTips = !_acceptsTips),
              onToggleMode: _toggleMode,
              onSubmit: () => _submit(auth),
              onSocial: _comingSoon,
            );

            if (isMobile) {
              return _MobileLayout(onBack: widget.onBack, form: form);
            }

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1180,
                    maxHeight: 820,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 50,
                          offset: const Offset(0, 24),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: _BrandPanel(onBack: widget.onBack),
                        ),
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 56,
                              vertical: 40,
                            ),
                            child: Center(child: form),
                          ),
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
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({required this.onBack, required this.form});

  final VoidCallback? onBack;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null)
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.onSurface,
                ),
              const _BrandMark(),
            ],
          ),
          const SizedBox(height: 28),
          form,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Left brand / visual panel
// ---------------------------------------------------------------------------
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF3F3F2), Color(0xFFEDEDEC)],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _DotFieldPainter()),
              ),
              Positioned(
                top: -60,
                right: -40,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: 0.12),
                        AppColors.accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(34),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (onBack != null) ...[
                          _CircleButton(
                            icon: Icons.arrow_back,
                            onTap: onBack!,
                          ),
                          const SizedBox(width: 14),
                        ],
                        const _BrandMark(),
                      ],
                    ),
                    const Spacer(),
                    const _FloatingPreview(),
                    const SizedBox(height: 44),
                    const Text(
                      'Cooler, Safer Medicine,\nOne Click Away',
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const SizedBox(
                      width: 340,
                      child: Text(
                        'Sign in to manage your smart cooling device. It links '
                        'to your account automatically — no setup codes.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 18, color: AppColors.onSurface),
        ),
      ),
    );
  }
}

class _FloatingPreview extends StatelessWidget {
  const _FloatingPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.zoneVLowSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.ac_unit_rounded,
              color: AppColors.zoneVLow,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Cooling zone',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '4.2°C · Stable',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(width: 28),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.zoneLow,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.brandDark,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.ac_unit_rounded,
            color: Colors.white,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'MedCool',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _DotFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.onSurface.withValues(alpha: 0.05);
    const gap = 22.0;
    for (double y = 20; y < size.height; y += gap) {
      for (double x = 20; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Right form
// ---------------------------------------------------------------------------
class _AuthForm extends StatelessWidget {
  const _AuthForm({
    required this.formKey,
    required this.showLogin,
    required this.obscure,
    required this.acceptsTips,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.errorMessage,
    required this.isSubmitting,
    required this.onToggleObscure,
    required this.onToggleTips,
    required this.onToggleMode,
    required this.onSubmit,
    required this.onSocial,
  });

  final GlobalKey<FormState> formKey;
  final bool showLogin;
  final bool obscure;
  final bool acceptsTips;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? errorMessage;
  final bool isSubmitting;
  final VoidCallback onToggleObscure;
  final VoidCallback onToggleTips;
  final VoidCallback onToggleMode;
  final VoidCallback onSubmit;
  final ValueChanged<String> onSocial;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: _FormBody(
          showLogin: showLogin,
          obscure: obscure,
          acceptsTips: acceptsTips,
          nameController: nameController,
          emailController: emailController,
          passwordController: passwordController,
          errorMessage: errorMessage,
          isSubmitting: isSubmitting,
          onToggleObscure: onToggleObscure,
          onToggleTips: onToggleTips,
          onToggleMode: onToggleMode,
          onSubmit: onSubmit,
          onSocial: onSocial,
        ),
      ),
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({
    required this.showLogin,
    required this.obscure,
    required this.acceptsTips,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.errorMessage,
    required this.isSubmitting,
    required this.onToggleObscure,
    required this.onToggleTips,
    required this.onToggleMode,
    required this.onSubmit,
    required this.onSocial,
  });

  final bool showLogin;
  final bool obscure;
  final bool acceptsTips;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? errorMessage;
  final bool isSubmitting;
  final VoidCallback onToggleObscure;
  final VoidCallback onToggleTips;
  final VoidCallback onToggleMode;
  final VoidCallback onSubmit;
  final ValueChanged<String> onSocial;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          showLogin ? 'Welcome Back' : 'Create an Account',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          showLogin
              ? 'Sign in to load the medicines on your device.'
              : 'You are a few moments away from getting started!',
          style: const TextStyle(
            fontSize: 14.5,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        if (!showLogin) ...[
          const SizedBox(height: 18),
          _TipsCheckbox(value: acceptsTips, onTap: onToggleTips),
        ],
        if (errorMessage != null) ...[
          const SizedBox(height: 18),
          _ErrorBanner(message: errorMessage!),
        ],
        const SizedBox(height: 22),
        if (!showLogin) ...[
          const _FieldLabel('Full Name'),
          const SizedBox(height: 8),
          _Field(
            controller: nameController,
            hint: 'Enter your name',
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Name is required'
                : null,
          ),
          const SizedBox(height: 18),
        ],
        const _FieldLabel('Email'),
        const SizedBox(height: 8),
        _Field(
          controller: emailController,
          hint: 'Enter your email',
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email is required';
            if (!v.contains('@')) return 'Enter a valid email';
            return null;
          },
        ),
        const SizedBox(height: 18),
        const _FieldLabel('Password'),
        const SizedBox(height: 8),
        _Field(
          controller: passwordController,
          hint: '••••••••••',
          obscure: obscure,
          suffix: IconButton(
            onPressed: onToggleObscure,
            icon: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.onSurfaceVariant,
              size: 20,
            ),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Password is required';
            if (v.trim().length < 6) return 'At least 6 characters';
            return null;
          },
        ),
        if (!showLogin) ...[
          const SizedBox(height: 14),
          const Text(
            'By signing up, you accept MedCool\'s privacy policy and terms of '
            'service.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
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
                : Text(showLogin ? 'Log In' : 'Sign up'),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: const [
            Expanded(child: Divider(color: AppColors.outlineVariant)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'or',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(child: Divider(color: AppColors.outlineVariant)),
          ],
        ),
        const SizedBox(height: 22),
        _SocialButton(
          label: 'Continue with Google',
          icon: Icons.g_mobiledata_rounded,
          onTap: () => onSocial('Google'),
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: 'Continue with Microsoft',
          icon: Icons.window_rounded,
          onTap: () => onSocial('Microsoft'),
        ),
        const SizedBox(height: 26),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                showLogin
                    ? "Don't have an account? "
                    : 'Already have an account? ',
                style: const TextStyle(color: AppColors.onSurfaceVariant),
              ),
              GestureDetector(
                onTap: onToggleMode,
                child: Text(
                  showLogin ? 'Sign up' : 'Log In',
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: suffix,
      ),
    );
  }
}

class _TipsCheckbox extends StatelessWidget {
  const _TipsCheckbox({required this.value, required this.onTap});

  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? AppColors.brandDark : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: value ? AppColors.brandDark : AppColors.outline,
                  width: 1.5,
                ),
              ),
              child: value
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            const Text(
              'Send me tips, updates and offers',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22, color: AppColors.onSurface),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(14),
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
              message,
              style: const TextStyle(
                color: AppColors.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
