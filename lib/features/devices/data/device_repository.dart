import 'dart:io';

import 'package:dio/dio.dart';
import 'package:kidiimobile/core/device/notification_service.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';

class DeviceRepository {
  DeviceRepository(this._dio);
  final Dio _dio;

  /// Sends the push token to the backend so it can notify the parent on arrival and pickup.
  Future<void> registerPushToken() async {
    try {
      final token = await NotificationService.instance.token();
      if (token == null) return;
      await _dio.post(
        ApiEndpoints.devices,
        data: {'token': token, 'platform': Platform.isIOS ? 'ios' : 'android'},
      );
    } catch (_) {
      /* retried at the next sign-in */
    }
  }
}
