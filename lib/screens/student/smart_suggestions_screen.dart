import 'package:flutter/material.dart';

import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_goal.dart';
import '../../models/wellness_profile.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class SmartSuggestionsScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const SmartSuggestionsScreen({
    super.key,
    required this.moodHistory,
    this.wellnessProfile,
  });

  @override
  State<SmartSuggestionsScreen> createState() => _SmartSuggestionsScreenState();
}

class _SmartSuggestionsScreenState extends State<SmartSuggestionsScreen> {
  List<JournalEntry> journals = [];
  List<WellnessGoal> goals = [];
  Map<String, Map<String, int>> selfCareStats = {};

  @override
  void initState() {
    super.initState();
    loadLocalSignals();
  }

  Future<void> loadLocalSignals() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedGoals = await LocalAppStorage.loadWellnessGoals();
    final savedSelfCare = await LocalAppStorage.loadSelfCareStats();
    if (!mounted) return;
    setState(() {
      journals = savedJournals;
      goals = savedGoals;
      selfCareStats = savedSelfCare;
    });
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = buildSmartSuggestions(
      moodHistory: widget.moodHistory,
      journals: journals,
      goals: goals,
      selfCareStats: selfCareStats,
      profile: widget.wellnessProfile,
    );

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Smart Suggestions')),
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
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 34),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Suggestions use local mood, journal, goal, and self-care patterns on this device.',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(suggestions.length, (index) {
            final suggestion = suggestions[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 60 * index),
              child: _SuggestionCard(suggestion: suggestion),
            );
          }),
        ],
      ),
    );
  }
}

class SmartSuggestion {
  final String title;
  final String body;
  final String action;
  final IconData icon;
  final Color color;

  const SmartSuggestion({
    required this.title,
    required this.body,
    required this.action,
    required this.icon,
    required this.color,
  });
}

class _SuggestionCard extends StatelessWidget {
  final SmartSuggestion suggestion;

  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: suggestion.color.withValues(alpha: 0.14),
            child: Icon(suggestion.icon, color: suggestion.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  suggestion.body,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  suggestion.action,
                  style: TextStyle(
                    color: suggestion.color,
                    fontWeight: FontWeight.w800,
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

List<SmartSuggestion> buildSmartSuggestions({
  required List<MoodEntry> moodHistory,
  required List<JournalEntry> journals,
  required List<WellnessGoal> goals,
  required Map<String, Map<String, int>> selfCareStats,
  required WellnessProfile? profile,
}) {
  final suggestions = <SmartSuggestion>[];
  final recentAverage = _recentAverage(moodHistory);
  final lowTag = _lowestMoodTag(moodHistory);
  final journalCountThisWeek = _countThisWeek(
    journals.map((entry) => entry.createdAt),
  );
  final goalBehind = goals
      .where((goal) => _completedThisWeek(goal) < goal.targetPerWeek)
      .toList();
  final helpfulSelfCare = _mostHelpfulSelfCare(selfCareStats);

  if (recentAverage > 0 && recentAverage <= 2.5) {
    suggestions.add(
      const SmartSuggestion(
        title: 'Prioritize stabilization today',
        body:
            'Your recent mood average is lower than usual. Start with grounding before trying to solve everything.',
        action: 'Open Safety Support or do 5-4-3-2-1 grounding.',
        icon: Icons.health_and_safety_outlined,
        color: Color(0xFFE0643A),
      ),
    );
  }

  if (lowTag != null) {
    suggestions.add(
      SmartSuggestion(
        title: '$lowTag may need extra care',
        body:
            'Mood entries tagged $lowTag have been linked with lower scores recently.',
        action: lowTag == 'Sleep'
            ? 'Try Sleep Support tonight and set an evening reminder.'
            : 'Journal what makes $lowTag difficult, then choose one small next step.',
        icon: Icons.sell_outlined,
        color: AppColors.leafGreen,
      ),
    );
  }

  if (journalCountThisWeek == 0) {
    suggestions.add(
      const SmartSuggestion(
        title: 'Add one reflection',
        body:
            'No journal entry is saved this week. One short reflection can make your report more useful.',
        action: 'Open Guided Journal and write 3-5 sentences.',
        icon: Icons.edit_note,
        color: Color(0xFF6E8CB8),
      ),
    );
  }

  if (goalBehind.isNotEmpty) {
    final goal = goalBehind.first;
    suggestions.add(
      SmartSuggestion(
        title: 'Goal needs attention',
        body:
            '${goal.title} is below its weekly target of ${goal.targetPerWeek}.',
        action: 'Mark one goal action done today or lower the target.',
        icon: Icons.flag_outlined,
        color: Color(0xFFD6A667),
      ),
    );
  }

  if (helpfulSelfCare != null) {
    suggestions.add(
      SmartSuggestion(
        title: 'Repeat what helped',
        body:
            '$helpfulSelfCare has been rated helpful in your self-care history.',
        action: 'Use it again before a stressful task.',
        icon: Icons.self_improvement,
        color: AppColors.pineGreen,
      ),
    );
  }

  if (profile?.trustedContactName.trim().isNotEmpty == true) {
    suggestions.add(
      SmartSuggestion(
        title: 'Use your support person',
        body:
            '${profile!.trustedContactName} is listed as a trusted contact in your profile.',
        action: 'Send a short check-in message when emotions feel heavy.',
        icon: Icons.person_pin_outlined,
        color: Color(0xFF8B6FC0),
      ),
    );
  }

  if (suggestions.isEmpty) {
    suggestions.add(
      const SmartSuggestion(
        title: 'Keep the routine simple',
        body:
            'Your current data looks steady. Continue with one mood check-in and one small self-care action today.',
        action: 'Check in again tomorrow to keep the pattern clear.',
        icon: Icons.check_circle_outline,
        color: AppColors.leafGreen,
      ),
    );
  }

  return suggestions.take(5).toList();
}

double _recentAverage(List<MoodEntry> moodHistory) {
  final recent = [...moodHistory]..sort((a, b) => b.date.compareTo(a.date));
  final sample = recent.take(5).toList();
  if (sample.isEmpty) return 0;
  return sample.map((entry) => entry.score).reduce((a, b) => a + b) /
      sample.length;
}

String? _lowestMoodTag(List<MoodEntry> moodHistory) {
  final scores = <String, List<int>>{};
  for (final entry in moodHistory) {
    for (final tag in entry.tags) {
      scores.putIfAbsent(tag, () => []).add(entry.score);
    }
  }
  if (scores.isEmpty) return null;
  final averages = scores.entries.map((entry) {
    final average = entry.value.reduce((a, b) => a + b) / entry.value.length;
    return MapEntry(entry.key, average);
  }).toList()..sort((a, b) => a.value.compareTo(b.value));
  return averages.first.key;
}

int _countThisWeek(Iterable<DateTime> dates) {
  final now = DateTime.now();
  final weekStart = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: now.weekday - 1));
  return dates.where((date) => !date.isBefore(weekStart)).length;
}

int _completedThisWeek(WellnessGoal goal) =>
    _countThisWeek(goal.completedDates);

String? _mostHelpfulSelfCare(Map<String, Map<String, int>> stats) {
  if (stats.isEmpty) return null;
  final sorted = stats.entries.toList()
    ..sort((a, b) {
      final helpfulA = a.value['helpful'] ?? 0;
      final helpfulB = b.value['helpful'] ?? 0;
      return helpfulB.compareTo(helpfulA);
    });
  final best = sorted.first;
  return (best.value['helpful'] ?? 0) > 0 ? best.key : null;
}
