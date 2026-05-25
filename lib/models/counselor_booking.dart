class CounselorBooking {
  final String id;
  final String counselorName;
  final String counselorSpecialty;
  final String timeSlot;
  final String concern;
  final String status;
  final DateTime createdAt;

  const CounselorBooking({
    required this.id,
    required this.counselorName,
    required this.counselorSpecialty,
    required this.timeSlot,
    required this.concern,
    required this.status,
    required this.createdAt,
  });

  Map<String, Object> toJson() {
    return {
      'id': id,
      'counselorName': counselorName,
      'counselorSpecialty': counselorSpecialty,
      'timeSlot': timeSlot,
      'concern': concern,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CounselorBooking.fromJson(Map<String, dynamic> json) {
    return CounselorBooking(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      counselorName: json['counselorName']?.toString() ?? 'Counselor',
      counselorSpecialty: json['counselorSpecialty']?.toString() ?? 'Support',
      timeSlot: json['timeSlot']?.toString() ?? 'To be scheduled',
      concern: json['concern']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
