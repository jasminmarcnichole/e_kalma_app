import 'package:flutter/material.dart';

import '../../models/mood_entry.dart';
import '../../models/safety_plan.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class AchievementsScreen extends StatefulWidget {
  final int calmCoins;
  final List<MoodEntry> moodHistory;

  const AchievementsScreen({
    super.key,
    required this.calmCoins,
    required this.moodHistory,
  });

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  int journalCount = 0;
  int selfCareCompleted = 0;
  int assessmentCount = 0;
  int guidedProgramSteps = 0;
  int wellnessGoalActions = 0;
  int counselorBookingCount = 0;
  SafetyPlan safetyPlan = const SafetyPlan();

  @override
  void initState() {
    super.initState();
    loadAchievementData();
  }

  Future<void> loadAchievementData() async {
    final journals = await LocalAppStorage.loadJournalEntries();
    final selfCareStats = await LocalAppStorage.loadSelfCareStats();
    final savedPlan = await LocalAppStorage.loadSafetyPlan();
    final assessments = await LocalAppStorage.loadAssessmentRecords();
    final guidedPrograms = await LocalAppStorage.loadGuidedProgramProgress();
    final goals = await LocalAppStorage.loadWellnessGoals();
    final bookings = await LocalAppStorage.loadCounselorBookings();
    if (!mounted) return;
    setState(() {
      journalCount = journals.length;
      assessmentCount = assessments.length;
      guidedProgramSteps = guidedPrograms.values.fold<int>(
        0,
        (total, steps) => total + steps.length,
      );
      wellnessGoalActions = goals.fold<int>(
        0,
        (total, goal) => total + goal.completedDates.length,
      );
      counselorBookingCount = bookings.length;
      selfCareCompleted = selfCareStats.values.fold<int>(
        0,
        (total, item) => total + (item['completed'] ?? 0),
      );
      safetyPlan = savedPlan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final badges = [
      _BadgeData(
        title: 'First Step',
        description: 'Save at least one mood entry.',
        unlocked: widget.moodHistory.isNotEmpty,
        icon: Icons.flag_outlined,
      ),
      _BadgeData(
        title: 'Mood Tracker',
        description: 'Record 5 mood entries.',
        unlocked: widget.moodHistory.length >= 5,
        icon: Icons.mood_outlined,
      ),
      _BadgeData(
        title: 'Pattern Finder',
        description: 'Add tags to 3 mood check-ins.',
        unlocked:
            widget.moodHistory.where((entry) => entry.tags.isNotEmpty).length >=
            3,
        icon: Icons.sell_outlined,
      ),
      _BadgeData(
        title: 'First Reflection',
        description: 'Save your first journal entry.',
        unlocked: journalCount >= 1,
        icon: Icons.edit_note,
      ),
      _BadgeData(
        title: 'Journal Habit',
        description: 'Save 3 journal entries.',
        unlocked: journalCount >= 3,
        icon: Icons.menu_book_outlined,
      ),
      _BadgeData(
        title: 'Self-Care Starter',
        description: 'Complete one self-care activity.',
        unlocked: selfCareCompleted >= 1,
        icon: Icons.self_improvement,
      ),
      _BadgeData(
        title: 'Self-Insight',
        description: 'Complete one assessment.',
        unlocked: assessmentCount >= 1,
        icon: Icons.fact_check_outlined,
      ),
      _BadgeData(
        title: 'Program Starter',
        description: 'Complete one guided program step.',
        unlocked: guidedProgramSteps >= 1,
        icon: Icons.route_outlined,
      ),
      _BadgeData(
        title: 'Goal Setter',
        description: 'Complete one wellness goal action.',
        unlocked: wellnessGoalActions >= 1,
        icon: Icons.flag_outlined,
      ),
      _BadgeData(
        title: 'Reached Out',
        description: 'Request a private counselor session.',
        unlocked: counselorBookingCount >= 1,
        icon: Icons.support_agent_outlined,
      ),
      _BadgeData(
        title: 'Steady Practice',
        description: 'Complete 5 self-care activities.',
        unlocked: selfCareCompleted >= 5,
        icon: Icons.spa_outlined,
      ),
      _BadgeData(
        title: 'Calm Collector',
        description: 'Earn at least 300 Calm Coins.',
        unlocked: widget.calmCoins >= 300,
        icon: Icons.monetization_on_outlined,
      ),
      _BadgeData(
        title: 'Safety Ready',
        description: 'Save a personal safety plan.',
        unlocked: _hasSafetyPlan(safetyPlan),
        icon: Icons.health_and_safety_outlined,
      ),
    ];
    final unlockedCount = badges.where((badge) => badge.unlocked).length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Achievements')),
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
                    Icons.workspace_premium_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '$unlockedCount of ${badges.length} badges unlocked',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          ...List.generate(badges.length, (index) {
            return AppFadeSlide(
              delay: Duration(milliseconds: 45 * index),
              child: _BadgeCard(badge: badges[index]),
            );
          }),
        ],
      ),
    );
  }
}

class _BadgeData {
  final String title;
  final String description;
  final bool unlocked;
  final IconData icon;

  const _BadgeData({
    required this.title,
    required this.description,
    required this.unlocked,
    required this.icon,
  });
}

class _BadgeCard extends StatelessWidget {
  final _BadgeData badge;

  const _BadgeCard({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: badge.unlocked ? Colors.white : AppColors.mint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: badge.unlocked
                ? AppColors.leafGreen
                : const Color(0xFFB8C4B0),
            child: Icon(badge.icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  badge.description,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            badge.unlocked ? Icons.lock_open : Icons.lock_outline,
            color: AppColors.pineGreen,
          ),
        ],
      ),
    );
  }
}

bool _hasSafetyPlan(SafetyPlan plan) {
  return [
    plan.warningSigns,
    plan.copingSteps,
    plan.trustedPeople,
    plan.safePlaces,
    plan.emergencyNumbers,
  ].any((value) => value.trim().isNotEmpty);
}
