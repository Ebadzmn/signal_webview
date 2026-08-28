import 'package:get/get.dart';
import 'package:signal_webview/data/datasources/device_token_remote_data_source.dart';
import 'package:signal_webview/data/repository/auth_repository.dart';
import 'package:signal_webview/data/repository/device_token_repository_impl.dart';
import 'package:signal_webview/domain/repositories/device_token_repository.dart';
import 'package:signal_webview/domain/usecases/register_device_token_usecase.dart';
import 'package:signal_webview/domain/usecases/unregister_device_token_usecase.dart';
import 'package:signal_webview/features/auth/controllers/auth_controller.dart';
import 'package:signal_webview/services/api_service.dart';
import 'package:signal_webview/services/push_notification_service.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<PushNotificationService>(() => PushNotificationService());
    
    Get.lazyPut<DeviceTokenRemoteDataSource>(
      () => DeviceTokenRemoteDataSourceImpl(Get.find<ApiService>()),
    );
    
    Get.lazyPut<DeviceTokenRepository>(
      () => DeviceTokenRepositoryImpl(Get.find<DeviceTokenRemoteDataSource>()),
    );

    Get.lazyPut<RegisterDeviceTokenUseCase>(
      () => RegisterDeviceTokenUseCase(Get.find<DeviceTokenRepository>()),
    );

    Get.lazyPut<UnregisterDeviceTokenUseCase>(
      () => UnregisterDeviceTokenUseCase(Get.find<DeviceTokenRepository>()),
    );

    Get.put<AuthController>(
      AuthController(
        authRepository: Get.find<AuthRepository>(),
        pushNotificationService: Get.find<PushNotificationService>(),
        registerDeviceTokenUseCase: Get.find<RegisterDeviceTokenUseCase>(),
        unregisterDeviceTokenUseCase: Get.find<UnregisterDeviceTokenUseCase>(),
      ),
      permanent: true,
    );
  }
}
