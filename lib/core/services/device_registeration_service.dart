import 'dart:io';

import 'package:catalyst/features/auth/data/models/auth_request_model.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'notification_service.dart';

class DeviceRegistrationService {
  Future<DeviceData> getDeviceData() async {
    final String? fcmToken = await NotificationService.init();

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    String deviceId = '';
    String deviceType = '';

    if (Platform.isAndroid) {
      final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      deviceId = androidInfo.id;
      deviceType = androidInfo.model;
    } else if (Platform.isIOS) {
      final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;

      deviceId = iosInfo.identifierForVendor ?? '';
      deviceType = iosInfo.model;
    }

    return DeviceData(
      fcmToken: fcmToken ?? '',
      deviceId: deviceId,
      deviceType: deviceType,
    );
  }
}
