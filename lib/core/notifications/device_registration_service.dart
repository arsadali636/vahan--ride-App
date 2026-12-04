import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../constants/api_endpoints.dart';

/// Service responsible for registering mobile device tokens for push notifications
/// against `POST /api/v1/devices/`.
class DeviceRegistrationService {
  final ApiClient apiClient;

  DeviceRegistrationService({required this.apiClient});

  /// Registers or updates the device token silently in the background.
  Future<bool> registerDevice({
    required String token,
    String platform = 'FCM',
    String? deviceId,
    String? deviceName,
    String? bundleId,
  }) async {
    try {
      final response = await apiClient.post(
        ApiEndpoints.devices,
        data: {
          'token': token,
          'platform': platform,
          // ignore: use_null_aware_elements
          if (deviceId != null) 'device_id': deviceId,
          // ignore: use_null_aware_elements
          if (deviceName != null) 'device_name': deviceName,
          // ignore: use_null_aware_elements
          if (bundleId != null) 'bundle_id': bundleId,
        },
      );
      if (response is Response) {
        return response.statusCode == 200 || response.statusCode == 201;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Unregisters the device upon logout.
  Future<bool> unregisterDevice(String deviceId) async {
    try {
      final response = await apiClient.delete(
        ApiEndpoints.deviceById(deviceId),
      );
      if (response is Response) {
        return response.statusCode == 200 || response.statusCode == 204;
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
