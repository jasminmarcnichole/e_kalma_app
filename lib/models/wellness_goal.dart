class WellnessGoal {
  final String id;
  final String title;
  final String category;
  final int targetPerWeek;
  final List<DateTime> completedDates;
  final DateTime createdAt;

  const WellnessGoal({
    required this.id,
    required this.title,
    required this.category,
    required this.targetPerWeek,
    required this.completedDates,
    required this.createdAt,
  });

  WellnessGoal copyWith({
    String? title,
    String? category,
    int? targetPerWeek,
    List<DateTime>? completedDates,
  }) {
    return WellnessGoal(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      targetPerWeek: targetPerWeek ?? this.targetPerWeek,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt,
    );
  }

  Map<String, Object> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'targetPerWeek': targetPerWeek,
      'completedDates': completedDates
          .map((date) => date.toIso8601String())
          .toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WellnessGoal.fromJson(Map<String, dynamic> json) {
    return WellnessGoal(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Wellness goal',
      category: json['category']?.toString() ?? 'General',
      targetPerWeek: (json['targetPerWeek'] as num?)?.toInt() ?? 3,
      completedDates: (json['completedDates'] as List<dynamic>? ?? const [])
          .map((date) => DateTime.tryParse(date.toString()))
          .whereType<DateTime>()
          .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
