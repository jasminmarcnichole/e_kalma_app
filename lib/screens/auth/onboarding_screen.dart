import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/onboarding_storage.dart';
import 'auth_gate.dart';

enum OnboardingPreview { home, explore, insights }

class OnboardingItem {
  final String title;
  final String description;
  final OnboardingPreview preview;

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.preview,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController pageController = PageController();
  int currentPage = 0;

  final List<OnboardingItem> items = const [
    OnboardingItem(
      title: 'Your Personalized Mental Wellness Companion',
      description:
          'Discover personalized mental health plans tailored just for you by our AI. Track your mood and explore a world of wellness resources.',
      preview: OnboardingPreview.home,
    ),
    OnboardingItem(
      title: 'Dive and Explore Your Path to Wellness',
      description:
          'Explore meditation exercises, breathing techniques, articles, courses, journals, and mindfulness resources to find your center.',
      preview: OnboardingPreview.explore,
    ),
    OnboardingItem(
      title: 'Gain Insights and Track Progress Overtime',
      description:
          'Gain valuable insights into your well-being with mood tracking, growth area reports, and life balance graphs overtime.',
      preview: OnboardingPreview.insights,
    ),
  ];

  bool get isLastPage => currentPage == items.length - 1;

  Future<void> finishOnboarding() async {
    await OnboardingStorage.markOnboardingSeen();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthGate()),
    );
  }

  void goNext() {
    if (isLastPage) {
      finishOnboarding();
      return;
    }

    pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9CAF62),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottomPanelHeight = constraints.maxHeight * 0.46;

            return Stack(
              children: [
                Positioned.fill(
                  child: Container(color: const Color(0xFF9CAF62)),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: bottomPanelHeight,
                  child: ClipPath(
                    clipper: _OnboardingPanelClipper(),
                    child: Container(color: Colors.white),
                  ),
                ),
                PageView.builder(
                  controller: pageController,
                  itemCount: items.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingPage(item: items[index]);
                  },
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: _OnboardingControls(
                    currentPage: currentPage,
                    pageCount: items.length,
                    isLastPage: isLastPage,
                    onSkip: finishOnboarding,
                    onContinue: goNext,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingItem item;

  const _OnboardingPage({required this.item});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = math.min(236.0, constraints.maxWidth * 0.72);

        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 132),
          child: Column(
            children: [
              Expanded(
                flex: 58,
                child: Center(
                  child: _PhonePreview(
                    preview: item.preview,
                    width: phoneWidth,
                  ),
                ),
              ),
              Expanded(
                flex: 42,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF202421),
                        fontSize: 22,
                        height: 1.18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6E766D),
                        fontSize: 12.5,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingControls extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final bool isLastPage;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  const _OnboardingControls({
    required this.currentPage,
    required this.pageCount,
    required this.isLastPage,
    required this.onSkip,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            pageCount,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: currentPage == index ? 18 : 6,
              height: 5,
              decoration: BoxDecoration(
                color: currentPage == index
                    ? const Color(0xFF9CAF62)
                    : const Color(0xFFD7DDC9),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (isLastPage)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onContinue,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF9CAF62),
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: const Text(
                "Let's Get Started",
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    fixedSize: const Size.fromHeight(48),
                    foregroundColor: const Color(0xFF9CAF62),
                    backgroundColor: const Color(0xFFF5F7F1),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    fixedSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF9CAF62),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _PhonePreview extends StatelessWidget {
  final OnboardingPreview preview;
  final double width;

  const _PhonePreview({required this.preview, required this.width});

  @override
  Widget build(BuildContext context) {
    final height = width * 1.78;

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width * 0.028),
      decoration: BoxDecoration(
        color: const Color(0xFF10120F),
        borderRadius: BorderRadius.circular(width * 0.16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.13),
        child: Container(
          color: const Color(0xFFFBFCF8),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    width * 0.07,
                    width * 0.17,
                    width * 0.07,
                    width * 0.06,
                  ),
                  child: _PhoneScreen(preview: preview),
                ),
              ),
              Positioned(
                top: width * 0.028,
                left: 0,
                right: 0,
                child: _PhoneStatusBar(width: width),
              ),
              Positioned(
                top: width * 0.038,
                left: width * 0.34,
                right: width * 0.34,
                child: Container(
                  height: width * 0.045,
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

class _PhoneStatusBar extends StatelessWidget {
  final double width;

  const _PhoneStatusBar({required this.width});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.08),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '9:41',
            style: TextStyle(
              color: const Color(0xFF202421),
              fontSize: width * 0.034,
              fontWeight: FontWeight.w800,
            ),
          ),
          Row(
            children: [
              Icon(Icons.signal_cellular_4_bar, size: width * 0.04),
              SizedBox(width: width * 0.01),
              Icon(Icons.wifi, size: width * 0.04),
              SizedBox(width: width * 0.01),
              Icon(Icons.battery_full, size: width * 0.045),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhoneScreen extends StatelessWidget {
  final OnboardingPreview preview;

  const _PhoneScreen({required this.preview});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MockHeader(title: _titleForPreview(preview)),
        const SizedBox(height: 9),
        Expanded(
          child: FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 190,
              height: 286,
              child: switch (preview) {
                OnboardingPreview.home => const _HomePreview(),
                OnboardingPreview.explore => const _ExplorePreview(),
                OnboardingPreview.insights => const _InsightsPreview(),
              },
            ),
          ),
        ),
      ],
    );
  }

  String _titleForPreview(OnboardingPreview preview) {
    return switch (preview) {
      OnboardingPreview.home => 'Home',
      OnboardingPreview.explore => 'Explore',
      OnboardingPreview.insights => 'Insights',
    };
  }
}

class _MockHeader extends StatelessWidget {
  final String title;

  const _MockHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 7,
          backgroundColor: Color(0xFFEAF4E4),
          child: Icon(Icons.eco, color: Color(0xFF8EA754), size: 9),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF202421),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const Icon(Icons.search, color: Color(0xFF202421), size: 12),
      ],
    );
  }
}

class _HomePreview extends StatelessWidget {
  const _HomePreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 72,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xFFB9CE79),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Introduction to\nMental Health\nBasics',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(
                width: 54,
                child: Stack(
                  children: const [
                    Positioned(
                      top: 11,
                      left: 13,
                      child: Icon(
                        Icons.favorite,
                        color: Color(0xFFE6808F),
                        size: 32,
                      ),
                    ),
                    Positioned(
                      right: 5,
                      bottom: 5,
                      child: Icon(
                        Icons.spa,
                        color: Color(0xFF4C7057),
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'How do you feel today?',
            style: TextStyle(
              color: Color(0xFF202421),
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            _MoodDot(
              icon: Icons.sentiment_very_dissatisfied,
              color: Color(0xFFE95A4A),
            ),
            _MoodDot(
              icon: Icons.sentiment_dissatisfied,
              color: Color(0xFFF5A623),
            ),
            _MoodDot(icon: Icons.sentiment_neutral, color: Color(0xFF5F6C7B)),
            _MoodDot(icon: Icons.sentiment_satisfied, color: Color(0xFF9AC35D)),
            _MoodDot(
              icon: Icons.sentiment_very_satisfied,
              color: Color(0xFF55B85A),
            ),
          ],
        ),
        const SizedBox(height: 13),
        const Text(
          'Your plans for today (0/5)',
          style: TextStyle(
            color: Color(0xFF202421),
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        const _MiniTask(
          icon: Icons.self_improvement,
          title: 'Check with Mindy',
        ),
        const SizedBox(height: 7),
        const _MiniTask(
          icon: Icons.groups_2_outlined,
          title: 'Talk to a Coach',
        ),
      ],
    );
  }
}

class _MoodDot extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _MoodDot({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 13,
      backgroundColor: color,
      child: Icon(icon, color: Colors.white, size: 15),
    );
  }
}

class _MiniTask extends StatelessWidget {
  final IconData icon;
  final String title;

  const _MiniTask({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5EA),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: Colors.white,
            child: Icon(icon, color: const Color(0xFF9CAF62), size: 15),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF202421),
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplorePreview extends StatelessWidget {
  const _ExplorePreview();

  @override
  Widget build(BuildContext context) {
    final tools = [
      [Icons.self_improvement, 'Meditations'],
      [Icons.air, 'Breathing'],
      [Icons.article_outlined, 'Articles'],
      [Icons.quiz_outlined, 'Tests'],
      [Icons.auto_awesome, 'Smart Jour.'],
      [Icons.note_alt_outlined, 'Notepad'],
      [Icons.favorite_border, 'Affirmations'],
      [Icons.format_quote, 'Quotes'],
      [Icons.tips_and_updates_outlined, 'Tips'],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 10,
              childAspectRatio: 0.76,
            ),
            itemBuilder: (context, index) {
              return _ToolTile(
                icon: tools[index][0] as IconData,
                label: tools[index][1] as String,
              );
            },
          ),
        ),
        Row(
          children: const [
            Text(
              'Discover Meditations',
              style: TextStyle(
                color: Color(0xFF202421),
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
            Spacer(),
            Text(
              'View All',
              style: TextStyle(
                color: Color(0xFF9CAF62),
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ToolTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5EA),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Icon(icon, color: const Color(0xFF4F6E58), size: 23),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF202421),
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InsightsPreview extends StatelessWidget {
  const _InsightsPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Growth Area',
              style: TextStyle(
                color: Color(0xFF202421),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4E4),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(
                Icons.bar_chart,
                color: Color(0xFF9CAF62),
                size: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: CustomPaint(
            painter: _RadarPainter(),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: const [
            _MetricLabel(icon: Icons.school_outlined, label: 'Stress'),
            _MetricLabel(icon: Icons.bedtime_outlined, label: 'Sleep'),
            _MetricLabel(icon: Icons.favorite_outline, label: 'Mindfulness'),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Mood Tracker',
          style: TextStyle(
            color: Color(0xFF202421),
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5EA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: List.generate(
              5,
              (index) => Expanded(
                child: Center(
                  child: Container(
                    width: 6 + (index * 2),
                    height: 6 + (index * 2),
                    decoration: const BoxDecoration(
                      color: Color(0xFF9CAF62),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetricLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFDF9053), size: 12),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF6E766D),
              fontSize: 6.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.42;
    final gridPaint = Paint()
      ..color = const Color(0xFFD9E3CA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final fillPaint = Paint()
      ..color = const Color(0xFF9CAF62).withValues(alpha: 0.32)
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = const Color(0xFF9CAF62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      final ringRadius = radius * ring / 4;
      for (var point = 0; point < 6; point++) {
        final angle = -math.pi / 2 + point * math.pi / 3;
        final offset = Offset(
          center.dx + math.cos(angle) * ringRadius,
          center.dy + math.sin(angle) * ringRadius,
        );
        if (point == 0) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    final values = [0.78, 0.58, 0.72, 0.48, 0.67, 0.62];
    final valuePath = Path();
    for (var point = 0; point < values.length; point++) {
      final angle = -math.pi / 2 + point * math.pi / 3;
      final pointRadius = radius * values[point];
      final offset = Offset(
        center.dx + math.cos(angle) * pointRadius,
        center.dy + math.sin(angle) * pointRadius,
      );
      if (point == 0) {
        valuePath.moveTo(offset.dx, offset.dy);
      } else {
        valuePath.lineTo(offset.dx, offset.dy);
      }
    }
    valuePath.close();
    canvas.drawPath(valuePath, fillPaint);
    canvas.drawPath(valuePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OnboardingPanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 24)
      ..quadraticBezierTo(size.width * 0.5, 0, size.width, 24)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
