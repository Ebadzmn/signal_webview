import 'package:equatable/equatable.dart';

class DeviceTokenRequest extends Equatable {
  final String deviceToken;
  final String? platform;

  const DeviceTokenRequest({
    required this.deviceToken,
    this.platform,
  });

  Map<String, dynamic> toRegisterJson() {
    return {
      'device_token': deviceToken,
      'platform': platform ?? 'android',
    };
  }

  Map<String, dynamic> toUnregisterJson() {
    return {
      'device_token': deviceToken,
    };
  }

  @override
  List<Object?> get props => [deviceToken, platform];
}
