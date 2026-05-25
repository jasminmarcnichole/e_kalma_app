import 'wellness_profile.dart';

enum UserRole { student, counselor }

class AppUser {
  final String name;
  final String email;
  final UserRole role;
  final WellnessProfile? wellnessProfile;

  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.wellnessProfile,
  });
}
