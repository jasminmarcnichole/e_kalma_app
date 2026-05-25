import 'package:flutter/material.dart';

import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class MoodTriggerInsightsScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;

  const MoodTriggerInsightsScreen({super.key, required this.moodHistory});

  @override
  State<MoodTriggerInsightsScreen> createState() =>
      _MoodTriggerInsightsScreenState();
}

class _MoodTriggerInsightsScreenState extends State<MoodTriggerInsightsScreen> {
  List<JournalEntry> journals = [];
  List<DateTime> selfCareDates = [];

  @override
  void initState() {
    super.initState();
    loadInsightData();
  }

  Future<void> loadInsightData() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedSelfCareDates =
        await LocalAppStorage.loadSelfCareCompletionDates();
    if (!mounted) return;
    setState(() {
      journals = savedJournals;
      selfCareDates = savedSelfCareDates;
    });
  }

  @override
  Widget build(BuildContext context) {
    final insights = _buildInsights(
      widget.moodHistory,
      journals,
      selfCareDates,
    );
    final lowTrigger = _lowestMoodTag(widget.moodHistory);
    final selfCareLift = _selfCareLift(widget.moodHistory, selfCareDates);

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Mood Trigger Insights')),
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
                    Icons.psychology_alt_outlined,
                    color: Colors.white,
                    size: 38,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      lowTrigger == null
                          ? 'Log moods with tags to reveal patterns.'
                          : '$lowTrigger may be affecting your lower mood days.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.mood_outlined,
                    label: 'Mood logs',
                    value: '${widget.moodHistory.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.edit_note,
                    label: 'Journals',
                    value: '${journals.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.self_improvement,
                    label: 'Care days',
                    value: '${selfCareDates.length}',
                  ),
                ),
              ],
            ),
          ),
          if (selfCareLift != null) ...[
            const SizedBox(height: 16),
            AppFadeSlide(
              delay: const Duration(milliseconds: 115),
              child: _InsightCard(
                insight: _Insight(
                  title: 'Self-care comparison',
                  body: selfCareLift,
                  icon: Icons.trending_up,
                  color: AppColors.leafGreen,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Pattern Cards',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(insights.length, (index) {
            return AppFadeSlide(
              delay: Duration(milliseconds: 50 * index),
              child: _InsightCard(insight: insights[index]),
            );
          }),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final _Insight insight;

  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: insight.color.withValues(alpha: 0.14),
            child: Icon(insight.icon, color: insight.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  insight.body,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.45,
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

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.pineGreen),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _Insight {
  final String title;
  final String body;
  final IconData icon;
  final Color color;

  const _Insight({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });
}

List<_Insight> _buildInsights(
  List<MoodEntry> moods,
  List<JournalEntry> journals,
  List<DateTime> selfCareDates,
) {
  if (moods.length < 3) {
    return const [
      _Insight(
        title: 'More data needed',
        body:
            'Log moods for a few more days and include tags like Sleep, School, Stress, or Relationships.',
        icon: Icons.add_chart_outlined,
        color: AppColors.leafGreen,
      ),
      _Insight(
        title: 'Try tag-based check-ins',
        body:
            'The more specific your mood tags are, the better your future pattern cards become.',
        icon: Icons.sell_outlined,
        color: Color(0xFF6FA8A0),
      ),
    ];
  }

  final insights = <_Insight>[];
  final lowTag = _lowestMoodTag(moods);
  if (lowTag != null) {
    insights.add(
      _Insight(
        title: 'Possible low-mood trigger',
        body:
            '$lowTag appears on lower mood entries. Plan a small support action before or after this trigger.',
        icon: Icons.warning_amber_outlined,
        color: const Color(0xFFE0643A),
      ),
    );
  }

  final highTag = _highestMoodTag(moods);
  if (highTag != null) {
    insights.add(
      _Insight(
        title: 'Helpful mood support',
        body:
            '$highTag appears with better mood entries. Keep this as part of your routine when possible.',
        icon: Icons.eco_outlined,
        color: AppColors.leafGreen,
      ),
    );
  }

  final dayPattern = _lowestWeekday(moods);
  if (dayPattern != null) {
    insights.add(
      _Insight(
        title: 'Weekly timing pattern',
        body:
            '$dayPattern has your lowest average mood. Add a reminder, journal prompt, or self-care action on that day.',
        icon: Icons.calendar_month_outlined,
        color: const Color(0xFF6E8CB8),
      ),
    );
  }

  final journalTheme = _lowMoodJournalTheme(journals);
  if (journalTheme != null) {
    insights.add(
      _Insight(
        title: 'Journal theme to watch',
        body:
            '$journalTheme appears in low-mood reflections. Consider bringing this theme into a counselor conversation.',
        icon: Icons.edit_note,
        color: const Color(0xFFD6A667),
      ),
    );
  }

  if (insights.isEmpty) {
    insights.add(
      const _Insight(
        title: 'Stable pattern',
        body:
            'Your recent data does not show a strong trigger yet. Keep logging mood tags to reveal clearer signals.',
        icon: Icons.insights_outlined,
        color: AppColors.leafGreen,
      ),
    );
  }

  return insights;
}

String? _selfCareLift(List<MoodEntry> moods, List<DateTime> selfCareDates) {
  if (moods.length < 3 || selfCareDates.isEmpty) return null;
  final careDays = selfCareDates
      .map((date) => DateTime(date.year, date.month, date.day))
      .toSet();
  final careMood = moods
      .where((entry) => careDays.contains(_dayOnly(entry.date)))
      .map((entry) => entry.score)
      .toList();
  final otherMood = moods
      .where((entry) => !careDays.contains(_dayOnly(entry.date)))
      .map((entry) => entry.score)
      .toList();
  if (careMood.isEmpty || otherMood.isEmpty) return null;

  final careAverage = careMood.reduce((a, b) => a + b) / careMood.length;
  final otherAverage = otherMood.reduce((a, b) => a + b) / otherMood.length;
  final difference = careAverage - otherAverage;
  if (difference.abs() < 0.25) {
    return 'Mood scores are similar on self-care and non-self-care days. Keep tracking to see if a clearer pattern appears.';
  }
  if (difference > 0) {
    return 'Mood is about ${difference.toStringAsFixed(1)} points higher on self-care days.';
  }
  return 'Mood is lower on logged self-care days, which may mean you use self-care when days are already harder.';
}

String? _lowestMoodTag(List<MoodEntry> entries) {
  final scores = _scoresByTag(entries);
  if (scores.isEmpty) return null;
  final sorted = scores.entries.toList()
    ..sort((a, b) => _average(a.value).compareTo(_average(b.value)));
  return sorted.first.key;
}

String? _highestMoodTag(List<MoodEntry> entries) {
  final scores = _scoresByTag(entries);
  if (scores.isEmpty) return null;
  final sorted = scores.entries.toList()
    ..sort((a, b) => _average(b.value).compareTo(_average(a.value)));
  return sorted.first.key;
}

Map<String, List<int>> _scoresByTag(List<MoodEntry> entries) {
  final scores = <String, List<int>>{};
  for (final entry in entries) {
    for (final tag in entry.tags) {
      scores.putIfAbsent(tag, () => []).add(entry.score);
    }
  }
  return scores;
}

String? _lowestWeekday(List<MoodEntry> entries) {
  final scores = <int, List<int>>{};
  for (final entry in entries) {
    scores.putIfAbsent(entry.date.weekday, () => []).add(entry.score);
  }
  if (scores.length < 2) return null;
  final sorted = scores.entries.toList()
    ..sort((a, b) => _average(a.value).compareTo(_average(b.value)));
  return _weekdayNames[sorted.first.key - 1];
}

String? _lowMoodJournalTheme(List<JournalEntry> journals) {
  final lowMoodTags = journals
      .where((entry) => (entry.moodScore ?? 5) <= 2)
      .expand((entry) => entry.tags)
      .toList();
  if (lowMoodTags.isEmpty) return null;
  final counts = <String, int>{};
  for (final tag in lowMoodTags) {
    counts[tag] = (counts[tag] ?? 0) + 1;
  }
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}

double _average(List<int> values) {
  return values.reduce((a, b) => a + b) / values.length;
}

DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
