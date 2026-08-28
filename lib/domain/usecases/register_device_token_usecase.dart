import 'package:equatable/equatable.dart';
import 'package:signal_webview/domain/repositories/device_token_repository.dart';

class RegisterDeviceTokenParams extends Equatable {
  final String deviceToken;
  final String platform;

  const RegisterDeviceTokenParams({
    required this.deviceToken,
    required this.platform,
  });

  @override
  List<Object?> get props => [deviceToken, platform];
}

class RegisterDeviceTokenUseCase {
  final DeviceTokenRepository repository;

  RegisterDeviceTokenUseCase(this.repository);

  Future<bool> call(RegisterDeviceTokenParams params) async {
    return await repository.registerDeviceToken(
      deviceToken: params.deviceToken,
      platform: params.platform,
    );
  }
}
