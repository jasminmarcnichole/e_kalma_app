import 'package:flutter/material.dart';

import '../../models/wellness_goal.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class WellnessGoalsScreen extends StatefulWidget {
  const WellnessGoalsScreen({super.key});

  @override
  State<WellnessGoalsScreen> createState() => _WellnessGoalsScreenState();
}

class _WellnessGoalsScreenState extends State<WellnessGoalsScreen> {
  List<WellnessGoal> goals = [];

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    final savedGoals = await LocalAppStorage.loadWellnessGoals();
    if (!mounted) return;
    setState(() {
      goals = savedGoals.isEmpty ? _starterGoals() : savedGoals;
    });
    if (savedGoals.isEmpty) {
      LocalAppStorage.saveWellnessGoals(goals);
    }
  }

  Future<void> saveGoals(List<WellnessGoal> updatedGoals) async {
    setState(() => goals = updatedGoals);
    await LocalAppStorage.saveWellnessGoals(updatedGoals);
  }

  Future<void> toggleToday(WellnessGoal goal) async {
    final today = _dateOnly(DateTime.now());
    final dates = goal.completedDates.map(_dateOnly).toList();
    final updatedDates = dates.any((date) => _sameDay(date, today))
        ? dates.where((date) => !_sameDay(date, today)).toList()
        : [...dates, today];
    final updatedGoal = goal.copyWith(completedDates: updatedDates);

    await saveGoals([
      for (final item in goals) item.id == goal.id ? updatedGoal : item,
    ]);
  }

  Future<void> showGoalDialog({WellnessGoal? existingGoal}) async {
    final titleController = TextEditingController(text: existingGoal?.title);
    var category = existingGoal?.category ?? 'Mood';
    var target = existingGoal?.targetPerWeek ?? 3;

    final goal = await showDialog<WellnessGoal>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(existingGoal == null ? 'Add Goal' : 'Edit Goal'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Goal title'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items:
                      const ['Mood', 'Journal', 'Self-care', 'Sleep', 'Stress']
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: Text('Target per week')),
                    IconButton(
                      onPressed: target <= 1
                          ? null
                          : () => setDialogState(() => target--),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$target',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      onPressed: target >= 7
                          ? null
                          : () => setDialogState(() => target++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final title = titleController.text.trim();
                  if (title.isEmpty) return;
                  Navigator.pop(
                    context,
                    WellnessGoal(
                      id:
                          existingGoal?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      title: title,
                      category: category,
                      targetPerWeek: target,
                      completedDates: existingGoal?.completedDates ?? const [],
                      createdAt: existingGoal?.createdAt ?? DateTime.now(),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );

    titleController.dispose();

    if (goal == null) return;
    final exists = goals.any((item) => item.id == goal.id);
    await saveGoals(
      exists
          ? [for (final item in goals) item.id == goal.id ? goal : item]
          : [goal, ...goals],
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedThisWeek = goals.fold<int>(
      0,
      (total, goal) => total + _completedThisWeek(goal),
    );
    final targetThisWeek = goals.fold<int>(
      0,
      (total, goal) => total + goal.targetPerWeek,
    );

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        title: const Text('Wellness Goals'),
        actions: [
          IconButton(
            tooltip: 'Add goal',
            onPressed: showGoalDialog,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.pineGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flag_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Weekly progress',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$completedThisWeek of $targetThisWeek goal actions completed',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (goals.isEmpty)
            const _GoalEmptyState()
          else
            ...List.generate(goals.length, (index) {
              final goal = goals[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 55 * index),
                child: _GoalCard(
                  goal: goal,
                  onToggleToday: () => toggleToday(goal),
                  onEdit: () => showGoalDialog(existingGoal: goal),
                ),
              );
            }),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: showGoalDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Custom Goal'),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final WellnessGoal goal;
  final VoidCallback onToggleToday;
  final VoidCallback onEdit;

  const _GoalCard({
    required this.goal,
    required this.onToggleToday,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final completedThisWeek = _completedThisWeek(goal);
    final progress = completedThisWeek / goal.targetPerWeek;
    final doneToday = goal.completedDates
        .map(_dateOnly)
        .any((date) => _sameDay(date, _dateOnly(DateTime.now())));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.mint,
                child: Icon(
                  _iconFor(goal.category),
                  color: AppColors.pineGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${goal.category} - $completedThisWeek/${goal.targetPerWeek} this week',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit goal',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 9,
              backgroundColor: AppColors.mint,
              valueColor: const AlwaysStoppedAnimation(AppColors.leafGreen),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: doneToday
                ? OutlinedButton.icon(
                    onPressed: onToggleToday,
                    icon: const Icon(Icons.undo),
                    label: const Text('Undo Today'),
                  )
                : ElevatedButton.icon(
                    onPressed: onToggleToday,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Mark Done Today'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _GoalEmptyState extends StatelessWidget {
  const _GoalEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        'Add a goal to start tracking your wellness habits.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

List<WellnessGoal> _starterGoals() {
  final now = DateTime.now();
  return [
    WellnessGoal(
      id: 'starter-mood',
      title: 'Record mood check-ins',
      category: 'Mood',
      targetPerWeek: 5,
      completedDates: const [],
      createdAt: now,
    ),
    WellnessGoal(
      id: 'starter-journal',
      title: 'Write short reflections',
      category: 'Journal',
      targetPerWeek: 3,
      completedDates: const [],
      createdAt: now,
    ),
    WellnessGoal(
      id: 'starter-self-care',
      title: 'Complete self-care activities',
      category: 'Self-care',
      targetPerWeek: 3,
      completedDates: const [],
      createdAt: now,
    ),
  ];
}

int _completedThisWeek(WellnessGoal goal) {
  final now = DateTime.now();
  final weekStart = _dateOnly(now).subtract(Duration(days: now.weekday - 1));
  return goal.completedDates
      .map(_dateOnly)
      .where((date) => !date.isBefore(weekStart))
      .length;
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

IconData _iconFor(String category) {
  return switch (category) {
    'Journal' => Icons.edit_note,
    'Self-care' => Icons.self_improvement,
    'Sleep' => Icons.nightlight_round,
    'Stress' => Icons.spa_outlined,
    _ => Icons.mood_outlined,
  };
}
