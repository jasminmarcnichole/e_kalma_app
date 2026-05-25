class CommunityPost {
  final String author;
  final String mood;
  final String message;
  final DateTime time;
  int supportCount;
  int meTooCount;

  CommunityPost({
    required this.author,
    required this.mood,
    required this.message,
    required this.time,
    this.supportCount = 0,
    this.meTooCount = 0,
  });

  Map<String, Object> toJson() {
    return {
      'author': author,
      'mood': mood,
      'message': message,
      'time': time.toIso8601String(),
      'supportCount': supportCount,
      'meTooCount': meTooCount,
    };
  }

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      author: json['author']?.toString() ?? 'Anonymous Student',
      mood: json['mood']?.toString() ?? 'Okay',
      message: json['message']?.toString() ?? '',
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      supportCount: (json['supportCount'] as num?)?.toInt() ?? 0,
      meTooCount: (json['meTooCount'] as num?)?.toInt() ?? 0,
    );
  }
}
