import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_kalma_app/models/subscription_access.dart';
import 'package:e_kalma_app/services/local_app_storage.dart';

void main() {
  test(
    'Student Plus trial unlocks access for 14 days then returns to Free',
    () async {
      SharedPreferences.setMockInitialValues({});

      final startedAt = DateTime(2026, 1, 1, 9);
      final trial = await LocalAppStorage.startStudentPlusTrial(now: startedAt);

      expect(trial.isTrialActive, isTrue);
      expect(trial.effectivePlan, SubscriptionAccess.studentPlusPlan);
      expect(trial.canAccessCounselors, isTrue);
      expect(trial.trialDaysRemaining, 14);

      final expired = await LocalAppStorage.loadSubscriptionAccess(
        now: startedAt.add(const Duration(days: 15)),
      );

      expect(expired.isTrialExpired, isTrue);
      expect(expired.effectivePlan, SubscriptionAccess.freePlan);
      expect(expired.canAccessCounselors, isFalse);
    },
  );

  test('paid plan remains active after trial expiry', () async {
    SharedPreferences.setMockInitialValues({});

    final startedAt = DateTime(2026, 1, 1, 9);
    await LocalAppStorage.startStudentPlusTrial(now: startedAt);
    await LocalAppStorage.saveSubscriptionPlan(
      SubscriptionAccess.studentPlusPlan,
    );

    final access = await LocalAppStorage.loadSubscriptionAccess(
      now: startedAt.add(const Duration(days: 20)),
    );

    expect(access.isTrialExpired, isTrue);
    expect(access.effectivePlan, SubscriptionAccess.studentPlusPlan);
    expect(access.canAccessCounselors, isTrue);
  });
}
