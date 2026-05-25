import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/assessment_record.dart';
import '../models/community_post.dart';
import '../models/consent_settings.dart';
import '../models/counselor_booking.dart';
import '../models/crisis_contact.dart';
import '../models/diagnostic_log_entry.dart';
import '../models/favorite_item.dart';
import '../models/journal_entry.dart';
import '../models/mood_entry.dart';
import '../models/payment_method.dart';
import '../models/reminder_config.dart';
import '../models/reward_redemption.dart';
import '../models/safety_plan.dart';
import '../models/subscription_access.dart';
import '../models/wellness_profile.dart';
import '../models/wellness_goal.dart';
import '../models/wellness_plan.dart';

class LocalAppStorage {
  static const _calmCoinsKey = 'local_calm_coins';
  static const _selectedMoodKey = 'local_selected_mood';
  static const _moodHistoryKey = 'local_mood_history';
  static const _journalEntriesKey = 'local_journal_entries';
  static const _remindersKey = 'local_reminders';
  static const _safetyPlanKey = 'local_safety_plan';
  static const _settingsKey = 'local_app_settings';
  static const _selfCareStatsKey = 'local_self_care_stats';
  static const _wellnessProfileKey = 'local_wellness_profile';
  static const _privacyPinKey = 'local_privacy_pin';
  static const _assessmentRecordsKey = 'local_assessment_records';
  static const _selfCareDatesKey = 'local_self_care_dates';
  static const _guidedProgramProgressKey = 'local_guided_program_progress';
  static const _wellnessGoalsKey = 'local_wellness_goals';
  static const _counselorBookingsKey = 'local_counselor_bookings';
  static const _favoritesKey = 'local_favorite_items';
  static const _crisisContactsKey = 'local_crisis_contacts';
  static const _rewardRedemptionsKey = 'local_reward_redemptions';
  static const _wellnessPlanKey = 'local_wellness_plan';
  static const _counselorCaseStatusesKey = 'local_counselor_case_statuses';
  static const _appWalkthroughSeenKey = 'local_app_walkthrough_seen';
  static const _paymentMethodsKey = 'local_payment_methods';
  static const _subscriptionPlanKey = 'local_subscription_plan';
  static const _subscriptionTrialStartedAtKey =
      'local_subscription_trial_started_at';
  static const _subscriptionTrialEndsAtKey = 'local_subscription_trial_ends_at';
  static const _subscriptionTrialUsedKey = 'local_subscription_trial_used';
  static const _linkedAccountsKey = 'local_linked_accounts';
  static const _consentSettingsKey = 'local_consent_settings';
  static const _diagnosticLogsKey = 'local_diagnostic_logs';
  static const _communityPostsKey = 'local_community_posts';

  const LocalAppStorage._();

  static Future<int?> loadCalmCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_calmCoinsKey);
  }

  static Future<void> saveCalmCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_calmCoinsKey, coins);
  }

  static Future<String?> loadSelectedMood() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedMoodKey);
  }

  static Future<void> saveSelectedMood(String mood) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedMoodKey, mood);
  }

  static Future<List<MoodEntry>?> loadMoodHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_moodHistoryKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => MoodEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveMoodHistory(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _moodHistoryKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }

  static Future<List<JournalEntry>> loadJournalEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_journalEntriesKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => JournalEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveJournalEntries(List<JournalEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _journalEntriesKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }

  static Future<List<ReminderConfig>?> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_remindersKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => ReminderConfig.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveReminders(List<ReminderConfig> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _remindersKey,
      jsonEncode(reminders.map((reminder) => reminder.toJson()).toList()),
    );
  }

  static Future<SafetyPlan> loadSafetyPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_safetyPlanKey);
    if (raw == null) return const SafetyPlan();
    return SafetyPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveSafetyPlan(SafetyPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_safetyPlanKey, jsonEncode(plan.toJson()));
  }

  static Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  static Future<WellnessProfile?> loadWellnessProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_wellnessProfileKey);
    if (raw == null) return null;
    return WellnessProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveWellnessProfile(WellnessProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_wellnessProfileKey, jsonEncode(profile.toJson()));
  }

  static Future<bool> hasPrivacyPin() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString(_privacyPinKey);
    return pin != null && pin.isNotEmpty;
  }

  static Future<void> savePrivacyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_privacyPinKey, pin);
  }

  static Future<bool> verifyPrivacyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_privacyPinKey) == pin;
  }

  static Future<void> clearPrivacyPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_privacyPinKey);
  }

  static Future<List<AssessmentRecord>> loadAssessmentRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_assessmentRecordsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => AssessmentRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveAssessmentRecord(AssessmentRecord record) async {
    final records = await loadAssessmentRecords();
    records.insert(0, record);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _assessmentRecordsKey,
      jsonEncode(records.take(20).map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> saveAssessmentRecords(
    List<AssessmentRecord> records,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _assessmentRecordsKey,
      jsonEncode(records.map((item) => item.toJson()).toList()),
    );
  }

  static Future<Map<String, Map<String, int>>> loadSelfCareStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_selfCareStatsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) {
      final item = value as Map<String, dynamic>;
      return MapEntry(
        key,
        item.map((innerKey, innerValue) {
          return MapEntry(innerKey, (innerValue as num?)?.toInt() ?? 0);
        }),
      );
    });
  }

  static Future<void> saveSelfCareStats(
    Map<String, Map<String, int>> stats,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selfCareStatsKey, jsonEncode(stats));
  }

  static Future<void> recordSelfCareCompletion(
    String title, {
    required bool helpful,
  }) async {
    final stats = await loadSelfCareStats();
    final item = stats[title] ?? {'completed': 0, 'helpful': 0};
    item['completed'] = (item['completed'] ?? 0) + 1;
    if (helpful) item['helpful'] = (item['helpful'] ?? 0) + 1;
    stats[title] = item;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selfCareStatsKey, jsonEncode(stats));

    final dates = prefs.getStringList(_selfCareDatesKey) ?? [];
    final today = DateTime.now();
    final todayText = DateTime(
      today.year,
      today.month,
      today.day,
    ).toIso8601String();
    if (!dates.contains(todayText)) {
      dates.add(todayText);
      await prefs.setStringList(_selfCareDatesKey, dates);
    }
  }

  static Future<List<DateTime>> loadSelfCareCompletionDates() async {
    final prefs = await SharedPreferences.getInstance();
    final dates = prefs.getStringList(_selfCareDatesKey) ?? [];
    return dates
        .map((date) => DateTime.tryParse(date))
        .whereType<DateTime>()
        .toList();
  }

  static Future<void> saveSelfCareCompletionDates(List<DateTime> dates) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _selfCareDatesKey,
      dates.map((date) => date.toIso8601String()).toList(),
    );
  }

  static Future<Map<String, List<int>>> loadGuidedProgramProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_guidedProgramProgressKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) {
      final steps = (value as List<dynamic>)
          .map((item) => (item as num).toInt())
          .toList();
      return MapEntry(key, steps);
    });
  }

  static Future<void> saveGuidedProgramProgress(
    Map<String, List<int>> progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_guidedProgramProgressKey, jsonEncode(progress));
  }

  static Future<List<WellnessGoal>> loadWellnessGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_wellnessGoalsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => WellnessGoal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveWellnessGoals(List<WellnessGoal> goals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _wellnessGoalsKey,
      jsonEncode(goals.map((goal) => goal.toJson()).toList()),
    );
  }

  static Future<List<CounselorBooking>> loadCounselorBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_counselorBookingsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => CounselorBooking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveCounselorBooking(CounselorBooking booking) async {
    final bookings = await loadCounselorBookings();
    bookings.insert(0, booking);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _counselorBookingsKey,
      jsonEncode(bookings.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> saveCounselorBookings(
    List<CounselorBooking> bookings,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _counselorBookingsKey,
      jsonEncode(bookings.map((item) => item.toJson()).toList()),
    );
  }

  static Future<List<FavoriteItem>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_favoritesKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => FavoriteItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveFavorites(List<FavoriteItem> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _favoritesKey,
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
  }

  static Future<bool> isFavorite(String type, String id) async {
    final favorites = await loadFavorites();
    final key = '$type:$id';
    return favorites.any((item) => item.key == key);
  }

  static Future<bool> toggleFavorite(FavoriteItem favorite) async {
    final favorites = await loadFavorites();
    final index = favorites.indexWhere((item) => item.key == favorite.key);
    final willSave = index < 0;
    if (willSave) {
      favorites.insert(0, favorite);
    } else {
      favorites.removeAt(index);
    }
    await saveFavorites(favorites);
    return willSave;
  }

  static Future<List<CrisisContact>> loadCrisisContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_crisisContactsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => CrisisContact.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveCrisisContacts(List<CrisisContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _crisisContactsKey,
      jsonEncode(contacts.map((contact) => contact.toJson()).toList()),
    );
  }

  static Future<List<RewardRedemption>> loadRewardRedemptions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_rewardRedemptionsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => RewardRedemption.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveRewardRedemption(RewardRedemption redemption) async {
    final redemptions = await loadRewardRedemptions();
    redemptions.insert(0, redemption);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _rewardRedemptionsKey,
      jsonEncode(redemptions.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> saveRewardRedemptions(
    List<RewardRedemption> redemptions,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _rewardRedemptionsKey,
      jsonEncode(redemptions.map((item) => item.toJson()).toList()),
    );
  }

  static Future<WellnessPlan> loadWellnessPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_wellnessPlanKey);
    if (raw == null) return WellnessPlan.initial();
    return WellnessPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveWellnessPlan(WellnessPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_wellnessPlanKey, jsonEncode(plan.toJson()));
  }

  static Future<Map<String, String>> loadCounselorCaseStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_counselorCaseStatusesKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  static Future<void> saveCounselorCaseStatuses(
    Map<String, String> statuses,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_counselorCaseStatusesKey, jsonEncode(statuses));
  }

  static Future<bool> hasSeenAppWalkthrough() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_appWalkthroughSeenKey) ?? false;
  }

  static Future<void> markAppWalkthroughSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_appWalkthroughSeenKey, true);
  }

  static Future<List<PaymentMethod>> loadPaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_paymentMethodsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => PaymentMethod.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> savePaymentMethods(
    List<PaymentMethod> paymentMethods,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _paymentMethodsKey,
      jsonEncode(paymentMethods.map((item) => item.toJson()).toList()),
    );
  }

  static Future<String> loadSubscriptionPlan() async {
    final prefs = await SharedPreferences.getInstance();
    return SubscriptionAccess.normalizePlan(
      prefs.getString(_subscriptionPlanKey) ?? SubscriptionAccess.freePlan,
    );
  }

  static Future<void> saveSubscriptionPlan(String plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _subscriptionPlanKey,
      SubscriptionAccess.normalizePlan(plan),
    );
  }

  static Future<SubscriptionAccess> loadSubscriptionAccess({
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = now ?? DateTime.now();
    final plan = SubscriptionAccess.normalizePlan(
      prefs.getString(_subscriptionPlanKey) ?? SubscriptionAccess.freePlan,
    );
    final startedAt = DateTime.tryParse(
      prefs.getString(_subscriptionTrialStartedAtKey) ?? '',
    );
    final endsAt = DateTime.tryParse(
      prefs.getString(_subscriptionTrialEndsAtKey) ?? '',
    );
    final used = prefs.getBool(_subscriptionTrialUsedKey) ?? startedAt != null;

    return SubscriptionAccess(
      regularPlan: plan,
      trialUsed: used,
      trialStartedAt: startedAt,
      trialEndsAt: endsAt,
      now: currentTime,
    );
  }

  static Future<SubscriptionAccess> startStudentPlusTrial({
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final access = await loadSubscriptionAccess(now: now);
    if (access.trialUsed) return access;

    final startedAt = now ?? DateTime.now();
    final endsAt = startedAt.add(SubscriptionAccess.trialLength);
    await prefs.setBool(_subscriptionTrialUsedKey, true);
    await prefs.setString(
      _subscriptionTrialStartedAtKey,
      startedAt.toIso8601String(),
    );
    await prefs.setString(
      _subscriptionTrialEndsAtKey,
      endsAt.toIso8601String(),
    );

    return loadSubscriptionAccess(now: startedAt);
  }

  static Future<void> saveSubscriptionTrial({
    required bool used,
    DateTime? startedAt,
    DateTime? endsAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_subscriptionTrialUsedKey, used);
    if (startedAt == null) {
      await prefs.remove(_subscriptionTrialStartedAtKey);
    } else {
      await prefs.setString(
        _subscriptionTrialStartedAtKey,
        startedAt.toIso8601String(),
      );
    }
    if (endsAt == null) {
      await prefs.remove(_subscriptionTrialEndsAtKey);
    } else {
      await prefs.setString(
        _subscriptionTrialEndsAtKey,
        endsAt.toIso8601String(),
      );
    }
  }

  static Future<Map<String, bool>> loadLinkedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_linkedAccountsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value == true));
  }

  static Future<void> saveLinkedAccounts(Map<String, bool> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_linkedAccountsKey, jsonEncode(accounts));
  }

  static Future<ConsentSettings> loadConsentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_consentSettingsKey);
    if (raw == null) return ConsentSettings.initial();
    return ConsentSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveConsentSettings(ConsentSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_consentSettingsKey, jsonEncode(settings.toJson()));
  }

  static Future<List<DiagnosticLogEntry>> loadDiagnosticLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_diagnosticLogsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => DiagnosticLogEntry.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<void> saveDiagnosticLogs(List<DiagnosticLogEntry> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _diagnosticLogsKey,
      jsonEncode(logs.take(50).map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> addDiagnosticLog(DiagnosticLogEntry log) async {
    final logs = await loadDiagnosticLogs();
    logs.insert(0, log);
    await saveDiagnosticLogs(logs);
  }

  static Future<void> clearDiagnosticLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_diagnosticLogsKey);
  }

  static Future<List<CommunityPost>> loadCommunityPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_communityPostsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => CommunityPost.fromJson(item as Map<String, dynamic>))
        .where((post) => post.message.trim().isNotEmpty)
        .toList();
  }

  static Future<void> saveCommunityPosts(List<CommunityPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _communityPostsKey,
      jsonEncode(posts.map((post) => post.toJson()).toList()),
    );
  }

  static Future<void> clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_calmCoinsKey);
    await prefs.remove(_selectedMoodKey);
    await prefs.remove(_moodHistoryKey);
    await prefs.remove(_journalEntriesKey);
    await prefs.remove(_remindersKey);
    await prefs.remove(_safetyPlanKey);
    await prefs.remove(_settingsKey);
    await prefs.remove(_selfCareStatsKey);
    await prefs.remove(_wellnessProfileKey);
    await prefs.remove(_privacyPinKey);
    await prefs.remove(_assessmentRecordsKey);
    await prefs.remove(_selfCareDatesKey);
    await prefs.remove(_guidedProgramProgressKey);
    await prefs.remove(_wellnessGoalsKey);
    await prefs.remove(_counselorBookingsKey);
    await prefs.remove(_favoritesKey);
    await prefs.remove(_crisisContactsKey);
    await prefs.remove(_rewardRedemptionsKey);
    await prefs.remove(_wellnessPlanKey);
    await prefs.remove(_counselorCaseStatusesKey);
    await prefs.remove(_appWalkthroughSeenKey);
    await prefs.remove(_paymentMethodsKey);
    await prefs.remove(_subscriptionPlanKey);
    await prefs.remove(_subscriptionTrialStartedAtKey);
    await prefs.remove(_subscriptionTrialEndsAtKey);
    await prefs.remove(_subscriptionTrialUsedKey);
    await prefs.remove(_linkedAccountsKey);
    await prefs.remove(_consentSettingsKey);
    await prefs.remove(_diagnosticLogsKey);
    await prefs.remove(_communityPostsKey);
  }
}
