import 'package:get/get.dart';
import 'package:signal_webview/data/repository/auth_repository.dart';
import 'package:signal_webview/features/webview/pages/webview_page.dart';
import 'package:signal_webview/features/login/pages/login_page.dart';
import 'package:signal_webview/features/webview/bindings/webview_binding.dart';
import 'package:signal_webview/features/login/bindings/login_binding.dart';
import 'package:signal_webview/services/api_service.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final userEmail = ''.obs;
  final tier = ''.obs;

  Future<void> checkSession() async {
    isLoading.value = true;
    try {
      final response = await _authRepository.checkSession();
      if (response['logged_in'] == true || response['ok'] == true) {
        isLoggedIn.value = true;
        userEmail.value = response['email'] ?? '';
        tier.value = response['tier'] ?? '';
        openDashboard();
      } else {
        openLogin();
      }
    } catch (e) {
      openLogin();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      final response = await _authRepository.login(email, password);
      // Login API returns "ok": true instead of "logged_in": true
      if (response['logged_in'] == true || response['ok'] == true) {
        isLoggedIn.value = true;
        userEmail.value = response['email'] ?? '';
        tier.value = response['tier'] ?? '';
        openDashboard();
      } else {
        Get.snackbar('Error', 'Invalid credentials');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _authRepository.logout();
    } finally {
      final apiService = Get.find<ApiService>();
      await apiService.cookieJar.deleteAll(); // clear cookies
      
      isLoggedIn.value = false;
      userEmail.value = '';
      tier.value = '';
      isLoading.value = false;
      
      openLogin();
    }
  }

  void openDashboard() {
    Get.offAll(() => const WebviewPage(), binding: WebviewBinding());
  }

  void openLogin() {
    Get.offAll(() => const LoginPage(), binding: LoginBinding());
  }
}
