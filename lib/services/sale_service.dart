import 'package:loyaltytruck/models/loyalty_program.dart';
import 'package:loyaltytruck/services/api_service.dart';

class SaleService {
  SaleService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<LoyaltyProgram>> fetchLoyaltyPrograms(String deviceId) async {
    final response = await _apiService.get(
      '/api/v1/loyalty_programs/$deviceId',
    );

    if (response is! List) {
      return const [];
    }

    return response
        .whereType<Map<String, dynamic>>()
        .map(LoyaltyProgram.fromJson)
        .toList();
  }

  Future<dynamic> createSale(
    Map<String, dynamic> payload, {
    String path = '/api/v1/purchase',
  }) {
    return _apiService.post(path, payload);
  }
}
