class LoyaltyProgram {
  const LoyaltyProgram({
    required this.id,
    required this.customerLoyaltyProgramId,
    required this.name,
    required this.description,
    required this.pointsPerDollar,
    this.joinedAt,
  });

  final int id;
  final int customerLoyaltyProgramId;
  final String name;
  final String description;
  final int pointsPerDollar;
  final DateTime? joinedAt;

  factory LoyaltyProgram.fromJson(Map<String, dynamic> json) {
    return LoyaltyProgram(
      id: (json['id'] as num?)?.toInt() ?? 0,
      customerLoyaltyProgramId:
          (json['cust_loyalty_program_id'] as num?)?.toInt() ??
          (json['customer_loyalty_program_id'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      name: (json['name'] as String?) ?? 'Loyalty program',
      description: (json['description'] as String?) ?? '',
      pointsPerDollar: (json['points_per_dollar'] as num?)?.toInt() ?? 0,
      joinedAt: _parseJoinedAt(json['joined_at']),
    );
  }

  static DateTime? _parseJoinedAt(dynamic rawValue) {
    if (rawValue is! String || rawValue.isEmpty) {
      return null;
    }

    return DateTime.tryParse(rawValue);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cust_loyalty_program_id': customerLoyaltyProgramId,
      'name': name,
      'description': description,
      'points_per_dollar': pointsPerDollar,
      'joined_at': joinedAt?.toIso8601String(),
    };
  }
}
