class WellnessPlan {
  final String weeklyFocus;
  final List<int> checkInDays;
  final List<int> journalDays;
  final List<String> selfCareActivities;
  final String supportAction;
  final DateTime updatedAt;

  const WellnessPlan({
    required this.weeklyFocus,
    required this.checkInDays,
    required this.journalDays,
    required this.selfCareActivities,
    required this.supportAction,
    required this.updatedAt,
  });

  WellnessPlan copyWith({
    String? weeklyFocus,
    List<int>? checkInDays,
    List<int>? journalDays,
    List<String>? selfCareActivities,
    String? supportAction,
    DateTime? updatedAt,
  }) {
    return WellnessPlan(
      weeklyFocus: weeklyFocus ?? this.weeklyFocus,
      checkInDays: checkInDays ?? this.checkInDays,
      journalDays: journalDays ?? this.journalDays,
      selfCareActivities: selfCareActivities ?? this.selfCareActivities,
      supportAction: supportAction ?? this.supportAction,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object> toJson() {
    return {
      'weeklyFocus': weeklyFocus,
      'checkInDays': checkInDays,
      'journalDays': journalDays,
      'selfCareActivities': selfCareActivities,
      'supportAction': supportAction,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WellnessPlan.fromJson(Map<String, dynamic> json) {
    return WellnessPlan(
      weeklyFocus: json['weeklyFocus']?.toString() ?? 'Build a calmer routine',
      checkInDays: (json['checkInDays'] as List<dynamic>? ?? const [1, 3, 5])
          .map((item) => (item as num?)?.toInt())
          .whereType<int>()
          .toList(),
      journalDays: (json['journalDays'] as List<dynamic>? ?? const [2, 4])
          .map((item) => (item as num?)?.toInt())
          .whereType<int>()
          .toList(),
      selfCareActivities:
          (json['selfCareActivities'] as List<dynamic>? ??
                  const ['Breathing', 'Stretching'])
              .map((item) => item.toString())
              .toList(),
      supportAction:
          json['supportAction']?.toString() ?? 'Message a trusted person',
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static WellnessPlan initial() {
    return WellnessPlan(
      weeklyFocus: 'Build a calmer routine',
      checkInDays: const [1, 3, 5],
      journalDays: const [2, 4],
      selfCareActivities: const ['Breathing', 'Gratitude', 'Stretching'],
      supportAction: 'Message a trusted person',
      updatedAt: DateTime.now(),
    );
  }
}
