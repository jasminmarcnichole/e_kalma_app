class StudentRequest {
  final String id;
  final String studentUid;
  final String counselorUid;
  final String counselorName;
  final String studentName;
  final String concern;
  final String time;
  final String timeSlot;
  final String status;
  final DateTime? createdAt;

  const StudentRequest({
    this.id = '',
    this.studentUid = '',
    this.counselorUid = '',
    this.counselorName = '',
    required this.studentName,
    required this.concern,
    required this.time,
    this.timeSlot = '',
    required this.status,
    this.createdAt,
  });

  StudentRequest copyWith({
    String? id,
    String? studentUid,
    String? counselorUid,
    String? counselorName,
    String? studentName,
    String? concern,
    String? time,
    String? timeSlot,
    String? status,
    DateTime? createdAt,
  }) {
    return StudentRequest(
      id: id ?? this.id,
      studentUid: studentUid ?? this.studentUid,
      counselorUid: counselorUid ?? this.counselorUid,
      counselorName: counselorName ?? this.counselorName,
      studentName: studentName ?? this.studentName,
      concern: concern ?? this.concern,
      time: time ?? this.time,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
