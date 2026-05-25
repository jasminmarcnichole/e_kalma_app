class SubscriptionAccess {
  static const freePlan = 'Free';
  static const studentPlusPlan = 'Student Plus';
  static const campusCarePlan = 'Campus Care';
  static const trialLength = Duration(days: 14);

  final String regularPlan;
  final bool trialUsed;
  final DateTime? trialStartedAt;
  final DateTime? trialEndsAt;
  final DateTime now;

  const SubscriptionAccess({
    required this.regularPlan,
    required this.trialUsed,
    required this.trialStartedAt,
    required this.trialEndsAt,
    required this.now,
  });

  factory SubscriptionAccess.free({DateTime? now}) {
    return SubscriptionAccess(
      regularPlan: freePlan,
      trialUsed: false,
      trialStartedAt: null,
      trialEndsAt: null,
      now: now ?? DateTime.now(),
    );
  }

  bool get isTrialActive => trialEndsAt != null && trialEndsAt!.isAfter(now);

  bool get isTrialExpired => trialUsed && trialEndsAt != null && !isTrialActive;

  String get effectivePlan => isTrialActive ? studentPlusPlan : regularPlan;

  String get displayPlan =>
      isTrialActive ? '$studentPlusPlan Trial' : effectivePlan;

  bool get canAccessCounselors => effectivePlan != freePlan;

  int get trialDaysRemaining {
    if (!isTrialActive || trialEndsAt == null) return 0;
    final remaining = trialEndsAt!.difference(now);
    final days = (remaining.inHours / 24).ceil();
    return days.clamp(1, trialLength.inDays);
  }

  String get trialStatusText {
    if (isTrialActive) {
      return '$trialDaysRemaining day${trialDaysRemaining == 1 ? '' : 's'} remaining';
    }
    if (isTrialExpired) return 'Trial ended';
    return trialUsed ? 'Trial used' : 'Trial available';
  }

  DateTime? get fallbackDate => trialEndsAt;

  static String normalizePlan(String plan) {
    return switch (plan.trim()) {
      freePlan => freePlan,
      studentPlusPlan => studentPlusPlan,
      campusCarePlan => campusCarePlan,
      _ => freePlan,
    };
  }
}
