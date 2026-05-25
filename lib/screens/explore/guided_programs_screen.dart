import 'package:flutter/material.dart';

import '../../models/favorite_item.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/favorite_toggle_button.dart';

class GuidedProgramsScreen extends StatefulWidget {
  const GuidedProgramsScreen({super.key});

  @override
  State<GuidedProgramsScreen> createState() => _GuidedProgramsScreenState();
}

class _GuidedProgramsScreenState extends State<GuidedProgramsScreen> {
  Map<String, List<int>> progress = {};

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final savedProgress = await LocalAppStorage.loadGuidedProgramProgress();
    if (!mounted) return;
    setState(() => progress = savedProgress);
  }

  Future<void> toggleStep(String programId, int stepIndex) async {
    final completed = {...progress};
    final steps = [...(completed[programId] ?? <int>[])];
    if (steps.contains(stepIndex)) {
      steps.remove(stepIndex);
    } else {
      steps.add(stepIndex);
    }
    completed[programId] = steps;

    setState(() => progress = completed);
    await LocalAppStorage.saveGuidedProgramProgress(completed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Guided Programs')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AppFadeSlide(
            child: Text(
              'Follow short plans built from mood check-ins, journaling, and self-care actions.',
              style: TextStyle(color: AppColors.mutedText, height: 1.5),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(_programs.length, (index) {
            final program = _programs[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 65 * index),
              child: _ProgramCard(
                program: program,
                completedSteps: progress[program.id] ?? const [],
                onToggleStep: (step) => toggleStep(program.id, step),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final _GuidedProgram program;
  final List<int> completedSteps;
  final ValueChanged<int> onToggleStep;

  const _ProgramCard({
    required this.program,
    required this.completedSteps,
    required this.onToggleStep,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount = completedSteps.length;
    final progress = completedCount / program.steps.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: program.color.withValues(alpha: 0.16),
                child: Icon(program.icon, color: program.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.title,
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      program.subtitle,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              AppAnimatedValue(
                value: '$completedCount/${program.steps.length}',
                style: const TextStyle(
                  color: AppColors.pineGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              FavoriteToggleButton(
                item: FavoriteItem(
                  id: program.id,
                  title: program.title,
                  type: 'Program',
                  subtitle: program.subtitle,
                  createdAt: DateTime.now(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: AppColors.mint,
              valueColor: AlwaysStoppedAnimation(program.color),
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(program.steps.length, (index) {
            final step = program.steps[index];
            final completed = completedSteps.contains(index);

            return CheckboxListTile(
              value: completed,
              onChanged: (_) => onToggleStep(index),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                step.title,
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w800,
                  decoration: completed ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                step.detail,
                style: const TextStyle(color: AppColors.mutedText),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _GuidedProgram {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<_ProgramStep> steps;

  const _GuidedProgram({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.steps,
  });
}

class _ProgramStep {
  final String title;
  final String detail;

  const _ProgramStep({required this.title, required this.detail});
}

const _programs = [
  _GuidedProgram(
    id: 'stress-reset',
    title: '3-Day Stress Reset',
    subtitle: 'A short plan for pressure-heavy days.',
    icon: Icons.spa_outlined,
    color: Color(0xFF6FA85D),
    steps: [
      _ProgramStep(
        title: 'Day 1: Name the stressor',
        detail: 'Write one journal entry about what feels heavy.',
      ),
      _ProgramStep(
        title: 'Day 2: Body reset',
        detail: 'Complete one breathing or stretch activity.',
      ),
      _ProgramStep(
        title: 'Day 3: Reduce one demand',
        detail: 'Pick one task to simplify, postpone, or ask help with.',
      ),
    ],
  ),
  _GuidedProgram(
    id: 'sleep-support',
    title: '5-Day Sleep Support',
    subtitle: 'Evening steps for calmer rest.',
    icon: Icons.nightlight_round,
    color: Color(0xFF6E8CB8),
    steps: [
      _ProgramStep(
        title: 'Set an evening reminder',
        detail: 'Turn on the Guided Journal or Self-Care reminder.',
      ),
      _ProgramStep(
        title: 'Track sleep tag',
        detail: 'Add Sleep as a mood tag after waking up.',
      ),
      _ProgramStep(
        title: 'Use slow exhale breathing',
        detail: 'Complete the breathing animation before bed.',
      ),
      _ProgramStep(
        title: 'Write a closing thought',
        detail: 'Journal one worry and one next step.',
      ),
      _ProgramStep(
        title: 'Review your pattern',
        detail: 'Check the weekly report and mood charts.',
      ),
    ],
  ),
  _GuidedProgram(
    id: 'confidence-builder',
    title: 'Confidence Builder',
    subtitle: 'Small proof that you can handle hard days.',
    icon: Icons.trending_up,
    color: Color(0xFFD6A667),
    steps: [
      _ProgramStep(
        title: 'Record one win',
        detail: 'Journal something you handled better than before.',
      ),
      _ProgramStep(
        title: 'Practice one brave action',
        detail: 'Do one small thing you have been avoiding.',
      ),
      _ProgramStep(
        title: 'Save the evidence',
        detail: 'Write what happened and what you learned.',
      ),
      _ProgramStep(
        title: 'Ask for support',
        detail: 'Talk with Lau, a counselor, or a trusted person.',
      ),
    ],
  ),
];
