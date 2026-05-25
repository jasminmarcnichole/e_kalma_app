class DiagnosticLogEntry {
  final String id;
  final String level;
  final String message;
  final String source;
  final DateTime createdAt;

  const DiagnosticLogEntry({
    required this.id,
    required this.level,
    required this.message,
    required this.source,
    required this.createdAt,
  });

  Map<String, Object> toJson() {
    return {
      'id': id,
      'level': level,
      'message': message,
      'source': source,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DiagnosticLogEntry.fromJson(Map<String, dynamic> json) {
    return DiagnosticLogEntry(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      level: json['level']?.toString() ?? 'info',
      message: json['message']?.toString() ?? '',
      source: json['source']?.toString() ?? 'app',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
