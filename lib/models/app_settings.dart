class AppSettings {
  final bool reducedMotion;
  final bool largerText;
  final bool privacyMode;
  final bool dailyEncouragement;

  const AppSettings({
    this.reducedMotion = false,
    this.largerText = false,
    this.privacyMode = false,
    this.dailyEncouragement = true,
  });

  AppSettings copyWith({
    bool? reducedMotion,
    bool? largerText,
    bool? privacyMode,
    bool? dailyEncouragement,
  }) {
    return AppSettings(
      reducedMotion: reducedMotion ?? this.reducedMotion,
      largerText: largerText ?? this.largerText,
      privacyMode: privacyMode ?? this.privacyMode,
      dailyEncouragement: dailyEncouragement ?? this.dailyEncouragement,
    );
  }

  Map<String, Object> toJson() {
    return {
      'reducedMotion': reducedMotion,
      'largerText': largerText,
      'privacyMode': privacyMode,
      'dailyEncouragement': dailyEncouragement,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      reducedMotion: json['reducedMotion'] == true,
      largerText: json['largerText'] == true,
      privacyMode: json['privacyMode'] == true,
      dailyEncouragement: json['dailyEncouragement'] != false,
    );
  }
}
