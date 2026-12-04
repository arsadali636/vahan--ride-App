import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/constants/api_endpoints.dart';
import 'package:doc_connect_app/core/notifications/device_registration_service.dart';

class _MockApiClient extends ApiClient {
  _MockApiClient() : super(Dio(BaseOptions(baseUrl: 'http://test')));

  String? lastPath;
  dynamic lastData;

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    lastData = data;
    return {'success': true};
  }

  @override
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    return {'success': true};
  }
}

void main() {
  late _MockApiClient apiClient;
  late DeviceRegistrationService service;

  setUp(() {
    apiClient = _MockApiClient();
    service = DeviceRegistrationService(apiClient: apiClient);
  });

  group('DeviceRegistrationService', () {
    test('registerDevice posts to /api/v1/devices/ with payload', () async {
      final ok = await service.registerDevice(
        token: 'sample_fcm_token_1234567890',
        platform: 'FCM',
        deviceId: 'device_001',
        deviceName: 'Pixel 8',
      );

      expect(ok, true);
      expect(apiClient.lastPath, ApiEndpoints.devices);
      expect(
        (apiClient.lastData as Map)['token'],
        'sample_fcm_token_1234567890',
      );
      expect((apiClient.lastData as Map)['platform'], 'FCM');
      expect((apiClient.lastData as Map)['device_id'], 'device_001');
    });

    test(
      'unregisterDevice deletes from /api/v1/devices/{device_id}/',
      () async {
        final ok = await service.unregisterDevice('device_001');

        expect(ok, true);
        expect(apiClient.lastPath, ApiEndpoints.deviceById('device_001'));
      },
    );
  });
}
