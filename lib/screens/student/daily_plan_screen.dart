import 'package:flutter/material.dart';
import '../../models/wellness_profile.dart';

class DailyPlanScreen extends StatefulWidget {
  final WellnessProfile? wellnessProfile;
  final void Function(int coins) onEarnCoins;
  const DailyPlanScreen({
    super.key,
    required this.wellnessProfile,
    required this.onEarnCoins,
  });
  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  final Set<int> completed = {};
  List<Map<String, Object>> get tasks => [
    {
      'title': 'Mood Check-in',
      'description': 'Record your mood for today.',
      'icon': Icons.mood_outlined,
      'coins': 10,
    },
    {
      'title': 'Self-Care Activity',
      'description': 'Complete one calm activity.',
      'icon': Icons.self_improvement,
      'coins': 20,
    },
    {
      'title': 'Reflection Journal',
      'description': 'Write a short reflection.',
      'icon': Icons.edit_note,
      'coins': 20,
    },
    {
      'title': 'Kind Thought',
      'description': 'Write one kind thought for yourself.',
      'icon': Icons.favorite_border,
      'coins': 10,
    },
  ];
  void done(int i, int coins) {
    if (completed.contains(i)) return;
    setState(() => completed.add(i));
    widget.onEarnCoins(coins);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task completed. You earned $coins Calm Coins.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = completed.length / tasks.length;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Daily Plan',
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Personalized Plan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${completed.length} of ${tasks.length} tasks completed',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF9CAF62)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          ...List.generate(tasks.length, (i) {
            final t = tasks[i];
            final isDone = completed.contains(i);
            final coins = t['coins'] as int;
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  onTap: () => done(i, coins),
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isDone
                              ? const Color(0xFF9CAF62)
                              : const Color(0xFFDDEED8),
                          child: Icon(
                            isDone ? Icons.check : t['icon'] as IconData,
                            color: isDone
                                ? Colors.white
                                : const Color(0xFF0F5132),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t['title'].toString(),
                                style: const TextStyle(
                                  color: Color(0xFF123524),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                t['description'].toString(),
                                style: const TextStyle(
                                  color: Color(0xFF567262),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '+$coins',
                          style: const TextStyle(
                            color: Color(0xFF0F5132),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          if (completed.length == tasks.length)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4E4),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Text(
                'Great job. You completed your wellness plan for today.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF123524),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
