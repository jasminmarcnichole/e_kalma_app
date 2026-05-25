import 'package:flutter/material.dart';

class CounselorProfile {
  final String id;
  final String email;
  final String name;
  final String title;
  final String specialty;
  final String availability;
  final bool isOnline;
  final double rating;
  final IconData icon;

  const CounselorProfile({
    this.id = '',
    this.email = '',
    required this.name,
    required this.title,
    required this.specialty,
    required this.availability,
    required this.isOnline,
    required this.rating,
    required this.icon,
  });
}
