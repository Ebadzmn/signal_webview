import 'package:signal_webview/data/datasources/device_token_remote_data_source.dart';
import 'package:signal_webview/data/models/device_token_request.dart';
import 'package:signal_webview/domain/repositories/device_token_repository.dart';

class DeviceTokenRepositoryImpl implements DeviceTokenRepository {
  final DeviceTokenRemoteDataSource _remoteDataSource;

  DeviceTokenRepositoryImpl(this._remoteDataSource);

  @override
  Future<bool> registerDeviceToken({
    required String deviceToken,
    required String platform,
  }) async {
    final request = DeviceTokenRequest(
      deviceToken: deviceToken,
      platform: platform,
    );
    return await _remoteDataSource.registerDevice(request);
  }

  @override
  Future<bool> unregisterDeviceToken({
    required String deviceToken,
  }) async {
    final request = DeviceTokenRequest(
      deviceToken: deviceToken,
    );
    return await _remoteDataSource.unregisterDevice(request);
  }
}
