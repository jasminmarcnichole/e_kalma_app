import 'package:flutter/material.dart';

import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';

class AppWalkthroughScreen extends StatefulWidget {
  final VoidCallback? onFinished;

  const AppWalkthroughScreen({super.key, this.onFinished});

  @override
  State<AppWalkthroughScreen> createState() => _AppWalkthroughScreenState();
}

class _AppWalkthroughScreenState extends State<AppWalkthroughScreen> {
  final controller = PageController();
  int page = 0;

  static const steps = [
    _WalkthroughStep(
      title: 'Start with Home',
      body:
          'Check your mood, open emergency help, review today\'s summary, and follow your daily plan.',
      icon: Icons.home_outlined,
      color: AppColors.leafGreen,
    ),
    _WalkthroughStep(
      title: 'Track Mood Patterns',
      body:
          'Use tags and notes so the app can show triggers, helpful routines, and weekly patterns.',
      icon: Icons.mood_outlined,
      color: Color(0xFF6FA8A0),
    ),
    _WalkthroughStep(
      title: 'Journal with Prompts',
      body:
          'Choose prompt categories for stress, sleep, gratitude, confidence, relationships, and school pressure.',
      icon: Icons.edit_note,
      color: Color(0xFFD6A667),
    ),
    _WalkthroughStep(
      title: 'Use Safety Support',
      body:
          'Save crisis contacts, build a safety plan, and open support tools quickly when emotions feel intense.',
      icon: Icons.health_and_safety_outlined,
      color: Color(0xFFE0643A),
    ),
    _WalkthroughStep(
      title: 'Plan Your Week',
      body:
          'Build a weekly wellness plan with mood check-ins, journal days, self-care activities, and support actions.',
      icon: Icons.route_outlined,
      color: Color(0xFF6E8CB8),
    ),
    _WalkthroughStep(
      title: 'Keep Your Data Local',
      body:
          'Export, import, and restore local data for backup or moving between browsers.',
      icon: Icons.ios_share_outlined,
      color: AppColors.pineGreen,
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    await LocalAppStorage.markAppWalkthroughSeen();
    widget.onFinished?.call();
    if (!mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = page == steps.length - 1;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        title: const Text('App Walkthrough'),
        actions: [TextButton(onPressed: finish, child: const Text('Skip'))],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: steps.length,
              onPageChanged: (value) => setState(() => page = value),
              itemBuilder: (context, index) {
                return _WalkthroughPage(step: steps[index]);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(steps.length, (index) {
                    final selected = page == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: selected ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.pineGreen : AppColors.line,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (isLast) {
                        finish();
                        return;
                      }
                      controller.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
                    label: Text(isLast ? 'Finish Walkthrough' : 'Next'),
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

class _WalkthroughPage extends StatelessWidget {
  final _WalkthroughStep step;

  const _WalkthroughPage({required this.step});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.92, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Container(
              height: 138,
              width: 138,
              decoration: BoxDecoration(
                color: step.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(42),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.055),
              ),
              child: Icon(step.icon, color: step.color, size: 70),
            ),
          ),
          const SizedBox(height: 34),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            step.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalkthroughStep {
  final String title;
  final String body;
  final IconData icon;
  final Color color;

  const _WalkthroughStep({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });
}
