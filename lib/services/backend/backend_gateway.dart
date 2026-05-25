enum BackendMode { localOnly, firebaseReady }

class BackendGateway {
  const BackendGateway._();

  static const BackendMode mode = BackendMode.firebaseReady;

  static bool get firebaseConnected => mode == BackendMode.firebaseReady;

  static const firebaseHandoffChecklist = [
    'Firebase project connected: e-kalma.',
    'Android and Web Firebase apps registered.',
    'Firebase options generated in lib/firebase_options.dart.',
    'Enable Email/Password provider in Firebase Authentication.',
    'Enable Cloud Firestore database and publish security rules.',
    'Move local repositories behind Firebase implementations.',
    'Enable Crashlytics, Analytics, and Cloud Messaging.',
  ];
}
