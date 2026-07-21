import 'package:get/get.dart';
import 'package:signal_webview/features/auth/controllers/auth_controller.dart';
import 'package:signal_webview/data/repository/auth_repository.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
