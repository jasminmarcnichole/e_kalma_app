import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/wellness_profile.dart';
import '../../services/firebase_user_service.dart';
import '../../services/local_app_storage.dart';
import '../counselor/counselor_dashboard_screen.dart';
import '../student/main_navigation.dart';
import 'auth_screen.dart';
import 'privacy_pin_lock_screen.dart';
import 'wellness_questionnaire_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool isLoggedIn = false;
  bool needsQuestionnaire = false;
  String registeredName = 'Student User';
  String registeredEmail = '';
  WellnessProfile? wellnessProfile;
  AppUser? currentUser;
  bool checkingPrivacyPin = false;
  bool needsPrivacyUnlock = false;

  @override
  void initState() {
    super.initState();
    loadSavedProfile();
  }

  Future<void> loadSavedProfile() async {
    final savedProfile = await LocalAppStorage.loadWellnessProfile();
    if (!mounted || savedProfile == null) return;
    setState(() => wellnessProfile = savedProfile);
  }

  void loginUser(String name, String email, UserRole role) {
    setState(() {
      currentUser = AppUser(
        name: name,
        email: email,
        role: role,
        wellnessProfile: role == UserRole.student ? wellnessProfile : null,
      );
      isLoggedIn = true;
      needsQuestionnaire = false;
      checkingPrivacyPin = role == UserRole.student;
      needsPrivacyUnlock = false;
    });

    if (role == UserRole.student) {
      checkPrivacyPin();
    }
  }

  Future<void> checkPrivacyPin() async {
    final hasPin = await LocalAppStorage.hasPrivacyPin();
    if (!mounted) return;
    setState(() {
      needsPrivacyUnlock = hasPin;
      checkingPrivacyPin = false;
    });
  }

  void startQuestionnaire(String name, String email) {
    setState(() {
      registeredName = name.isEmpty ? 'Student User' : name;
      registeredEmail = email;
      needsQuestionnaire = true;
    });
  }

  void finishQuestionnaire(WellnessProfile profile) {
    LocalAppStorage.saveWellnessProfile(profile);
    FirebaseUserService.saveWellnessProfile(profile);
    setState(() {
      wellnessProfile = profile;
      currentUser = AppUser(
        name: profile.name,
        email: registeredEmail,
        role: UserRole.student,
        wellnessProfile: profile,
      );
      isLoggedIn = true;
      needsQuestionnaire = false;
      needsPrivacyUnlock = false;
      checkingPrivacyPin = false;
    });
  }

  void logoutUser() {
    FirebaseUserService.signOut();
    setState(() {
      isLoggedIn = false;
      needsQuestionnaire = false;
      currentUser = null;
      needsPrivacyUnlock = false;
      checkingPrivacyPin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoggedIn && currentUser != null) {
      if (currentUser!.role == UserRole.counselor) {
        return CounselorDashboardScreen(
          currentUser: currentUser!,
          onLogout: logoutUser,
        );
      }
      if (checkingPrivacyPin) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (needsPrivacyUnlock) {
        return PrivacyPinLockScreen(
          onUnlocked: () => setState(() => needsPrivacyUnlock = false),
          onLogout: logoutUser,
        );
      }
      return MainNavigation(
        onLogout: logoutUser,
        wellnessProfile: currentUser!.wellnessProfile,
      );
    }
    if (needsQuestionnaire) {
      return WellnessQuestionnaireScreen(
        initialName: registeredName,
        onComplete: finishQuestionnaire,
      );
    }
    return AuthScreen(
      onLoginSuccess: loginUser,
      onRegisterSuccess: startQuestionnaire,
    );
  }
}
