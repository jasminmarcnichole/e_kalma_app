import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorage {
  static const hasSeenOnboardingKey = 'has_seen_onboarding';

  const OnboardingStorage._();

  static Future<bool> hasSeenOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(hasSeenOnboardingKey) ?? false;
  }

  static Future<void> markOnboardingSeen() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(hasSeenOnboardingKey, true);
  }
}
