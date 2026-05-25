import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_kalma_app/main.dart';
import 'package:e_kalma_app/services/onboarding_storage.dart';
import 'package:e_kalma_app/widgets/app_logo.dart';

void main() {
  testWidgets('shows onboarding for first-time users', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const EKalmaApp());

    expect(find.byType(AppLogo), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(
      find.text('Your Personalized Mental Wellness Companion'),
      findsOneWidget,
    );
  });

  testWidgets('skips onboarding after it has been completed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OnboardingStorage.hasSeenOnboardingKey: true,
    });

    await tester.pumpWidget(const EKalmaApp());

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(
      find.text('Your Personalized Mental Wellness Companion'),
      findsNothing,
    );
    expect(find.text('Login'), findsOneWidget);
  });
}
