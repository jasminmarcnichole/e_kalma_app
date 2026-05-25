import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/mood_entry.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class MoodChartsScreen extends StatelessWidget {
  final List<MoodEntry> moodHistory;

  const MoodChartsScreen({super.key, required this.moodHistory});

  @override
  Widget build(BuildContext context) {
    final recentPoints = _lastSevenMoodPoints(moodHistory);
    final distribution = _moodDistribution(moodHistory);
    final tagScores = _tagScores(moodHistory);
    final average = moodHistory.isEmpty
        ? 0.0
        : moodHistory.map((entry) => entry.score).reduce((a, b) => a + b) /
              moodHistory.length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Mood Charts')),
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
                  const Icon(Icons.show_chart, color: Colors.white, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mood patterns',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          moodHistory.isEmpty
                              ? 'Save mood check-ins to build your trend.'
                              : '${moodHistory.length} logs - average ${average.toStringAsFixed(1)} of 5',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ChartCard(
            title: 'Last 7 days',
            icon: Icons.timeline,
            child: SizedBox(
              height: 210,
              child: _MoodTrendChart(points: recentPoints),
            ),
          ),
          const SizedBox(height: 14),
          _ChartCard(
            title: 'Mood mix',
            icon: Icons.bar_chart,
            child: Column(
              children: distribution.entries
                  .map(
                    (entry) => _DistributionBar(
                      label: _labelForScore(entry.key),
                      value: entry.value,
                      maxValue: math.max(
                        1,
                        distribution.values.fold<int>(
                          0,
                          (max, value) => math.max(max, value),
                        ),
                      ),
                      color: _colorForScore(entry.key),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          _ChartCard(
            title: 'Tag impact',
            icon: Icons.sell_outlined,
            child: tagScores.isEmpty
                ? const _EmptyChartMessage(
                    message: 'Add tags to mood check-ins to compare patterns.',
                  )
                : Column(
                    children: tagScores
                        .map(
                          (tag) => _TagScoreBar(
                            tag: tag,
                            maxScore: tagScores
                                .map((item) => item.averageScore)
                                .fold<double>(
                                  1,
                                  (max, value) => math.max(max, value),
                                ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.leafGreen),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _MoodTrendChart extends StatelessWidget {
  final List<_MoodPoint> points;

  const _MoodTrendChart({required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.every((point) => point.score == 0)) {
      return const _EmptyChartMessage(
        message: 'No mood entries in the last 7 days yet.',
      );
    }

    return CustomPaint(
      painter: _MoodTrendPainter(points),
      child: Padding(
        padding: const EdgeInsets.only(top: 176),
        child: Row(
          children: points
              .map(
                (point) => Expanded(
                  child: Text(
                    point.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _MoodTrendPainter extends CustomPainter {
  final List<_MoodPoint> points;

  const _MoodTrendPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - 34;
    final chartWidth = size.width;
    final axisPaint = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    final linePaint = Paint()
      ..color = AppColors.leafGreen
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.leafGreen.withValues(alpha: 0.22),
          AppColors.leafGreen.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight));

    for (var i = 1; i <= 5; i++) {
      final y = chartHeight - ((i - 1) / 4 * chartHeight);
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), axisPaint);
    }

    final plotted = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      if (point.score == 0) continue;
      final x = points.length == 1 ? 0.0 : i / (points.length - 1) * chartWidth;
      final y = chartHeight - ((point.score - 1) / 4 * chartHeight);
      plotted.add(Offset(x, y));
    }

    if (plotted.length < 2) {
      for (final point in plotted) {
        canvas.drawCircle(point, 6, Paint()..color = AppColors.leafGreen);
      }
      return;
    }

    final path = Path()..moveTo(plotted.first.dx, plotted.first.dy);
    for (var i = 1; i < plotted.length; i++) {
      path.lineTo(plotted[i].dx, plotted[i].dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(plotted.last.dx, chartHeight)
      ..lineTo(plotted.first.dx, chartHeight)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    for (final point in plotted) {
      canvas.drawCircle(point, 6, Paint()..color = Colors.white);
      canvas.drawCircle(point, 5, Paint()..color = AppColors.leafGreen);
    }
  }

  @override
  bool shouldRepaint(covariant _MoodTrendPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

class _DistributionBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;

  const _DistributionBar({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percent = value / maxValue;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 12,
                backgroundColor: AppColors.mint,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagScoreBar extends StatelessWidget {
  final _TagScore tag;
  final double maxScore;

  const _TagScoreBar({required this.tag, required this.maxScore});

  @override
  Widget build(BuildContext context) {
    final percent = tag.averageScore / maxScore;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tag.label,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${tag.averageScore.toStringAsFixed(1)} avg',
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: AppColors.mint,
              valueColor: AlwaysStoppedAnimation(
                _colorForScore(tag.averageScore.round()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChartMessage extends StatelessWidget {
  final String message;

  const _EmptyChartMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.mutedText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MoodPoint {
  final String label;
  final int score;

  const _MoodPoint({required this.label, required this.score});
}

class _TagScore {
  final String label;
  final double averageScore;

  const _TagScore({required this.label, required this.averageScore});
}

List<_MoodPoint> _lastSevenMoodPoints(List<MoodEntry> entries) {
  final now = DateTime.now();
  final byDate = {for (final entry in entries) _dateOnly(entry.date): entry};

  return List.generate(7, (index) {
    final date = _dateOnly(now.subtract(Duration(days: 6 - index)));
    return _MoodPoint(
      label: _weekdayShort(date.weekday),
      score: byDate[date]?.score ?? 0,
    );
  });
}

Map<int, int> _moodDistribution(List<MoodEntry> entries) {
  return {
    for (var score = 5; score >= 1; score--)
      score: entries.where((entry) => entry.score == score).length,
  };
}

List<_TagScore> _tagScores(List<MoodEntry> entries) {
  final totals = <String, List<int>>{};
  for (final entry in entries) {
    for (final tag in entry.tags) {
      totals.putIfAbsent(tag, () => []).add(entry.score);
    }
  }

  final scores = totals.entries.map((entry) {
    final average = entry.value.reduce((a, b) => a + b) / entry.value.length;
    return _TagScore(label: entry.key, averageScore: average);
  }).toList()..sort((a, b) => b.averageScore.compareTo(a.averageScore));

  return scores.take(6).toList();
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _weekdayShort(int weekday) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return days[weekday - 1];
}

String _labelForScore(int score) {
  return switch (score) {
    5 => 'Great',
    4 => 'Good',
    3 => 'Okay',
    2 => 'Sad',
    _ => 'Awful',
  };
}

Color _colorForScore(int score) {
  if (score <= 1) return const Color(0xFFE95A4A);
  if (score == 2) return const Color(0xFFF5A623);
  if (score == 3) return const Color(0xFF5F6C7B);
  if (score == 4) return const Color(0xFF9AC35D);
  return const Color(0xFF55B85A);
}
