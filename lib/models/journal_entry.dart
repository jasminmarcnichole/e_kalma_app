class JournalEntry {
  final String prompt;
  final String text;
  final List<String> tags;
  final String? mood;
  final int? moodScore;
  final DateTime createdAt;

  const JournalEntry({
    required this.prompt,
    required this.text,
    required this.tags,
    this.mood,
    this.moodScore,
    required this.createdAt,
  });

  Map<String, Object> toJson() {
    final data = <String, Object>{
      'prompt': prompt,
      'text': text,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
    };
    final linkedMood = mood;
    final linkedMoodScore = moodScore;
    if (linkedMood != null) data['mood'] = linkedMood;
    if (linkedMoodScore != null) data['moodScore'] = linkedMoodScore;
    return data;
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      prompt: json['prompt']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((tag) => tag.toString())
          .toList(),
      mood: json['mood']?.toString(),
      moodScore: (json['moodScore'] as num?)?.toInt(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
