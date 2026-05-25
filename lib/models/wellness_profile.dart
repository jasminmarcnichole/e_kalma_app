class WellnessProfile {
  final String name;
  final String gender;
  final int age;
  final List<String> goals;
  final List<String> causes;
  final String stressFrequency;
  final String supportLevel;
  final String preferredReminderTime;
  final String selfCareStyle;
  final String trustedContactName;
  final String eatingHabit;
  final String meditationExperience;
  final String sleepQuality;
  final String happinessLevel;

  const WellnessProfile({
    required this.name,
    required this.gender,
    required this.age,
    required this.goals,
    required this.causes,
    required this.stressFrequency,
    this.supportLevel = 'I can manage with occasional support',
    this.preferredReminderTime = '8:00 PM',
    this.selfCareStyle = 'Short guided activities',
    this.trustedContactName = '',
    required this.eatingHabit,
    required this.meditationExperience,
    required this.sleepQuality,
    required this.happinessLevel,
  });

  WellnessProfile copyWith({
    String? name,
    String? gender,
    int? age,
    List<String>? goals,
    List<String>? causes,
    String? stressFrequency,
    String? supportLevel,
    String? preferredReminderTime,
    String? selfCareStyle,
    String? trustedContactName,
    String? eatingHabit,
    String? meditationExperience,
    String? sleepQuality,
    String? happinessLevel,
  }) {
    return WellnessProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      goals: goals ?? this.goals,
      causes: causes ?? this.causes,
      stressFrequency: stressFrequency ?? this.stressFrequency,
      supportLevel: supportLevel ?? this.supportLevel,
      preferredReminderTime:
          preferredReminderTime ?? this.preferredReminderTime,
      selfCareStyle: selfCareStyle ?? this.selfCareStyle,
      trustedContactName: trustedContactName ?? this.trustedContactName,
      eatingHabit: eatingHabit ?? this.eatingHabit,
      meditationExperience: meditationExperience ?? this.meditationExperience,
      sleepQuality: sleepQuality ?? this.sleepQuality,
      happinessLevel: happinessLevel ?? this.happinessLevel,
    );
  }

  Map<String, Object> toJson() {
    return {
      'name': name,
      'gender': gender,
      'age': age,
      'goals': goals,
      'causes': causes,
      'stressFrequency': stressFrequency,
      'supportLevel': supportLevel,
      'preferredReminderTime': preferredReminderTime,
      'selfCareStyle': selfCareStyle,
      'trustedContactName': trustedContactName,
      'eatingHabit': eatingHabit,
      'meditationExperience': meditationExperience,
      'sleepQuality': sleepQuality,
      'happinessLevel': happinessLevel,
    };
  }

  factory WellnessProfile.fromJson(Map<String, dynamic> json) {
    return WellnessProfile(
      name: json['name']?.toString() ?? 'Student User',
      gender: json['gender']?.toString() ?? 'Prefer not to say',
      age: (json['age'] as num?)?.toInt() ?? 18,
      goals: (json['goals'] as List<dynamic>? ?? const [])
          .map((goal) => goal.toString())
          .toList(),
      causes: (json['causes'] as List<dynamic>? ?? const [])
          .map((cause) => cause.toString())
          .toList(),
      stressFrequency: json['stressFrequency']?.toString() ?? 'Occasionally',
      supportLevel:
          json['supportLevel']?.toString() ??
          'I can manage with occasional support',
      preferredReminderTime:
          json['preferredReminderTime']?.toString() ?? '8:00 PM',
      selfCareStyle:
          json['selfCareStyle']?.toString() ?? 'Short guided activities',
      trustedContactName: json['trustedContactName']?.toString() ?? '',
      eatingHabit: json['eatingHabit']?.toString() ?? 'Sometimes',
      meditationExperience:
          json['meditationExperience']?.toString() ??
          'No, I have never tried meditation',
      sleepQuality: json['sleepQuality']?.toString() ?? 'Average',
      happinessLevel: json['happinessLevel']?.toString() ?? 'Neutral',
    );
  }
}
