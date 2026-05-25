import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';

class MoodAnalyticsScreen extends StatelessWidget {
  final List<MoodEntry> moodHistory;
  const MoodAnalyticsScreen({super.key, required this.moodHistory});
  @override
  Widget build(BuildContext context) {
    final total = moodHistory.length;
    final avg = total == 0
        ? 0.0
        : moodHistory.map((e) => e.score).reduce((a, b) => a + b) / total;
    final good = moodHistory.where((e) => e.score >= 4).length;
    final low = moodHistory.where((e) => e.score <= 2).length;
    final recent = [...moodHistory]..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Mood Analytics',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0F5132),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Average Mood',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  avg == 0 ? '-' : avg.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  avg >= 3.5
                      ? 'Generally Good'
                      : avg == 0
                      ? 'No data yet'
                      : 'Needs Support',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _Stat(title: 'Entries', value: '$total'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(title: 'Good Days', value: '$good'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(title: 'Low Days', value: '$low'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent Mood Records',
            style: TextStyle(
              color: Color(0xFF123524),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...recent
              .take(7)
              .map(
                (e) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Text(e.emoji, style: const TextStyle(fontSize: 30)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          e.mood,
                          style: const TextStyle(
                            color: Color(0xFF123524),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${e.date.month}/${e.date.day}',
                        style: const TextStyle(color: Color(0xFF567262)),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String title, value;
  const _Stat({required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF123524),
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: Color(0xFF567262)),
        ),
      ],
    ),
  );
}
