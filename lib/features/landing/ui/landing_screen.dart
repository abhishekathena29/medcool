import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/widgets/responsive_layout.dart';

/// Public marketing page shown before authentication. Minimalist black-on-white
/// layout with a single restrained accent, echoing the reference design.
class LandingScreen extends StatefulWidget {
  const LandingScreen({
    super.key,
    required this.onLogin,
    required this.onSignup,
  });

  final VoidCallback onLogin;
  final VoidCallback onSignup;

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _scrollController = ScrollController();
  final _featuresKey = GlobalKey();
  final _faqKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            _NavBar(
              isMobile: isMobile,
              onLogin: widget.onLogin,
              onSignup: widget.onSignup,
              onFeatures: () => _scrollTo(_featuresKey),
              onFaq: () => _scrollTo(_faqKey),
            ),
            _Hero(
              isMobile: isMobile,
              onGetStarted: widget.onSignup,
              onSeeFeatures: () => _scrollTo(_featuresKey),
            ),
            const _TrustStrip(),
            _SplitFeature(isMobile: isMobile, onCreate: widget.onSignup),
            _FeatureCards(key: _featuresKey, isMobile: isMobile),
            _Faq(key: _faqKey, isMobile: isMobile),
            _CtaBanner(isMobile: isMobile, onGetStarted: widget.onSignup),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

double _hPad(bool isMobile) => isMobile ? 22 : 64;
const double _maxContent = 1180;

// ---------------------------------------------------------------------------
// Navigation bar
// ---------------------------------------------------------------------------
class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.isMobile,
    required this.onLogin,
    required this.onSignup,
    required this.onFeatures,
    required this.onFaq,
  });

  final bool isMobile;
  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final VoidCallback onFeatures;
  final VoidCallback onFaq;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : _hPad(isMobile),
        vertical: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Row(
            children: [
              const Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _Logo(),
                ),
              ),
              if (!isMobile) ...[
                _NavLink('Features', onFeatures),
                _NavLink('FAQ', onFaq),
                const SizedBox(width: 8),
              ],
              TextButton(
                onPressed: onLogin,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 14),
                ),
                child: Text(
                  'Log in',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isMobile ? 13.5 : 14,
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 6 : 8),
              ElevatedButton(
                onPressed: onSignup,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 22,
                    vertical: isMobile ? 10 : 12,
                  ),
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isMobile ? 13.5 : 14,
                  ),
                ),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: AppColors.onSurfaceVariant),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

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
        const Flexible(
          child: Text(
            'MedCool',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------
class _Hero extends StatelessWidget {
  const _Hero({
    required this.isMobile,
    required this.onGetStarted,
    required this.onSeeFeatures,
  });

  final bool isMobile;
  final VoidCallback onGetStarted;
  final VoidCallback onSeeFeatures;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        const _Pill(text: 'Smart medicine cold-chain'),
        const SizedBox(height: 22),
        Text(
          'Keep Every Medicine\nPerfectly Cool.',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: isMobile ? 40 : 60,
            height: 1.05,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'MedCool links your smart cooling device to your account '
            'automatically — track temperature, expiry and stock across '
            'dedicated cooling and ambient compartments, in real time.',
            textAlign: isMobile ? TextAlign.center : TextAlign.start,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: [
            ElevatedButton(
              onPressed: onGetStarted,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 18,
                ),
              ),
              child: const Text('Get Started'),
            ),
            OutlinedButton(
              onPressed: onSeeFeatures,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 18,
                ),
              ),
              child: const Text('See Features'),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        _hPad(isMobile),
        isMobile ? 24 : 48,
        _hPad(isMobile),
        isMobile ? 40 : 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: isMobile
              ? Column(
                  children: [
                    copy,
                    const SizedBox(height: 44),
                    const _DeviceVisual(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: 40),
                    const Expanded(flex: 5, child: _DeviceVisual()),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A stylised preview of the device: a small cooling column beside the 3×3
/// ambient grid, with a couple of floating stat chips — echoing the product's
/// real compartment layout.
class _DeviceVisual extends StatelessWidget {
  const _DeviceVisual();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.02,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Flexible(child: _Logo()),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.zoneLowSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Live',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.zoneLow,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Cooling column
                        Expanded(
                          flex: 1,
                          child: _MiniZone(
                            count: 3,
                            columns: 1,
                            tint: AppColors.zoneVLowSoft,
                            dot: AppColors.zoneVLow,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Ambient grid
                        Expanded(
                          flex: 3,
                          child: _MiniZone(
                            count: 9,
                            columns: 3,
                            tint: AppColors.surfaceContainer,
                            dot: AppColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Floating stat chips
            const Positioned(
              left: -10,
              bottom: 40,
              child: _StatChip(
                icon: Icons.thermostat_rounded,
                label: 'Temperature',
                value: '4.2°C',
              ),
            ),
            const Positioned(
              right: -8,
              top: 90,
              child: _StatChip(
                icon: Icons.grid_view_rounded,
                label: 'Compartments',
                value: '12 zones',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniZone extends StatelessWidget {
  const _MiniZone({
    required this.count,
    required this.columns,
    required this.tint,
    required this.dot,
  });

  final int count;
  final int columns;
  final Color tint;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: count,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: columns == 1 ? 0.82 : 1,
      ),
      itemBuilder: (context, i) {
        return Container(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(7),
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.onSurface),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trust strip
// ---------------------------------------------------------------------------
class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: _hPad(isMobile), vertical: 26),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant),
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 18,
            spacing: 24,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: const [
              _TrustStat(value: '±0.5°C', label: 'Cooling accuracy'),
              _TrustStat(value: '12', label: 'Smart compartments'),
              _TrustStat(value: '24/7', label: 'Live monitoring'),
              _TrustStat(value: 'Auto', label: 'Device pairing'),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustStat extends StatelessWidget {
  const _TrustStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Split feature block
// ---------------------------------------------------------------------------
class _SplitFeature extends StatelessWidget {
  const _SplitFeature({required this.isMobile, required this.onCreate});

  final bool isMobile;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Two Dedicated Zones,\nOne Simple App',
          style: TextStyle(
            fontSize: isMobile ? 30 : 40,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'A cooling block for temperature-sensitive medicine and a wider '
          'ambient block for everything else — each compartment tracked '
          'individually.',
          style: TextStyle(
            fontSize: 15.5,
            height: 1.6,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        const _CheckRow('Real-time temperature & humidity per zone'),
        const _CheckRow('Automatic expiry and low-stock tracking'),
        const _CheckRow('Your device links to your account — no setup codes'),
        const SizedBox(height: 26),
        ElevatedButton(
          onPressed: onCreate,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          ),
          child: const Text('Create Account'),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: _hPad(isMobile), vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: isMobile
              ? Column(
                  children: [
                    const _ZonePreviewCard(),
                    const SizedBox(height: 40),
                    text,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(flex: 5, child: _ZonePreviewCard()),
                    const SizedBox(width: 56),
                    Expanded(flex: 6, child: text),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.brandDark,
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(Icons.check, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZonePreviewCard extends StatelessWidget {
  const _ZonePreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Expanded(
                child: _ZoneHeader(
                  icon: Icons.ac_unit_rounded,
                  title: 'Cooling',
                  sub: '2–8°C',
                  color: AppColors.zoneVLow,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: _ZoneHeader(
                  icon: Icons.inventory_2_outlined,
                  title: 'Ambient',
                  sub: 'Room temp',
                  color: AppColors.zoneAmbient,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                Expanded(
                  child: _MiniZone(
                    count: 3,
                    columns: 1,
                    tint: AppColors.zoneVLowSoft,
                    dot: AppColors.zoneVLow,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: _MiniZone(
                    count: 9,
                    columns: 3,
                    tint: AppColors.surfaceContainer,
                    dot: AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneHeader extends StatelessWidget {
  const _ZoneHeader({
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: color),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Feature cards
// ---------------------------------------------------------------------------
class _FeatureCards extends StatelessWidget {
  const _FeatureCards({super.key, required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    const cards = [
      _FeatureCardData(
        icon: Icons.thermostat_rounded,
        title: 'Real-Time Cooling',
        body:
            'Live temperature, humidity and gas readings straight from your '
            'device so you always know your medicine is stored safely.',
        tint: AppColors.accentSoft,
      ),
      _FeatureCardData(
        icon: Icons.event_available_outlined,
        title: 'Expiry Tracking',
        body:
            'Every compartment flags expiring and low-stock medicine early, so '
            'nothing slips past its date unnoticed.',
        tint: Color(0xFFFBF4E7),
      ),
      _FeatureCardData(
        icon: Icons.link_rounded,
        title: 'Automatic Device Link',
        body:
            'Your cooling unit maps to your account the moment you sign up — no '
            'pairing codes, no manual setup.',
        tint: Color(0xFFFBEEF3),
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: _hPad(isMobile), vertical: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Column(
            children: [
              const _SectionTitle(
                title: 'Everything You Need to Stay in Control',
                subtitle:
                    'Purpose-built tools for safe, organised medicine storage.',
              ),
              const SizedBox(height: 40),
              isMobile
                  ? Column(
                      children: [
                        for (final c in cards) ...[
                          _FeatureCard(data: c),
                          const SizedBox(height: 18),
                        ],
                      ],
                    )
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            Expanded(child: _FeatureCard(data: cards[i])),
                            if (i != cards.length - 1)
                              const SizedBox(width: 20),
                          ],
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

class _FeatureCardData {
  const _FeatureCardData({
    required this.icon,
    required this.title,
    required this.body,
    required this.tint,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color tint;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.data});

  final _FeatureCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: data.tint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(data.icon, color: AppColors.onSurface),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_outward_rounded,
                color: AppColors.onSurface,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width < 800 ? 28 : 38,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            height: 1.15,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// FAQ
// ---------------------------------------------------------------------------
class _Faq extends StatelessWidget {
  const _Faq({super.key, required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    const items = [
      _FaqData(
        'What can I do with MedCool?',
        'Track every medicine stored in your smart cooling device — monitor '
            'temperature and humidity live, and get expiry and low-stock alerts '
            'for each compartment.',
      ),
      _FaqData(
        'Is my data safe and secure?',
        'Yes. Your account is protected with secure authentication and your '
            'data is stored privately, tied only to your signed-in account.',
      ),
      _FaqData(
        'Do I need to pair my device manually?',
        'No. Your device is mapped to your account automatically at sign-up — '
            'there are no codes to enter.',
      ),
      _FaqData(
        'What platforms is MedCool available on?',
        'MedCool runs on web, mobile and desktop from a single account, so your '
            'inventory stays in sync everywhere.',
      ),
    ];

    final faqList = Column(
      children: [
        for (final item in items) _FaqTile(data: item),
      ],
    );

    final contactCard = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Don't see the answer you need?",
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "That's ok. Drop us a message and we'll get back to you as soon as "
            'we can.',
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
            child: const Text('Contact us'),
          ),
        ],
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: _hPad(isMobile), vertical: 60),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Column(
            children: [
              const _SectionTitle(
                title: 'Frequently Asked Questions',
                subtitle: 'The questions we hear most often.',
              ),
              const SizedBox(height: 40),
              isMobile
                  ? Column(
                      children: [
                        faqList,
                        const SizedBox(height: 20),
                        contactCard,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: faqList),
                        const SizedBox(width: 28),
                        Expanded(flex: 2, child: contactCard),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqData {
  const _FaqData(this.question, this.answer);

  final String question;
  final String answer;
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.data});

  final _FaqData data;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(vertical: 6),
          childrenPadding: const EdgeInsets.only(bottom: 18, right: 32),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          onExpansionChanged: (v) => setState(() => _open = v),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            widget.data.question,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          trailing: Icon(
            _open ? Icons.remove : Icons.add,
            color: AppColors.onSurface,
          ),
          children: [
            Text(
              widget.data.answer,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CTA banner
// ---------------------------------------------------------------------------
class _CtaBanner extends StatelessWidget {
  const _CtaBanner({required this.isMobile, required this.onGetStarted});

  final bool isMobile;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: _hPad(isMobile), vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 28 : 56,
              vertical: isMobile ? 44 : 64,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.brandDark, AppColors.brandMid],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Text(
                  'Take Full Control of Your\nMedicine Storage Today',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isMobile ? 26 : 36,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.8,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Start monitoring your cold-chain and build safer storage '
                  'habits from day one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 26),
                ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.onSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 18,
                    ),
                  ),
                  child: const Text('Get Started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Footer
// ---------------------------------------------------------------------------
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    const brand = SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Logo(),
          SizedBox(height: 14),
          Text(
            'Smart cold-chain storage that keeps every medicine tracked, '
            'cooled and accounted for.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.6,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
    const cols = [
      _FooterCol(
        title: 'Product',
        links: ['Features', 'How it works', 'Pricing'],
      ),
      _FooterCol(title: 'Resources', links: ['Blog', 'Support', 'Guides']),
      _FooterCol(title: 'Company', links: ['About', 'Privacy', 'Terms']),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        _hPad(isMobile),
        50,
        _hPad(isMobile),
        30,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: Column(
            children: [
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    brand,
                    const SizedBox(height: 30),
                    for (final c in cols) ...[c, const SizedBox(height: 24)],
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(flex: 2, child: brand),
                    for (final c in cols) Expanded(child: c),
                  ],
                ),
              const SizedBox(height: 40),
              const Divider(color: AppColors.outlineVariant, height: 1),
              const SizedBox(height: 20),
              Text(
                '© 2025 MedCool. All rights reserved.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterCol extends StatelessWidget {
  const _FooterCol({required this.title, required this.links});

  final String title;
  final List<String> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              link,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
