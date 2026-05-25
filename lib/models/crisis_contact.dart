class CrisisContact {
  final String id;
  final String name;
  final String relationship;
  final String phone;
  final String note;
  final DateTime createdAt;

  const CrisisContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    required this.note,
    required this.createdAt,
  });

  CrisisContact copyWith({
    String? name,
    String? relationship,
    String? phone,
    String? note,
  }) {
    return CrisisContact(
      id: id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  Map<String, Object> toJson() {
    return {
      'id': id,
      'name': name,
      'relationship': relationship,
      'phone': phone,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CrisisContact.fromJson(Map<String, dynamic> json) {
    return CrisisContact(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name']?.toString() ?? 'Trusted contact',
      relationship: json['relationship']?.toString() ?? 'Support person',
      phone: json['phone']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
