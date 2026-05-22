class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.pointsBalance,
    this.deviceId,
  });

  final int id;
  final String name;
  final int pointsBalance;
  final String? deviceId;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Unknown customer',
      pointsBalance: (json['points'] as num?)?.toInt() ?? 0,
      deviceId: json['device_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'points': pointsBalance,
      'device_id': deviceId,
    };
  }
}
