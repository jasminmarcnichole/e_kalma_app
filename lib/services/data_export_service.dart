import 'dart:convert';

import '../models/app_settings.dart';
import '../models/assessment_record.dart';
import '../models/community_post.dart';
import '../models/consent_settings.dart';
import '../models/counselor_booking.dart';
import '../models/crisis_contact.dart';
import '../models/favorite_item.dart';
import '../models/journal_entry.dart';
import '../models/mood_entry.dart';
import '../models/payment_method.dart';
import '../models/reminder_config.dart';
import '../models/reward_redemption.dart';
import '../models/safety_plan.dart';
import '../models/wellness_profile.dart';
import '../models/wellness_goal.dart';
import '../models/wellness_plan.dart';
import 'local_app_storage.dart';

class DataExportService {
  const DataExportService._();

  static Future<String> buildExportText({
    required List<MoodEntry> moodHistory,
    WellnessProfile? wellnessProfile,
  }) async {
    final journals = await LocalAppStorage.loadJournalEntries();
    final reminders = await LocalAppStorage.loadReminders() ?? [];
    final safetyPlan = await LocalAppStorage.loadSafetyPlan();
    final assessments = await LocalAppStorage.loadAssessmentRecords();
    final selfCareStats = await LocalAppStorage.loadSelfCareStats();
    final selfCareDates = await LocalAppStorage.loadSelfCareCompletionDates();
    final programProgress = await LocalAppStorage.loadGuidedProgramProgress();
    final goals = await LocalAppStorage.loadWellnessGoals();
    final bookings = await LocalAppStorage.loadCounselorBookings();
    final favorites = await LocalAppStorage.loadFavorites();
    final crisisContacts = await LocalAppStorage.loadCrisisContacts();
    final rewardRedemptions = await LocalAppStorage.loadRewardRedemptions();
    final wellnessPlan = await LocalAppStorage.loadWellnessPlan();
    final paymentMethods = await LocalAppStorage.loadPaymentMethods();
    final subscriptionPlan = await LocalAppStorage.loadSubscriptionPlan();
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess();
    final linkedAccounts = await LocalAppStorage.loadLinkedAccounts();
    final consentSettings = await LocalAppStorage.loadConsentSettings();
    final communityPosts = await LocalAppStorage.loadCommunityPosts();
    final settings = await LocalAppStorage.loadSettings();
    final coins = await LocalAppStorage.loadCalmCoins();

    final lines = <String>[
      'E-Kalma Local Data Export',
      'Generated: ${DateTime.now().toIso8601String()}',
      '',
      'Profile',
      'Name: ${wellnessProfile?.name ?? 'Not set'}',
      'Goals: ${wellnessProfile?.goals.join(', ') ?? 'None'}',
      'Stress frequency: ${wellnessProfile?.stressFrequency ?? 'Not set'}',
      'Support preference: ${wellnessProfile?.supportLevel ?? 'Not set'}',
      'Preferred reminder: ${wellnessProfile?.preferredReminderTime ?? 'Not set'}',
      'Calm coins: ${coins ?? 'Not saved'}',
      '',
      'Mood History (${moodHistory.length})',
      ...moodHistory.map(
        (entry) =>
            '${entry.date.toIso8601String()}, ${entry.mood}, score ${entry.score}, tags: ${entry.tags.join('|')}, note: ${entry.note}',
      ),
      '',
      'Journal Entries (${journals.length})',
      ...journals.map(
        (entry) =>
            '${entry.createdAt.toIso8601String()}, mood: ${entry.mood ?? 'None'}, tags: ${entry.tags.join('|')}, prompt: ${entry.prompt}, text: ${entry.text}',
      ),
      '',
      'Reminders (${reminders.length})',
      ...reminders.map(
        (reminder) =>
            '${reminder.title}, ${reminder.frequency}, ${reminder.time.hour.toString().padLeft(2, '0')}:${reminder.time.minute.toString().padLeft(2, '0')}, enabled: ${reminder.enabled}',
      ),
      '',
      'Safety Plan',
      'Warning signs: ${safetyPlan.warningSigns}',
      'Coping steps: ${safetyPlan.copingSteps}',
      'Trusted people: ${safetyPlan.trustedPeople}',
      'Safe places: ${safetyPlan.safePlaces}',
      'Emergency numbers: ${safetyPlan.emergencyNumbers}',
      '',
      'Assessment Results (${assessments.length})',
      ...assessments.map(
        (record) =>
            '${record.takenAt.toIso8601String()}, ${record.title}, ${record.resultTitle}, ${record.scorePercent}%, recommendations: ${record.recommendations.join('|')}',
      ),
      '',
      'Self-Care Stats',
      ...selfCareStats.entries.map(
        (entry) =>
            '${entry.key}, completed: ${entry.value['completed'] ?? 0}, helpful: ${entry.value['helpful'] ?? 0}',
      ),
      'Self-care active days: ${selfCareDates.length}',
      '',
      'Guided Program Progress',
      ...programProgress.entries.map(
        (entry) => '${entry.key}: completed steps ${entry.value.join(',')}',
      ),
      '',
      'Wellness Goals (${goals.length})',
      ...goals.map(
        (goal) =>
            '${goal.title}, ${goal.category}, target ${goal.targetPerWeek}/week, completed dates: ${goal.completedDates.map((date) => date.toIso8601String()).join('|')}',
      ),
      '',
      'Counselor Bookings (${bookings.length})',
      ...bookings.map(
        (booking) =>
            '${booking.createdAt.toIso8601String()}, ${booking.counselorName}, ${booking.timeSlot}, ${booking.status}, concern: ${booking.concern}',
      ),
      '',
      'Favorites (${favorites.length})',
      ...favorites.map(
        (favorite) =>
            '${favorite.createdAt.toIso8601String()}, ${favorite.type}, ${favorite.title}, ${favorite.subtitle}',
      ),
      '',
      'Crisis Contacts (${crisisContacts.length})',
      ...crisisContacts.map(
        (contact) =>
            '${contact.name}, ${contact.relationship}, ${contact.phone}, note: ${contact.note}',
      ),
      '',
      'Reward Redemptions (${rewardRedemptions.length})',
      ...rewardRedemptions.map(
        (reward) =>
            '${reward.redeemedAt.toIso8601String()}, ${reward.title}, ${reward.category}, ${reward.cost} coins, code: ${reward.code}',
      ),
      '',
      'Wellness Plan',
      'Focus: ${wellnessPlan.weeklyFocus}',
      'Mood check-in days: ${wellnessPlan.checkInDays.join(',')}',
      'Journal days: ${wellnessPlan.journalDays.join(',')}',
      'Self-care: ${wellnessPlan.selfCareActivities.join(', ')}',
      'Support action: ${wellnessPlan.supportAction}',
      '',
      'Profile Account',
      'Subscription plan: $subscriptionPlan',
      'Effective plan: ${subscriptionAccess.displayPlan}',
      'Student Plus trial: ${subscriptionAccess.trialStatusText}',
      'Payment methods: ${paymentMethods.length}',
      ...paymentMethods.map(
        (method) =>
            '${method.type}, ${method.label}, ending ${method.last4}, default: ${method.isDefault}',
      ),
      'Linked accounts: ${linkedAccounts.entries.where((entry) => entry.value).map((entry) => entry.key).join(', ')}',
      'Terms accepted: ${consentSettings.termsAccepted}',
      'Privacy accepted: ${consentSettings.privacyAccepted}',
      'Safety notice accepted: ${consentSettings.safetyNoticeAccepted}',
      '',
      'Community Posts (${communityPosts.length})',
      ...communityPosts.map(
        (post) =>
            '${post.time.toIso8601String()}, ${post.mood}, support ${post.supportCount}, me too ${post.meTooCount}, text: ${post.message}',
      ),
      '',
      'Settings',
      'Reduced motion: ${settings.reducedMotion}',
      'Larger text: ${settings.largerText}',
      'Privacy mode: ${settings.privacyMode}',
      'Daily encouragement: ${settings.dailyEncouragement}',
    ];

    return lines.join('\n');
  }

  static Future<String> buildExportJson({
    required List<MoodEntry> moodHistory,
    WellnessProfile? wellnessProfile,
  }) async {
    final journals = await LocalAppStorage.loadJournalEntries();
    final reminders = await LocalAppStorage.loadReminders() ?? [];
    final safetyPlan = await LocalAppStorage.loadSafetyPlan();
    final assessments = await LocalAppStorage.loadAssessmentRecords();
    final selfCareStats = await LocalAppStorage.loadSelfCareStats();
    final selfCareDates = await LocalAppStorage.loadSelfCareCompletionDates();
    final programProgress = await LocalAppStorage.loadGuidedProgramProgress();
    final goals = await LocalAppStorage.loadWellnessGoals();
    final bookings = await LocalAppStorage.loadCounselorBookings();
    final favorites = await LocalAppStorage.loadFavorites();
    final crisisContacts = await LocalAppStorage.loadCrisisContacts();
    final rewardRedemptions = await LocalAppStorage.loadRewardRedemptions();
    final wellnessPlan = await LocalAppStorage.loadWellnessPlan();
    final caseStatuses = await LocalAppStorage.loadCounselorCaseStatuses();
    final paymentMethods = await LocalAppStorage.loadPaymentMethods();
    final subscriptionPlan = await LocalAppStorage.loadSubscriptionPlan();
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess();
    final linkedAccounts = await LocalAppStorage.loadLinkedAccounts();
    final consentSettings = await LocalAppStorage.loadConsentSettings();
    final communityPosts = await LocalAppStorage.loadCommunityPosts();
    final settings = await LocalAppStorage.loadSettings();
    final coins = await LocalAppStorage.loadCalmCoins();
    final selectedMood = await LocalAppStorage.loadSelectedMood();

    final data = <String, Object?>{
      'exportVersion': 3,
      'generatedAt': DateTime.now().toIso8601String(),
      'profile': wellnessProfile?.toJson(),
      'calmCoins': coins,
      'selectedMood': selectedMood,
      'moodHistory': moodHistory.map((entry) => entry.toJson()).toList(),
      'journalEntries': journals.map((entry) => entry.toJson()).toList(),
      'reminders': reminders.map((reminder) => reminder.toJson()).toList(),
      'safetyPlan': safetyPlan.toJson(),
      'assessmentRecords': assessments
          .map((record) => record.toJson())
          .toList(),
      'selfCareStats': selfCareStats,
      'selfCareDates': selfCareDates
          .map((date) => date.toIso8601String())
          .toList(),
      'guidedProgramProgress': programProgress,
      'wellnessGoals': goals.map((goal) => goal.toJson()).toList(),
      'counselorBookings': bookings.map((booking) => booking.toJson()).toList(),
      'favorites': favorites.map((favorite) => favorite.toJson()).toList(),
      'crisisContacts': crisisContacts
          .map((contact) => contact.toJson())
          .toList(),
      'rewardRedemptions': rewardRedemptions
          .map((reward) => reward.toJson())
          .toList(),
      'wellnessPlan': wellnessPlan.toJson(),
      'counselorCaseStatuses': caseStatuses,
      'paymentMethods': paymentMethods.map((item) => item.toJson()).toList(),
      'subscriptionPlan': subscriptionPlan,
      'subscriptionTrial': {
        'used': subscriptionAccess.trialUsed,
        'startedAt': subscriptionAccess.trialStartedAt?.toIso8601String(),
        'endsAt': subscriptionAccess.trialEndsAt?.toIso8601String(),
      },
      'linkedAccounts': linkedAccounts,
      'consentSettings': consentSettings.toJson(),
      'communityPosts': communityPosts.map((post) => post.toJson()).toList(),
      'settings': settings.toJson(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  static Future<void> importFromJson(String rawJson) async {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

    final profileJson = decoded['profile'];
    if (profileJson is Map<String, dynamic>) {
      await LocalAppStorage.saveWellnessProfile(
        WellnessProfile.fromJson(profileJson),
      );
    }

    final calmCoins = (decoded['calmCoins'] as num?)?.toInt();
    if (calmCoins != null) {
      await LocalAppStorage.saveCalmCoins(calmCoins);
    }

    final selectedMood = decoded['selectedMood']?.toString();
    if (selectedMood != null && selectedMood.isNotEmpty) {
      await LocalAppStorage.saveSelectedMood(selectedMood);
    }

    await LocalAppStorage.saveMoodHistory(
      _listOfMaps(decoded['moodHistory']).map(MoodEntry.fromJson).toList(),
    );
    await LocalAppStorage.saveJournalEntries(
      _listOfMaps(
        decoded['journalEntries'],
      ).map(JournalEntry.fromJson).toList(),
    );
    await LocalAppStorage.saveReminders(
      _listOfMaps(decoded['reminders']).map(ReminderConfig.fromJson).toList(),
    );

    final safetyJson = decoded['safetyPlan'];
    if (safetyJson is Map<String, dynamic>) {
      await LocalAppStorage.saveSafetyPlan(SafetyPlan.fromJson(safetyJson));
    }

    await LocalAppStorage.saveAssessmentRecords(
      _listOfMaps(
        decoded['assessmentRecords'],
      ).map(AssessmentRecord.fromJson).toList(),
    );
    await LocalAppStorage.saveSelfCareStats(
      _selfCareStatsFrom(decoded['selfCareStats']),
    );
    await LocalAppStorage.saveSelfCareCompletionDates(
      (decoded['selfCareDates'] as List<dynamic>? ?? const [])
          .map((date) => DateTime.tryParse(date.toString()))
          .whereType<DateTime>()
          .toList(),
    );
    await LocalAppStorage.saveGuidedProgramProgress(
      _programProgressFrom(decoded['guidedProgramProgress']),
    );
    await LocalAppStorage.saveWellnessGoals(
      _listOfMaps(decoded['wellnessGoals']).map(WellnessGoal.fromJson).toList(),
    );
    await LocalAppStorage.saveCounselorBookings(
      _listOfMaps(
        decoded['counselorBookings'],
      ).map(CounselorBooking.fromJson).toList(),
    );
    await LocalAppStorage.saveFavorites(
      _listOfMaps(decoded['favorites']).map(FavoriteItem.fromJson).toList(),
    );
    await LocalAppStorage.saveCrisisContacts(
      _listOfMaps(
        decoded['crisisContacts'],
      ).map(CrisisContact.fromJson).toList(),
    );
    await LocalAppStorage.saveRewardRedemptions(
      _listOfMaps(
        decoded['rewardRedemptions'],
      ).map(RewardRedemption.fromJson).toList(),
    );

    final planJson = decoded['wellnessPlan'];
    if (planJson is Map<String, dynamic>) {
      await LocalAppStorage.saveWellnessPlan(WellnessPlan.fromJson(planJson));
    }

    await LocalAppStorage.saveCounselorCaseStatuses(
      _stringMapFrom(decoded['counselorCaseStatuses']),
    );
    await LocalAppStorage.savePaymentMethods(
      _listOfMaps(
        decoded['paymentMethods'],
      ).map(PaymentMethod.fromJson).toList(),
    );

    final subscriptionPlan = decoded['subscriptionPlan']?.toString();
    if (subscriptionPlan != null && subscriptionPlan.isNotEmpty) {
      await LocalAppStorage.saveSubscriptionPlan(subscriptionPlan);
    }

    final trialJson = decoded['subscriptionTrial'];
    if (trialJson is Map<String, dynamic>) {
      await LocalAppStorage.saveSubscriptionTrial(
        used: trialJson['used'] == true,
        startedAt: DateTime.tryParse(trialJson['startedAt']?.toString() ?? ''),
        endsAt: DateTime.tryParse(trialJson['endsAt']?.toString() ?? ''),
      );
    }

    await LocalAppStorage.saveLinkedAccounts(
      _boolMapFrom(decoded['linkedAccounts']),
    );

    final consentJson = decoded['consentSettings'];
    if (consentJson is Map<String, dynamic>) {
      await LocalAppStorage.saveConsentSettings(
        ConsentSettings.fromJson(consentJson),
      );
    }

    final settingsJson = decoded['settings'];
    if (settingsJson is Map<String, dynamic>) {
      await LocalAppStorage.saveSettings(AppSettings.fromJson(settingsJson));
    }

    await LocalAppStorage.saveCommunityPosts(
      _listOfMaps(
        decoded['communityPosts'],
      ).map(CommunityPost.fromJson).toList(),
    );
  }
}

List<Map<String, dynamic>> _listOfMaps(Object? value) {
  if (value is! List<dynamic>) return [];
  return value.whereType<Map<String, dynamic>>().toList();
}

Map<String, Map<String, int>> _selfCareStatsFrom(Object? value) {
  if (value is! Map<String, dynamic>) return {};
  return value.map((key, innerValue) {
    final item = innerValue is Map<String, dynamic> ? innerValue : {};
    return MapEntry(
      key,
      item.map(
        (innerKey, count) => MapEntry(innerKey, (count as num?)?.toInt() ?? 0),
      ),
    );
  });
}

Map<String, List<int>> _programProgressFrom(Object? value) {
  if (value is! Map<String, dynamic>) return {};
  return value.map((key, steps) {
    return MapEntry(
      key,
      (steps as List<dynamic>? ?? const [])
          .map((step) => (step as num?)?.toInt())
          .whereType<int>()
          .toList(),
    );
  });
}

Map<String, String> _stringMapFrom(Object? value) {
  if (value is! Map<String, dynamic>) return {};
  return value.map((key, status) => MapEntry(key, status.toString()));
}

Map<String, bool> _boolMapFrom(Object? value) {
  if (value is! Map<String, dynamic>) return {};
  return value.map((key, status) => MapEntry(key, status == true));
}
