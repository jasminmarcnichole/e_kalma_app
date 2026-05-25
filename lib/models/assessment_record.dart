class AssessmentRecord {
  final String assessmentId;
  final String title;
  final String category;
  final String resultTitle;
  final int scorePercent;
  final List<String> recommendations;
  final DateTime takenAt;

  const AssessmentRecord({
    required this.assessmentId,
    required this.title,
    required this.category,
    required this.resultTitle,
    required this.scorePercent,
    required this.recommendations,
    required this.takenAt,
  });

  Map<String, Object> toJson() {
    return {
      'assessmentId': assessmentId,
      'title': title,
      'category': category,
      'resultTitle': resultTitle,
      'scorePercent': scorePercent,
      'recommendations': recommendations,
      'takenAt': takenAt.toIso8601String(),
    };
  }

  factory AssessmentRecord.fromJson(Map<String, dynamic> json) {
    return AssessmentRecord(
      assessmentId: json['assessmentId']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Assessment',
      category: json['category']?.toString() ?? 'Wellness',
      resultTitle: json['resultTitle']?.toString() ?? 'Result',
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      recommendations: (json['recommendations'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      takenAt:
          DateTime.tryParse(json['takenAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
