class PaymentMethod {
  final String id;
  final String label;
  final String type;
  final String last4;
  final bool isDefault;
  final DateTime createdAt;

  const PaymentMethod({
    required this.id,
    required this.label,
    required this.type,
    required this.last4,
    required this.isDefault,
    required this.createdAt,
  });

  PaymentMethod copyWith({
    String? label,
    String? type,
    String? last4,
    bool? isDefault,
  }) {
    return PaymentMethod(
      id: id,
      label: label ?? this.label,
      type: type ?? this.type,
      last4: last4 ?? this.last4,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt,
    );
  }

  Map<String, Object> toJson() {
    return {
      'id': id,
      'label': label,
      'type': type,
      'last4': last4,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      label: json['label']?.toString() ?? 'Payment method',
      type: json['type']?.toString() ?? 'Card',
      last4: json['last4']?.toString() ?? '0000',
      isDefault: json['isDefault'] == true,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
