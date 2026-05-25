import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_logo.dart';

class WebsiteScreen extends StatefulWidget {
  const WebsiteScreen({super.key});

  @override
  State<WebsiteScreen> createState() => _WebsiteScreenState();
}

class _WebsiteScreenState extends State<WebsiteScreen> {
  final featuresKey = GlobalKey();
  final supportKey = GlobalKey();
  final downloadKey = GlobalKey();

  Future<void> _openDownload() async {
    final uri = Uri.base.resolve('/downloads/e-kalma.apk');
    final didLaunch = await launchUrl(uri, webOnlyWindowName: '_self');

    if (!didLaunch && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download is not available yet.')),
      );
    }
  }

  Future<void> _openWebApp() async {
    final uri = Uri.base.resolve('/?app=1');
    final didLaunch = await launchUrl(uri, webOnlyWindowName: '_self');

    if (!didLaunch && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the web app.')),
      );
    }
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return;

    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.frost,
      body: SelectionArea(
        child: CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _WebsiteNavDelegate(
                onFeaturesTap: () => _scrollTo(featuresKey),
                onSupportTap: () => _scrollTo(supportKey),
                onDownloadTap: () => _scrollTo(downloadKey),
              ),
            ),
            SliverToBoxAdapter(
              child: _HeroSection(
                onDownload: _openDownload,
                onOpenApp: _openWebApp,
                onLearnMore: () => _scrollTo(featuresKey),
              ),
            ),
            SliverToBoxAdapter(
              key: featuresKey,
              child: const _FeatureSection(),
            ),
            SliverToBoxAdapter(key: supportKey, child: const _SupportSection()),
            SliverToBoxAdapter(
              key: downloadKey,
              child: _DownloadSection(onDownload: _openDownload),
            ),
            const SliverToBoxAdapter(child: _FooterSection()),
          ],
        ),
      ),
    );
  }
}

class _WebsiteNavDelegate extends SliverPersistentHeaderDelegate {
  final VoidCallback onFeaturesTap;
  final VoidCallback onSupportTap;
  final VoidCallback onDownloadTap;

  const _WebsiteNavDelegate({
    required this.onFeaturesTap,
    required this.onSupportTap,
    required this.onDownloadTap,
  });

  @override
  double get minExtent => 76;

  @override
  double get maxExtent => 76;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        border: const Border(bottom: BorderSide(color: AppColors.line)),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 720;

                  return Row(
                    children: [
                      const _BrandLockup(compact: true),
                      const Spacer(),
                      if (!compact) ...[
                        _NavTextButton(
                          label: 'Features',
                          onPressed: onFeaturesTap,
                        ),
                        _NavTextButton(
                          label: 'Support',
                          onPressed: onSupportTap,
                        ),
                        const SizedBox(width: 8),
                      ],
                      FilledButton.icon(
                        onPressed: onDownloadTap,
                        icon: const Icon(Icons.download_rounded, size: 19),
                        label: Text(compact ? 'Download' : 'Download App'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _WebsiteNavDelegate oldDelegate) {
    return oldDelegate.onFeaturesTap != onFeaturesTap ||
        oldDelegate.onSupportTap != onSupportTap ||
        oldDelegate.onDownloadTap != onDownloadTap;
  }
}

class _HeroSection extends StatelessWidget {
  final VoidCallback onDownload;
  final VoidCallback onOpenApp;
  final VoidCallback onLearnMore;

  const _HeroSection({
    required this.onDownload,
    required this.onOpenApp,
    required this.onLearnMore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 660),
      decoration: const BoxDecoration(color: AppColors.frost),
      child: Stack(
        children: [
          Positioned.fill(child: _HeroBackdrop()),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 46, 18, 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 920;
                      final titleStyle = TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: wide ? 64 : 42,
                        height: 1.02,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      );

                      final copy = Column(
                        crossAxisAlignment: wide
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          const _BrandLockup(compact: false),
                          const SizedBox(height: 34),
                          Text(
                            'A safe space to share, heal, and grow.',
                            textAlign: wide ? TextAlign.left : TextAlign.center,
                            style: titleStyle,
                          ),
                          const SizedBox(height: 22),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: wide ? 590 : 680,
                            ),
                            child: Text(
                              'E-Kalma supports students and young people with mood tracking, guided journaling, self-care tools, AI emotional support, and counselor connections.',
                              textAlign: wide
                                  ? TextAlign.left
                                  : TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 18,
                                height: 1.55,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          _HeroActions(
                            onDownload: onDownload,
                            onOpenApp: onOpenApp,
                            centered: !wide,
                          ),
                          const SizedBox(height: 28),
                          _TrustStrip(centered: !wide),
                        ],
                      );

                      if (!wide) {
                        return Column(
                          children: [
                            copy,
                            const SizedBox(height: 42),
                            const _PhoneShowcase(),
                          ],
                        );
                      }

                      return SizedBox(
                        width: constraints.maxWidth,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Positioned(
                              right: 0,
                              top: -10,
                              bottom: -24,
                              child: SizedBox(
                                width: 430,
                                child: _PhoneShowcase(),
                              ),
                            ),
                            SizedBox(width: 670, child: copy),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBackdrop extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.frost, Color(0xFFEAF4E4), Color(0xFFF9F1E8)],
            ),
          ),
        ),
        Positioned(
          right: -120,
          top: 34,
          child: Opacity(
            opacity: 0.12,
            child: Image.asset(
              appLogoAsset,
              width: 640,
              height: 310,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        const Positioned.fill(
          child: CustomPaint(painter: _HeroPatternPainter()),
        ),
      ],
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  const _HeroPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final greenPaint = Paint()
      ..color = const Color(0xFF9CAF62).withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    final warmPaint = Paint()
      ..color = const Color(0xFFEBA76C).withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final leftRibbon = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.16,
        size.height * 0.62,
        size.width * 0.32,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    final rightRibbon = Path()
      ..moveTo(size.width, size.height * 0.22)
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.34,
        size.width * 0.9,
        size.height * 0.62,
      )
      ..lineTo(size.width, size.height * 0.78)
      ..close();

    canvas.drawPath(leftRibbon, greenPaint);
    canvas.drawPath(rightRibbon, warmPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroActions extends StatelessWidget {
  final VoidCallback onDownload;
  final VoidCallback onOpenApp;
  final bool centered;

  const _HeroActions({
    required this.onDownload,
    required this.onOpenApp,
    required this.centered,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      FilledButton.icon(
        onPressed: onDownload,
        icon: const Icon(Icons.android_rounded),
        label: const Text('Download Android APK'),
      ),
      OutlinedButton.icon(
        onPressed: onOpenApp,
        icon: const Icon(Icons.open_in_browser_rounded),
        label: const Text('Open Web App'),
      ),
    ];

    return Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      spacing: 12,
      runSpacing: 12,
      children: children,
    );
  }
}

class _TrustStrip extends StatelessWidget {
  final bool centered;

  const _TrustStrip({required this.centered});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      spacing: 10,
      runSpacing: 10,
      children: const [
        _TrustBadge(icon: Icons.lock_outline, label: '100% confidential'),
        _TrustBadge(icon: Icons.psychology_alt_outlined, label: 'AI support'),
        _TrustBadge(
          icon: Icons.verified_user_outlined,
          label: 'Counselor care',
        ),
      ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.pineGreen),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  final bool compact;

  const _BrandLockup({required this.compact});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(
          width: compact ? 92 : 154,
          height: compact ? 42 : 72,
          borderRadius: BorderRadius.circular(8),
        ),
        if (!compact) ...[
          const SizedBox(width: 18),
          Container(width: 1, height: 48, color: AppColors.line),
          const SizedBox(width: 18),
          const Text(
            'Your mind.\nYour peace.\nYour support.',
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 14,
              height: 1.22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}

class _NavTextButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _NavTextButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}

class _PhoneShowcase extends StatelessWidget {
  const _PhoneShowcase();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(360.0, constraints.maxWidth);
          return SizedBox(
            width: width,
            height: width * 1.42,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Transform.rotate(
                    angle: -0.055,
                    child: _PhoneFrame(width: width * 0.72),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final double width;

  const _PhoneFrame({required this.width});

  @override
  Widget build(BuildContext context) {
    final height = width * 1.92;

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: const Color(0xFF111812),
        borderRadius: BorderRadius.circular(width * 0.16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 36,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.13),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: Color(0xFFFBFDF8)),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  width * 0.075,
                  width * 0.17,
                  width * 0.075,
                  width * 0.075,
                ),
                child: const _PhoneContent(),
              ),
              Positioned(
                top: width * 0.034,
                left: width * 0.34,
                right: width * 0.34,
                child: Container(
                  height: width * 0.046,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneContent extends StatelessWidget {
  const _PhoneContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.mint,
              child: Icon(Icons.eco, color: AppColors.pineGreen, size: 16),
            ),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Good morning',
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
            Icon(
              Icons.notifications_none,
              color: AppColors.mutedText,
              size: 18,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.pineGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How do you feel today?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: 11),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TinyMood(
                    icon: Icons.sentiment_very_dissatisfied,
                    color: Color(0xFFE95A4A),
                  ),
                  _TinyMood(
                    icon: Icons.sentiment_dissatisfied,
                    color: Color(0xFFF5A623),
                  ),
                  _TinyMood(
                    icon: Icons.sentiment_neutral,
                    color: Color(0xFF7D8791),
                  ),
                  _TinyMood(
                    icon: Icons.sentiment_satisfied,
                    color: Color(0xFF9AC35D),
                  ),
                  _TinyMood(
                    icon: Icons.sentiment_very_satisfied,
                    color: Color(0xFF55B85A),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          "Today's plan",
          style: TextStyle(
            color: AppColors.deepGreen,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 9),
        const _MiniPlanRow(icon: Icons.edit_note, text: 'Guided journal'),
        const SizedBox(height: 8),
        const _MiniPlanRow(icon: Icons.air, text: 'Breathing practice'),
        const SizedBox(height: 8),
        const _MiniPlanRow(
          icon: Icons.support_agent,
          text: 'Counselor support',
        ),
        const SizedBox(height: 14),
        Expanded(
          child: CustomPaint(
            painter: _MoodChartPainter(),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _TinyMood extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _TinyMood({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 13,
      backgroundColor: Colors.white,
      child: Icon(icon, color: color, size: 17),
    );
  }
}

class _MiniPlanRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniPlanRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.pineGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ),
          const Icon(Icons.check_circle, size: 15, color: AppColors.leafGreen),
        ],
      ),
    );
  }
}

class _MoodChartPainter extends CustomPainter {
  const _MoodChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    final line = Paint()
      ..color = AppColors.pineGreen
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = const Color(0xFFE58A52)
      ..style = PaintingStyle.fill;

    for (var i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final values = [0.66, 0.47, 0.52, 0.31, 0.42, 0.24, 0.34];
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * values[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, line);
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * values[i];
      canvas.drawCircle(Offset(x, y), 4, fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FeatureSection extends StatelessWidget {
  const _FeatureSection();

  @override
  Widget build(BuildContext context) {
    final features = const [
      _FeatureData(
        icon: Icons.mood_outlined,
        title: 'Mood tracking',
        body:
            'Daily check-ins, mood history, and weekly patterns that help students understand what affects their well-being.',
      ),
      _FeatureData(
        icon: Icons.edit_note,
        title: 'Guided journaling',
        body:
            'Structured reflection prompts for stress, family conflict, school pressure, and personal growth.',
      ),
      _FeatureData(
        icon: Icons.self_improvement,
        title: 'Self-care tools',
        body:
            'Breathing, grounding, gratitude, hydration, stretching, and calming activities for quick daily support.',
      ),
      _FeatureData(
        icon: Icons.smart_toy_outlined,
        title: 'AI support',
        body:
            'Friendly emotional support with smart suggestions based on the student’s own mood and journal patterns.',
      ),
      _FeatureData(
        icon: Icons.support_agent,
        title: 'Counselor services',
        body:
            'Directory, booking, and chat flows that connect students with trusted professional support.',
      ),
      _FeatureData(
        icon: Icons.groups_2_outlined,
        title: 'Community care',
        body:
            'Anonymous sharing, favorites, reminders, goals, reports, and rewards that make consistency easier.',
      ),
    ];

    return _SectionBand(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeading(
            eyebrow: 'What E-Kalma Offers',
            title: 'Built for practical student wellness',
            body:
                'The app brings reflection, early support, and professional care into one calmer experience for students and young people.',
          ),
          const SizedBox(height: 30),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 980
                  ? 3
                  : constraints.maxWidth >= 640
                  ? 2
                  : 1;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: features.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 220,
                ),
                itemBuilder: (context, index) {
                  return _FeatureCard(data: features[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection();

  @override
  Widget build(BuildContext context) {
    return _SectionBand(
      color: AppColors.mist,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 880;
          final content = [
            const Expanded(
              child: _SectionHeading(
                eyebrow: 'For Schools And Communities',
                title: 'Confidential help before problems become heavier',
                body:
                    'E-Kalma is designed for learners who may be carrying academic pressure, emotional stress, family challenges, or uncertainty about asking for help.',
              ),
            ),
            SizedBox(width: wide ? 34 : 0, height: wide ? 0 : 28),
            Expanded(
              child: Column(
                children: const [
                  _SupportRow(
                    icon: Icons.school_outlined,
                    title: 'Student-centered',
                    body:
                        'Clear language, private reflection, and approachable support for young people.',
                  ),
                  SizedBox(height: 14),
                  _SupportRow(
                    icon: Icons.health_and_safety_outlined,
                    title: 'Safety-aware',
                    body:
                        'Crisis contacts and safety support stay visible when users need immediate guidance.',
                  ),
                  SizedBox(height: 14),
                  _SupportRow(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Counselor-ready',
                    body:
                        'Professional workflows help counselors respond with more context and care.',
                  ),
                ],
              ),
            ),
          ];

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content,
          );
        },
      ),
    );
  }
}

class _DownloadSection extends StatelessWidget {
  final VoidCallback onDownload;

  const _DownloadSection({required this.onDownload});

  @override
  Widget build(BuildContext context) {
    return _SectionBand(
      color: Colors.white,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: AppColors.deepGreen,
          borderRadius: BorderRadius.circular(28),
          image: const DecorationImage(
            image: AssetImage(appLogoAsset),
            alignment: Alignment.centerRight,
            fit: BoxFit.contain,
            opacity: 0.09,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 780;
            final copy = Column(
              crossAxisAlignment: wide
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                const Text(
                  'Download E-Kalma',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Install the Android build and start using mood tracking, journaling, self-care activities, and counselor support.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFD7E7D7),
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Download APK'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.deepGreen,
                  ),
                ),
              ],
            );

            final detail = const _DownloadDetails();

            if (wide) {
              return Row(
                children: [
                  Expanded(flex: 12, child: copy),
                  const SizedBox(width: 30),
                  Expanded(flex: 7, child: detail),
                ],
              );
            }

            return Column(children: [copy, const SizedBox(height: 26), detail]);
          },
        ),
      ),
    );
  }
}

class _DownloadDetails extends StatelessWidget {
  const _DownloadDetails();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _DownloadFact(icon: Icons.android_rounded, label: 'Android APK'),
            SizedBox(height: 12),
            _DownloadFact(
              icon: Icons.verified_outlined,
              label: 'Version 1.0.0',
            ),
            SizedBox(height: 12),
            _DownloadFact(
              icon: Icons.shield_outlined,
              label: 'Private wellness tools',
            ),
          ],
        ),
      ),
    );
  }
}

class _DownloadFact extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DownloadFact({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.softGold, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.frost),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 28, 18, 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 14,
              children: const [
                Text(
                  'E-Kalma is more than just an app. It is a safe space for healing, support, and growth.',
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                Text(
                  'Not a replacement for emergency services.',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionBand extends StatelessWidget {
  final Color color;
  final Widget child;

  const _SectionBand({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 70),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String body;

  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFFE58A52),
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.deepGreen,
            fontSize: 36,
            height: 1.12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          body,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 16,
            height: 1.55,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _FeatureData {
  final IconData icon;
  final String title;
  final String body;

  const _FeatureData({
    required this.icon,
    required this.title,
    required this.body,
  });
}

class _FeatureCard extends StatelessWidget {
  final _FeatureData data;

  const _FeatureCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.frost,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(data.icon, color: AppColors.pineGreen, size: 25),
          ),
          const SizedBox(height: 18),
          Text(
            data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              height: 1.16,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              data.body,
              overflow: TextOverflow.fade,
              style: const TextStyle(
                color: AppColors.mutedText,
                height: 1.45,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _SupportRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF9F1E8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: const Color(0xFFE58A52), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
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
