import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/subscription_access.dart';
import '../models/wellness_profile.dart';
import 'firebase_bootstrap_service.dart';
import 'local_app_storage.dart';

class FirebaseUserService {
  const FirebaseUserService._();

  static bool get available => FirebaseBootstrapService.initialized;

  static Future<AppUser> signIn({
    required String email,
    required String password,
    required UserRole selectedRole,
  }) async {
    _ensureInitialized();

    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final role = await _roleFor(credential.user?.uid, selectedRole);
    if (selectedRole == UserRole.counselor && role != UserRole.counselor) {
      throw FirebaseAuthException(
        code: 'counselor-role-required',
        message: 'This account is not marked as a counselor in Firebase yet.',
      );
    }
    if (role == UserRole.student) {
      await _restoreSubscriptionAccess(credential.user?.uid);
    }

    return AppUser(
      name: credential.user?.displayName?.trim().isNotEmpty == true
          ? credential.user!.displayName!
          : role == UserRole.counselor
          ? 'Counselor Account'
          : 'Student User',
      email: credential.user?.email ?? email,
      role: role,
      wellnessProfile: role == UserRole.student
          ? await LocalAppStorage.loadWellnessProfile()
          : null,
    );
  }

  static Future<AppUser> registerStudent({
    required String name,
    required String email,
    required String password,
  }) async {
    _ensureInitialized();

    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    await credential.user?.updateDisplayName(name);
    await credential.user?.reload();

    final uid = credential.user?.uid;
    if (uid != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'name': name,
          'email': email,
          'role': 'student',
          'subscription': {
            'regularPlan': SubscriptionAccess.freePlan,
            'effectivePlan': SubscriptionAccess.freePlan,
            'trialUsed': false,
            'trialStartedAt': null,
            'trialEndsAt': null,
            'trialActive': false,
          },
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {
        // Auth can still be useful while Firestore is being enabled/configured.
      }
    }

    return AppUser(
      name: name,
      email: email,
      role: UserRole.student,
      wellnessProfile: await LocalAppStorage.loadWellnessProfile(),
    );
  }

  static Future<void> saveWellnessProfile(WellnessProfile profile) async {
    if (!available) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': profile.name,
        'email': user.email,
        'role': 'student',
        'wellnessProfile': profile.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Keep local profile save as the source of truth until Firestore is ready.
    }
  }

  static Future<void> saveSubscriptionAccess(SubscriptionAccess access) async {
    if (!available) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'subscription': {
          'regularPlan': access.regularPlan,
          'effectivePlan': access.effectivePlan,
          'trialUsed': access.trialUsed,
          'trialStartedAt': access.trialStartedAt?.toIso8601String(),
          'trialEndsAt': access.trialEndsAt?.toIso8601String(),
          'trialActive': access.isTrialActive,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Keep local subscription state usable if the network is unavailable.
    }
  }

  static Future<void> signOut() async {
    if (!available) return;
    await FirebaseAuth.instance.signOut();
  }

  static Future<UserRole> _roleFor(String? uid, UserRole selectedRole) async {
    if (uid == null) return selectedRole;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final role = snapshot.data()?['role']?.toString();
      if (role == 'counselor') return UserRole.counselor;
      if (role == 'student') return UserRole.student;
      return UserRole.student;
    } catch (_) {
      // Firestore may not be enabled yet. Use the selected role for now.
    }
    return selectedRole;
  }

  static Future<void> _restoreSubscriptionAccess(String? uid) async {
    if (uid == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final subscription = snapshot.data()?['subscription'];
      if (subscription is! Map<String, dynamic>) return;

      final regularPlan = subscription['regularPlan']?.toString();
      if (regularPlan != null && regularPlan.isNotEmpty) {
        await LocalAppStorage.saveSubscriptionPlan(regularPlan);
      }
      await LocalAppStorage.saveSubscriptionTrial(
        used: subscription['trialUsed'] == true,
        startedAt: DateTime.tryParse(
          subscription['trialStartedAt']?.toString() ?? '',
        ),
        endsAt: DateTime.tryParse(
          subscription['trialEndsAt']?.toString() ?? '',
        ),
      );
    } catch (_) {
      // Local subscription state remains the fallback.
    }
  }

  static void _ensureInitialized() {
    if (!available) {
      throw StateError('Firebase has not initialized.');
    }
  }
}
