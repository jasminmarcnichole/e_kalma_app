class SafetyPlan {
  final String warningSigns;
  final String copingSteps;
  final String trustedPeople;
  final String safePlaces;
  final String emergencyNumbers;

  const SafetyPlan({
    this.warningSigns = '',
    this.copingSteps = '',
    this.trustedPeople = '',
    this.safePlaces = '',
    this.emergencyNumbers = '',
  });

  Map<String, Object> toJson() {
    return {
      'warningSigns': warningSigns,
      'copingSteps': copingSteps,
      'trustedPeople': trustedPeople,
      'safePlaces': safePlaces,
      'emergencyNumbers': emergencyNumbers,
    };
  }

  factory SafetyPlan.fromJson(Map<String, dynamic> json) {
    return SafetyPlan(
      warningSigns: json['warningSigns']?.toString() ?? '',
      copingSteps: json['copingSteps']?.toString() ?? '',
      trustedPeople: json['trustedPeople']?.toString() ?? '',
      safePlaces: json['safePlaces']?.toString() ?? '',
      emergencyNumbers: json['emergencyNumbers']?.toString() ?? '',
    );
  }
}
