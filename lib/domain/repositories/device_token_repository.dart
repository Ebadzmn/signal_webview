abstract class DeviceTokenRepository {
  Future<bool> registerDeviceToken({
    required String deviceToken,
    required String platform,
  });

  Future<bool> unregisterDeviceToken({
    required String deviceToken,
  });
}
