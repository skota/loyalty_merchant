class RewardDetail {
  const RewardDetail({
    required this.customerName,
    required this.customerId,
    required this.pointsBalance,
    required this.rewardId,
    required this.rewardName,
    required this.rewardDescription,
    required this.pointsRequired,
  });

  final String customerName;
  final int customerId;
  final int pointsBalance;
  final int rewardId;
  final String rewardName;
  final String rewardDescription;
  final int pointsRequired;

  factory RewardDetail.fromJson(Map<String, dynamic> json) {
    return RewardDetail(
      customerName: (json['customer_name'] as String?) ?? 'Customer',
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      pointsBalance: (json['points_balance'] as num?)?.toInt() ?? 0,
      rewardId: (json['reward_id'] as num?)?.toInt() ?? 0,
      rewardName: (json['reward_name'] as String?) ?? 'Reward',
      rewardDescription: (json['reward_description'] as String?) ?? '',
      pointsRequired: (json['points_required'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_name': customerName,
      'customer_id': customerId,
      'points_balance': pointsBalance,
      'reward_id': rewardId,
      'reward_name': rewardName,
      'reward_description': rewardDescription,
      'points_required': pointsRequired,
    };
  }
}
