class FavoriteItem {
  final String id;
  final String title;
  final String type;
  final String subtitle;
  final DateTime createdAt;

  const FavoriteItem({
    required this.id,
    required this.title,
    required this.type,
    required this.subtitle,
    required this.createdAt,
  });

  String get key => '$type:$id';

  Map<String, Object> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'subtitle': subtitle,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Favorite',
      type: json['type']?.toString() ?? 'Item',
      subtitle: json['subtitle']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
