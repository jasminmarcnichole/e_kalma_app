import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_kalma_app/models/community_post.dart';
import 'package:e_kalma_app/models/consent_settings.dart';
import 'package:e_kalma_app/models/payment_method.dart';
import 'package:e_kalma_app/services/data_export_service.dart';
import 'package:e_kalma_app/services/local_app_storage.dart';

void main() {
  test('export and import preserve production profile settings', () async {
    SharedPreferences.setMockInitialValues({});

    await LocalAppStorage.saveConsentSettings(
      ConsentSettings(
        termsAccepted: true,
        privacyAccepted: true,
        safetyNoticeAccepted: true,
        analyticsEnabled: true,
        diagnosticsEnabled: true,
        updatedAt: DateTime(2026),
      ),
    );
    await LocalAppStorage.saveSubscriptionPlan('Student Plus');
    await LocalAppStorage.startStudentPlusTrial(now: DateTime(2026, 1, 1));
    await LocalAppStorage.savePaymentMethods([
      PaymentMethod(
        id: 'pm-1',
        label: 'Campus Card',
        type: 'Card',
        last4: '1234',
        isDefault: true,
        createdAt: DateTime(2026),
      ),
    ]);
    await LocalAppStorage.saveLinkedAccounts({'School ID': true});
    await LocalAppStorage.saveCommunityPosts([
      CommunityPost(
        author: 'Anonymous Student',
        mood: 'Okay',
        message: 'Taking a short reset helped today.',
        time: DateTime(2026),
      ),
    ]);

    final exportJson = await DataExportService.buildExportJson(
      moodHistory: const [],
    );

    await LocalAppStorage.clearLocalData();
    await DataExportService.importFromJson(exportJson);

    final consent = await LocalAppStorage.loadConsentSettings();
    final plan = await LocalAppStorage.loadSubscriptionPlan();
    final paymentMethods = await LocalAppStorage.loadPaymentMethods();
    final linkedAccounts = await LocalAppStorage.loadLinkedAccounts();
    final communityPosts = await LocalAppStorage.loadCommunityPosts();
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess(
      now: DateTime(2026, 1, 2),
    );

    expect(consent.readyForProductionConsent, isTrue);
    expect(consent.analyticsEnabled, isTrue);
    expect(plan, 'Student Plus');
    expect(paymentMethods.single.last4, '1234');
    expect(linkedAccounts['School ID'], isTrue);
    expect(communityPosts.single.message, 'Taking a short reset helped today.');
    expect(subscriptionAccess.isTrialActive, isTrue);
  });
}
