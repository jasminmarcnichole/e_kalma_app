class ConsentSettings {
  final bool termsAccepted;
  final bool privacyAccepted;
  final bool safetyNoticeAccepted;
  final bool analyticsEnabled;
  final bool diagnosticsEnabled;
  final DateTime updatedAt;

  const ConsentSettings({
    this.termsAccepted = false,
    this.privacyAccepted = false,
    this.safetyNoticeAccepted = false,
    this.analyticsEnabled = false,
    this.diagnosticsEnabled = true,
    required this.updatedAt,
  });

  ConsentSettings copyWith({
    bool? termsAccepted,
    bool? privacyAccepted,
    bool? safetyNoticeAccepted,
    bool? analyticsEnabled,
    bool? diagnosticsEnabled,
    DateTime? updatedAt,
  }) {
    return ConsentSettings(
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyAccepted: privacyAccepted ?? this.privacyAccepted,
      safetyNoticeAccepted: safetyNoticeAccepted ?? this.safetyNoticeAccepted,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      diagnosticsEnabled: diagnosticsEnabled ?? this.diagnosticsEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get readyForProductionConsent {
    return termsAccepted && privacyAccepted && safetyNoticeAccepted;
  }

  Map<String, Object> toJson() {
    return {
      'termsAccepted': termsAccepted,
      'privacyAccepted': privacyAccepted,
      'safetyNoticeAccepted': safetyNoticeAccepted,
      'analyticsEnabled': analyticsEnabled,
      'diagnosticsEnabled': diagnosticsEnabled,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ConsentSettings.fromJson(Map<String, dynamic> json) {
    return ConsentSettings(
      termsAccepted: json['termsAccepted'] == true,
      privacyAccepted: json['privacyAccepted'] == true,
      safetyNoticeAccepted: json['safetyNoticeAccepted'] == true,
      analyticsEnabled: json['analyticsEnabled'] == true,
      diagnosticsEnabled: json['diagnosticsEnabled'] != false,
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static ConsentSettings initial() {
    return ConsentSettings(updatedAt: DateTime.now());
  }
}
