import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/counselor_booking.dart';
import '../models/counselor_profile.dart';
import '../models/student_request.dart';
import 'firebase_bootstrap_service.dart';

class CounselorSupportService {
  const CounselorSupportService._();

  static bool get available => FirebaseBootstrapService.initialized;

  static Future<List<CounselorProfile>> loadCounselors() async {
    if (!available) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('counselorProfiles')
        .where('active', isEqualTo: true)
        .get();

    final counselors = snapshot.docs.map(_profileFromDoc).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return counselors;
  }

  static Future<void> publishCurrentCounselorProfile({
    required String name,
    required String title,
    required String specialty,
    required String availability,
  }) async {
    if (!available) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'name': name,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await FirebaseFirestore.instance
        .collection('counselorProfiles')
        .doc(user.uid)
        .set({
          'uid': user.uid,
          'email': user.email,
          'name': name,
          'title': title,
          'specialty': specialty,
          'availability': availability,
          'active': true,
          'isOnline': true,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  static Future<bool> submitBookingRequest({
    required CounselorBooking booking,
    required CounselorProfile counselor,
  }) async {
    if (!available) return false;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    await FirebaseFirestore.instance
        .collection('counselorRequests')
        .doc(booking.id)
        .set({
          'studentUid': user.uid,
          'studentName': _displayNameFor(user),
          'studentEmail': user.email,
          'counselorUid': counselor.id,
          'counselorName': counselor.name,
          'counselorSpecialty': counselor.specialty,
          'timeSlot': booking.timeSlot,
          'concern': booking.concern,
          'status': 'New',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

    return true;
  }

  static Future<List<StudentRequest>> loadCounselorRequests() async {
    if (!available) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('counselorRequests')
        .get();

    final requests = snapshot.docs.map(_requestFromDoc).toList()
      ..sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
    return requests;
  }

  static Future<void> updateRequestStatus(
    String requestId,
    String status,
  ) async {
    if (!available || requestId.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('counselorRequests')
        .doc(requestId)
        .set({
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  static CounselorProfile _profileFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final specialty = data['specialty']?.toString() ?? 'Student support';
    return CounselorProfile(
      id: data['uid']?.toString() ?? doc.id,
      email: data['email']?.toString() ?? '',
      name: _fallback(data['name'], 'Counselor'),
      title: _fallback(data['title'], 'Guidance Counselor'),
      specialty: specialty,
      availability: _fallback(data['availability'], 'Availability to be set'),
      isOnline: data['isOnline'] == true,
      rating: 0,
      icon: _iconFor(specialty),
    );
  }

  static StudentRequest _requestFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final createdAt = _dateFrom(data['createdAt']);
    return StudentRequest(
      id: doc.id,
      studentUid: data['studentUid']?.toString() ?? '',
      counselorUid: data['counselorUid']?.toString() ?? '',
      counselorName: data['counselorName']?.toString() ?? '',
      studentName: _fallback(data['studentName'], 'Student'),
      concern: _fallback(data['concern'], 'Session request'),
      time: _timeAgo(createdAt),
      timeSlot: data['timeSlot']?.toString() ?? '',
      status: data['status']?.toString() ?? 'New',
      createdAt: createdAt,
    );
  }

  static String _displayNameFor(User user) {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Student';
  }

  static DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static String _timeAgo(DateTime? date) {
    if (date == null) return 'Recently';
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} mins ago';
    if (difference.inHours < 24) return '${difference.inHours} hrs ago';
    return '${difference.inDays} days ago';
  }

  static String _fallback(Object? value, String fallback) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  static IconData _iconFor(String specialty) {
    final text = specialty.toLowerCase();
    if (text.contains('career')) return Icons.school_outlined;
    if (text.contains('family')) return Icons.diversity_3_outlined;
    if (text.contains('anxiety') || text.contains('stress')) {
      return Icons.psychology_alt_outlined;
    }
    return Icons.support_agent_outlined;
  }
}
