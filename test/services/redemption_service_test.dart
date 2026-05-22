import 'package:flutter_test/flutter_test.dart';
import 'package:loyaltytruck/services/api_service.dart';
import 'package:loyaltytruck/services/redemption_service.dart';

void main() {
  group('RedemptionService.fetchCustomer', () {
    test('parses flat customer payloads', () async {
      final service = RedemptionService(
        apiService: _FakeApiService(
          response: {
            'id': 7,
            'name': 'Ava',
            'device_id': 'device-7',
            'points': 125,
          },
        ),
      );

      final customer = await service.fetchCustomer('device-7');

      expect(customer, isNotNull);
      expect(customer?.id, 7);
      expect(customer?.name, 'Ava');
      expect(customer?.deviceId, 'device-7');
      expect(customer?.pointsBalance, 125);
    });

    test('parses wrapped customer payloads', () async {
      final service = RedemptionService(
        apiService: _FakeApiService(
          response: {
            'data': {
              'id': 9,
              'name': 'Marco',
              'device_id': 'device-9',
              'points': 240,
            },
          },
        ),
      );

      final customer = await service.fetchCustomer('device-9');

      expect(customer, isNotNull);
      expect(customer?.id, 9);
      expect(customer?.name, 'Marco');
      expect(customer?.deviceId, 'device-9');
      expect(customer?.pointsBalance, 240);
    });
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService({required this.response});

  final dynamic response;

  @override
  Future<dynamic> get(String path) async => response;
}
