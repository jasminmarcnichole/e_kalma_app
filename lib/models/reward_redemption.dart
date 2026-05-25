class RewardRedemption {
  final String id;
  final String rewardId;
  final String title;
  final String category;
  final int cost;
  final String code;
  final DateTime redeemedAt;

  const RewardRedemption({
    required this.id,
    required this.rewardId,
    required this.title,
    required this.category,
    required this.cost,
    required this.code,
    required this.redeemedAt,
  });

  Map<String, Object> toJson() {
    return {
      'id': id,
      'rewardId': rewardId,
      'title': title,
      'category': category,
      'cost': cost,
      'code': code,
      'redeemedAt': redeemedAt.toIso8601String(),
    };
  }

  factory RewardRedemption.fromJson(Map<String, dynamic> json) {
    return RewardRedemption(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      rewardId: json['rewardId']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Reward',
      category: json['category']?.toString() ?? 'Reward',
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      code: json['code']?.toString() ?? '',
      redeemedAt:
          DateTime.tryParse(json['redeemedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
