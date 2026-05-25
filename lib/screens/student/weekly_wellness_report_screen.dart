import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class WeeklyWellnessReportScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const WeeklyWellnessReportScreen({
    super.key,
    required this.moodHistory,
    this.wellnessProfile,
  });

  @override
  State<WeeklyWellnessReportScreen> createState() =>
      _WeeklyWellnessReportScreenState();
}

class _WeeklyWellnessReportScreenState
    extends State<WeeklyWellnessReportScreen> {
  List<JournalEntry> journalEntries = [];
  Map<String, Map<String, int>> selfCareStats = {};

  @override
  void initState() {
    super.initState();
    loadReportData();
  }

  Future<void> loadReportData() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedSelfCare = await LocalAppStorage.loadSelfCareStats();
    if (!mounted) return;
    setState(() {
      journalEntries = savedJournals;
      selfCareStats = savedSelfCare;
    });
  }

  @override
  Widget build(BuildContext context) {
    final report = _WeeklyReport.from(
      moodHistory: widget.moodHistory,
      journalEntries: journalEntries,
      selfCareStats: selfCareStats,
      wellnessProfile: widget.wellnessProfile,
    );

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        title: const Text('Weekly Report'),
        actions: [
          IconButton(
            tooltip: 'Copy report',
            onPressed: () => copyReport(report),
            icon: const Icon(Icons.copy_all_outlined),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your last 7 days',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    report.summary,
                    style: const TextStyle(color: Colors.white70, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ReportMetricCard(
                  label: 'Mood avg',
                  value: report.averageMoodText,
                  icon: Icons.mood_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReportMetricCard(
                  label: 'Check-ins',
                  value: '${report.moodCount}',
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ReportMetricCard(
                  label: 'Journals',
                  value: '${report.journalCount}',
                  icon: Icons.edit_note,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReportMetricCard(
                  label: 'Self-care',
                  value: '${report.selfCareCompleted}',
                  icon: Icons.self_improvement,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ReportInsightCard(
            title: 'Common theme',
            icon: Icons.sell_outlined,
            body: report.topTag == null
                ? 'Add tags to mood check-ins to reveal what affects your week.'
                : '${report.topTag} appeared most often in your mood notes.',
          ),
          _ReportInsightCard(
            title: 'Suggested focus',
            icon: Icons.lightbulb_outline,
            body: report.suggestedFocus,
          ),
          _ReportInsightCard(
            title: 'Care streak',
            icon: Icons.local_fire_department_outlined,
            body: report.streak == 0
                ? 'Start with one check-in today to begin your streak.'
                : '${report.streak} day${report.streak == 1 ? '' : 's'} of recent mood check-ins.',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => copyReport(report),
            icon: const Icon(Icons.ios_share_outlined),
            label: const Text('Copy Report Summary'),
          ),
        ],
      ),
    );
  }

  Future<void> copyReport(_WeeklyReport report) async {
    await Clipboard.setData(ClipboardData(text: report.exportText));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Weekly report copied.')));
  }
}

class _ReportMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ReportMetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.leafGreen),
            const SizedBox(height: 12),
            AppAnimatedValue(
              value: value,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportInsightCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String body;

  const _ReportInsightCard({
    required this.title,
    required this.icon,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 130),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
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
              backgroundColor: AppColors.mint,
              child: Icon(icon, color: AppColors.pineGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.deepGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyReport {
  final int moodCount;
  final double averageMood;
  final int journalCount;
  final int selfCareCompleted;
  final int selfCareHelpful;
  final int streak;
  final String? topTag;
  final String suggestedFocus;

  const _WeeklyReport({
    required this.moodCount,
    required this.averageMood,
    required this.journalCount,
    required this.selfCareCompleted,
    required this.selfCareHelpful,
    required this.streak,
    required this.topTag,
    required this.suggestedFocus,
  });

  String get averageMoodText =>
      averageMood == 0 ? '-' : averageMood.toStringAsFixed(1);

  String get summary {
    if (moodCount == 0) {
      return 'No mood check-ins yet this week. Start with one entry to build a clearer pattern.';
    }
    return 'You logged $moodCount mood check-in${moodCount == 1 ? '' : 's'}, wrote $journalCount reflection${journalCount == 1 ? '' : 's'}, and completed $selfCareCompleted self-care ${selfCareCompleted == 1 ? 'activity' : 'activities'}.';
  }

  String get exportText {
    return [
      'E-Kalma Weekly Wellness Report',
      'Mood average: $averageMoodText',
      'Mood check-ins: $moodCount',
      'Journal entries: $journalCount',
      'Self-care completed: $selfCareCompleted',
      'Helpful self-care ratings: $selfCareHelpful',
      'Top tag: ${topTag ?? 'None yet'}',
      'Suggested focus: $suggestedFocus',
    ].join('\n');
  }

  factory _WeeklyReport.from({
    required List<MoodEntry> moodHistory,
    required List<JournalEntry> journalEntries,
    required Map<String, Map<String, int>> selfCareStats,
    required WellnessProfile? wellnessProfile,
  }) {
    final now = DateTime.now();
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6));

    final weeklyMoods = moodHistory
        .where((entry) => !_dateOnly(entry.date).isBefore(weekStart))
        .toList();
    final average = weeklyMoods.isEmpty
        ? 0.0
        : weeklyMoods.map((entry) => entry.score).reduce((a, b) => a + b) /
              weeklyMoods.length;
    final weeklyJournals = journalEntries
        .where((entry) => !_dateOnly(entry.createdAt).isBefore(weekStart))
        .length;
    final selfCareCompleted = selfCareStats.values.fold<int>(
      0,
      (total, item) => total + (item['completed'] ?? 0),
    );
    final selfCareHelpful = selfCareStats.values.fold<int>(
      0,
      (total, item) => total + (item['helpful'] ?? 0),
    );
    final topTag = _topTag(weeklyMoods);
    final goal = wellnessProfile?.goals.isNotEmpty == true
        ? wellnessProfile!.goals.first
        : 'Improve Mood';

    return _WeeklyReport(
      moodCount: weeklyMoods.length,
      averageMood: average,
      journalCount: weeklyJournals,
      selfCareCompleted: selfCareCompleted,
      selfCareHelpful: selfCareHelpful,
      streak: _moodStreak(moodHistory),
      topTag: topTag,
      suggestedFocus: _suggestedFocus(average, topTag, goal),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String? _topTag(List<MoodEntry> entries) {
  final counts = <String, int>{};
  for (final entry in entries) {
    for (final tag in entry.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}

int _moodStreak(List<MoodEntry> moodHistory) {
  final days = moodHistory.map((entry) => _dateOnly(entry.date)).toSet();
  var streak = 0;
  var cursor = _dateOnly(DateTime.now());

  while (days.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return streak;
}

String _suggestedFocus(double average, String? topTag, String goal) {
  if (average > 0 && average <= 2.5) {
    return 'Keep the week gentle: use grounding first, then contact support if the low mood continues.';
  }
  if (topTag == 'Sleep') {
    return 'Protect your evening routine and try a reminder before bedtime.';
  }
  if (topTag == 'School' || topTag == 'Stress') {
    return 'Use a short breathing break before schoolwork and journal what feels most urgent.';
  }
  return 'Continue focusing on $goal with one mood check-in and one small self-care action each day.';
}
