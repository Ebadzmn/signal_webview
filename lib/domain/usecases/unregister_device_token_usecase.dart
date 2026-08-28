import 'package:equatable/equatable.dart';
import 'package:signal_webview/domain/repositories/device_token_repository.dart';

class UnregisterDeviceTokenParams extends Equatable {
  final String deviceToken;

  const UnregisterDeviceTokenParams({
    required this.deviceToken,
  });

  @override
  List<Object?> get props => [deviceToken];
}

class UnregisterDeviceTokenUseCase {
  final DeviceTokenRepository repository;

  UnregisterDeviceTokenUseCase(this.repository);

  Future<bool> call(UnregisterDeviceTokenParams params) async {
    return await repository.unregisterDeviceToken(
      deviceToken: params.deviceToken,
    );
  }
}
