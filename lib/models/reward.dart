class Reward {
  const Reward({
    required this.id,
    required this.loyaltyProgramId,
    required this.name,
    required this.description,
    required this.pointsRequired,
  });

  final int id;
  final int loyaltyProgramId;
  final String name;
  final String description;
  final int pointsRequired;

  int get pointsCost => pointsRequired;

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: (json['id'] as num?)?.toInt() ?? 0,
      loyaltyProgramId: (json['loyalty_program_id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Reward',
      description: (json['description'] as String?) ?? '',
      pointsRequired:
          (json['points_required'] as num?)?.toInt() ??
          (json['points_cost'] as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loyalty_program_id': loyaltyProgramId,
      'name': name,
      'description': description,
      'points_required': pointsRequired,
    };
  }
}
