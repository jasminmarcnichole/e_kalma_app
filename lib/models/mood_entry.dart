class MoodEntry {
  final String mood;
  final String emoji;
  final int score;
  final String note;
  final List<String> tags;
  final DateTime date;

  const MoodEntry({
    required this.mood,
    required this.emoji,
    required this.score,
    required this.note,
    this.tags = const [],
    required this.date,
  });

  Map<String, Object> toJson() {
    return {
      'mood': mood,
      'emoji': emoji,
      'score': score,
      'note': note,
      'tags': tags,
      'date': date.toIso8601String(),
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      mood: json['mood']?.toString() ?? 'Good',
      emoji: json['emoji']?.toString() ?? '\u{1F642}',
      score: (json['score'] as num?)?.toInt() ?? 4,
      note: json['note']?.toString() ?? 'No note added.',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((tag) => tag.toString())
          .toList(),
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
