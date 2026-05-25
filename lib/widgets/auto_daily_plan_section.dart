import 'package:flutter/material.dart';

import '../models/mood_entry.dart';
import '../models/wellness_profile.dart';
import '../screens/explore/journal_screen.dart';
import '../screens/self_care/activity_templates.dart';
import '../theme/app_theme.dart';
import 'app_motion.dart';
import 'animated_tap_scale.dart';

enum DailyPlanAction {
  mood,
  breathing,
  grounding,
  journal,
  gratitude,
  stretch,
  hydration,
}

class GeneratedDailyPlan {
  final String category;
  final String title;
  final String duration;
  final IconData icon;
  final DailyPlanAction action;
  final int coins;

  const GeneratedDailyPlan({
    required this.category,
    required this.title,
    required this.duration,
    required this.icon,
    required this.action,
    required this.coins,
  });
}

class AutoDailyPlanSection extends StatefulWidget {
  final WellnessProfile? wellnessProfile;
  final List<MoodEntry> moodHistory;
  final void Function(int coins) onEarnCoins;
  final VoidCallback onGoToExplore;
  final bool Function(String mood, {String note, List<String> tags})
  onMoodSaved;

  const AutoDailyPlanSection({
    super.key,
    required this.wellnessProfile,
    required this.moodHistory,
    required this.onEarnCoins,
    required this.onGoToExplore,
    required this.onMoodSaved,
  });

  @override
  State<AutoDailyPlanSection> createState() => _AutoDailyPlanSectionState();
}

class _AutoDailyPlanSectionState extends State<AutoDailyPlanSection> {
  final Set<int> completedPlans = {};

  List<GeneratedDailyPlan> getGeneratedPlans() {
    final goal =
        widget.wellnessProfile != null &&
            widget.wellnessProfile!.goals.isNotEmpty
        ? widget.wellnessProfile!.goals.first
        : 'Improve Mood';

    final stressLevel =
        widget.wellnessProfile?.stressFrequency ?? 'Occasionally';

    final sleepQuality = widget.wellnessProfile?.sleepQuality ?? 'Average';
    final recentMoodAverage = _recentMoodAverage(widget.moodHistory);
    final commonTag = _commonTag(widget.moodHistory);
    final highStress =
        stressLevel == 'Almost Daily' || stressLevel == 'Frequently';
    final poorSleep = sleepQuality == 'Very Poor' || sleepQuality == 'Poor';

    final plans = <GeneratedDailyPlan>[
      const GeneratedDailyPlan(
        category: 'Mindfulness',
        title: 'Mood Check-in',
        duration: '1 min',
        icon: Icons.mood_outlined,
        action: DailyPlanAction.mood,
        coins: 10,
      ),
    ];

    void addIfMissing(GeneratedDailyPlan plan) {
      final exists = plans.any(
        (item) => item.action == plan.action && item.title == plan.title,
      );
      if (!exists) plans.add(plan);
    }

    if (recentMoodAverage > 0 && recentMoodAverage <= 2.5) {
      addIfMissing(
        const GeneratedDailyPlan(
          category: 'Stabilize',
          title: '5-4-3-2-1 Grounding Reset',
          duration: '3 - 5 mins',
          icon: Icons.center_focus_strong_outlined,
          action: DailyPlanAction.grounding,
          coins: 20,
        ),
      );
      addIfMissing(
        const GeneratedDailyPlan(
          category: 'Breathing',
          title: 'Slow Exhale Breathing',
          duration: '2 - 4 mins',
          icon: Icons.air,
          action: DailyPlanAction.breathing,
          coins: 20,
        ),
      );
    }

    if (highStress) {
      addIfMissing(
        const GeneratedDailyPlan(
          category: 'Stress Care',
          title: 'Grounding Exercise',
          duration: '3 - 5 mins',
          icon: Icons.center_focus_strong_outlined,
          action: DailyPlanAction.grounding,
          coins: 20,
        ),
      );
    }

    if (poorSleep || goal == 'Improve Sleep') {
      addIfMissing(
        const GeneratedDailyPlan(
          category: 'Sleep Support',
          title: 'Calm Breathing Before Rest',
          duration: '2 - 5 mins',
          icon: Icons.air,
          action: DailyPlanAction.breathing,
          coins: 20,
        ),
      );
    }

    addIfMissing(
      GeneratedDailyPlan(
        category: 'Smart Journal',
        title: commonTag == null
            ? goal == 'Enhance Relationships'
                  ? 'Relationship Reflection'
                  : 'What affected your mood today?'
            : 'Reflect on $commonTag',
        duration: '2 - 4 mins',
        icon: Icons.edit_note,
        action: DailyPlanAction.journal,
        coins: 20,
      ),
    );

    if (goal == 'Reduce Stress' || highStress) {
      addIfMissing(
        const GeneratedDailyPlan(
          category: 'Body Reset',
          title: 'Stretch Break',
          duration: '2 - 4 mins',
          icon: Icons.accessibility_new,
          action: DailyPlanAction.stretch,
          coins: 15,
        ),
      );
    }

    addIfMissing(
      const GeneratedDailyPlan(
        category: 'Meditation',
        title: 'Gratitude Moment',
        duration: '3 mins',
        icon: Icons.local_florist_outlined,
        action: DailyPlanAction.gratitude,
        coins: 20,
      ),
    );

    return plans.take(5).toList();
  }

  Future<void> openPlan(int index, GeneratedDailyPlan plan) async {
    if (completedPlans.contains(index)) return;

    final bool? finished = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          switch (plan.action) {
            case DailyPlanAction.mood:
              return QuickMoodPlanScreen(onMoodSaved: widget.onMoodSaved);

            case DailyPlanAction.breathing:
              return const BreathingExerciseScreen();

            case DailyPlanAction.grounding:
              return const GuidedWritingScreen(
                title: 'Grounding Exercise',
                icon: Icons.center_focus_strong_outlined,
                prompts: [
                  '5 things you can see',
                  '4 things you can feel',
                  '3 things you can hear',
                  '2 things you can smell',
                  '1 kind thought',
                ],
              );

            case DailyPlanAction.journal:
              return JournalScreen(onJournalSaved: () {}, closeOnSave: true);

            case DailyPlanAction.gratitude:
              return const GuidedWritingScreen(
                title: 'Gratitude Moment',
                icon: Icons.local_florist_outlined,
                prompts: [
                  'One small thing you are thankful for',
                  'Who or what made your day lighter?',
                  'One kind thing you can do for yourself',
                ],
              );

            case DailyPlanAction.stretch:
              return const TimedSelfCareScreen(
                title: 'Stretch Break',
                icon: Icons.accessibility_new,
                steps: [
                  'Neck relax',
                  'Shoulder rolls',
                  'Hand stretch',
                  'Back reset',
                ],
                secondsPerStep: 20,
              );

            case DailyPlanAction.hydration:
              return const TimedSelfCareScreen(
                title: 'Hydration Pause',
                icon: Icons.water_drop_outlined,
                steps: [
                  'Hold your water',
                  'Take a slow sip',
                  'Pause and breathe',
                  'One more kind sip',
                ],
                secondsPerStep: 15,
              );
          }
        },
      ),
    );

    if (finished == true) {
      completePlan(index, plan);
    }
  }

  void completePlan(int index, GeneratedDailyPlan plan) {
    if (completedPlans.contains(index)) return;

    setState(() {
      completedPlans.add(index);
    });

    if (plan.action != DailyPlanAction.mood) {
      widget.onEarnCoins(plan.coins);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          plan.action == DailyPlanAction.mood
              ? '${plan.title} completed.'
              : '${plan.title} completed. You earned ${plan.coins} Calm Coins.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = getGeneratedPlans();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your plans for today (${completedPlans.length}/${plans.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.deepGreen,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: List.generate(plans.length, (index) {
            final plan = plans[index];
            final isDone = completedPlans.contains(index);
            final isLast = index == plans.length - 1;

            return AppFadeSlide(
              delay: Duration(milliseconds: 55 * index),
              child: DailyPlanTimelineItem(
                plan: plan,
                isDone: isDone,
                isLast: isLast,
                onTap: () => openPlan(index, plan),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class DailyPlanTimelineItem extends StatelessWidget {
  final GeneratedDailyPlan plan;
  final bool isDone;
  final bool isLast;
  final VoidCallback onTap;

  const DailyPlanTimelineItem({
    super.key,
    required this.plan,
    required this.isDone,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                height: 18,
                width: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? AppColors.leafGreen : Colors.white,
                  border: Border.all(color: AppColors.leafGreen, width: 1.5),
                ),
                child: isDone
                    ? const Icon(Icons.check, color: Colors.white, size: 12)
                    : null,
              ),
              if (!isLast)
                CustomPaint(
                  size: const Size(1, 76),
                  painter: DashedLinePainter(),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: AnimatedTapScale(
            enabled: !isDone,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDone ? AppColors.mint : AppColors.line,
                ),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isDone
                          ? AppColors.mint.withValues(alpha: 0.52)
                          : Colors.white,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.category,
                                style: const TextStyle(
                                  color: AppColors.leafGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                plan.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.deepGreen,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                plan.duration,
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              isDone ? Icons.check_circle : plan.icon,
                              key: ValueKey<bool>(isDone),
                              color: AppColors.leafGreen,
                            ),
                          ),
                        ),
                      ],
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

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dashHeight = 5.0;
    const dashSpace = 4.0;

    final paint = Paint()
      ..color = AppColors.leafGreen
      ..strokeWidth = 1.2;

    double startY = 4;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

double _recentMoodAverage(List<MoodEntry> history) {
  if (history.isEmpty) return 0;
  final recent = [...history]..sort((a, b) => b.date.compareTo(a.date));
  final sample = recent.take(3).toList();
  return sample.map((entry) => entry.score).reduce((a, b) => a + b) /
      sample.length;
}

String? _commonTag(List<MoodEntry> history) {
  final counts = <String, int>{};
  for (final entry in history) {
    for (final tag in entry.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}

class QuickMoodPlanScreen extends StatefulWidget {
  final bool Function(String mood, {String note, List<String> tags})
  onMoodSaved;

  const QuickMoodPlanScreen({super.key, required this.onMoodSaved});

  @override
  State<QuickMoodPlanScreen> createState() => _QuickMoodPlanScreenState();
}

class _QuickMoodPlanScreenState extends State<QuickMoodPlanScreen> {
  final TextEditingController noteController = TextEditingController();

  String selectedMood = 'Good';

  final List<Map<String, Object>> moods = const [
    {'label': 'Awful', 'emoji': '\u{1F61E}', 'color': Color(0xFFE95A4A)},
    {'label': 'Sad', 'emoji': '\u{1F614}', 'color': Color(0xFFF5A623)},
    {'label': 'Okay', 'emoji': '\u{1F610}', 'color': Color(0xFF5F6C7B)},
    {'label': 'Good', 'emoji': '\u{1F642}', 'color': Color(0xFF9AC35D)},
    {'label': 'Great', 'emoji': '\u{1F60A}', 'color': Color(0xFF55B85A)},
  ];

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  void saveMood() {
    final earned = widget.onMoodSaved(
      selectedMood,
      note: noteController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earned
              ? 'Mood saved. You earned 10 Calm Coins.'
              : 'Mood updated for today.',
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Mood Check-in',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'How do you feel today?',
            style: TextStyle(
              color: Color(0xFF123524),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose your mood and add a short note if you want.',
            style: TextStyle(color: Color(0xFF567262), height: 1.5),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: moods.map((mood) {
              final label = mood['label'].toString();
              final emoji = mood['emoji'].toString();
              final color = mood['color'] as Color;
              final isSelected = selectedMood == label;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedMood = label;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF123524)
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: noteController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Today, I feel...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: saveMood,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text(
              'Finish Mood Check-in',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F5132),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
