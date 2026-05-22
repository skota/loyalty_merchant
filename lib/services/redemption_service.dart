import 'package:loyaltytruck/services/api_service.dart';
import 'package:loyaltytruck/models/customer.dart';
import 'package:loyaltytruck/models/reward.dart';
import 'package:loyaltytruck/models/reward_detail.dart';

class RedemptionService {
  RedemptionService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<Customer?> fetchCustomer(String deviceId) async {
    final response = await _apiService.get('/api/v1/customer/$deviceId');

    if (response == null) {
      return null;
    }

    if (response is! Map<String, dynamic>) {
      return null;
    }

    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return Customer.fromJson(data);
    }

    return Customer.fromJson(response);
  }

  Future<List<Reward>> fetchRewards(String deviceId) async {
    final response = await _apiService.get('/api/v1/rewards/$deviceId');

    if (response is! List) {
      return const [];
    }

    return response
        .whereType<Map<String, dynamic>>()
        .map(Reward.fromJson)
        .toList();
  }

  Future<RewardDetail> fetchRewardDetail(
    String deviceId,
    String rewardId,
  ) async {
    final response = await _apiService.get(
      '/api/v1/reward_details/$deviceId/$rewardId',
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Unable to load reward details');
    }

    return RewardDetail.fromJson(response);
  }

  Future<dynamic> redeemReward({
    required int customerId,
    required int rewardId,
    required int loyaltyProgramId,
    required int points,
  }) {
    return _apiService.post('/api/v1/redeem/reward', {
      'reward': {
        'customer_id': customerId,
        'reward_id': rewardId,
        'loyalty_program_id': loyaltyProgramId,
        'points': points,
      },
    });
  }
}
