import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:signal_webview/data/repository/auth_repository.dart';
import 'package:signal_webview/domain/usecases/register_device_token_usecase.dart';
import 'package:signal_webview/domain/usecases/unregister_device_token_usecase.dart';
import 'package:signal_webview/features/webview/pages/webview_page.dart';
import 'package:signal_webview/features/login/pages/login_page.dart';
import 'package:signal_webview/features/webview/bindings/webview_binding.dart';
import 'package:signal_webview/features/login/bindings/login_binding.dart';
import 'package:signal_webview/services/api_service.dart';
import 'package:signal_webview/services/push_notification_service.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository;
  final PushNotificationService? _pushNotificationService;
  final RegisterDeviceTokenUseCase? _registerDeviceTokenUseCase;
  final UnregisterDeviceTokenUseCase? _unregisterDeviceTokenUseCase;

  AuthController({
    AuthRepository? authRepository,
    PushNotificationService? pushNotificationService,
    RegisterDeviceTokenUseCase? registerDeviceTokenUseCase,
    UnregisterDeviceTokenUseCase? unregisterDeviceTokenUseCase,
  })  : _authRepository = authRepository ?? Get.find<AuthRepository>(),
        _pushNotificationService = pushNotificationService ?? (Get.isRegistered<PushNotificationService>() ? Get.find<PushNotificationService>() : null),
        _registerDeviceTokenUseCase = registerDeviceTokenUseCase ?? (Get.isRegistered<RegisterDeviceTokenUseCase>() ? Get.find<RegisterDeviceTokenUseCase>() : null),
        _unregisterDeviceTokenUseCase = unregisterDeviceTokenUseCase ?? (Get.isRegistered<UnregisterDeviceTokenUseCase>() ? Get.find<UnregisterDeviceTokenUseCase>() : null);

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final userEmail = ''.obs;
  final tier = ''.obs;

  String? _registeredToken;

  Future<void> checkSession() async {
    isLoading.value = true;
    try {
      final response = await _authRepository.checkSession();
      if (response['logged_in'] == true || response['ok'] == true) {
        isLoggedIn.value = true;
        userEmail.value = response['email'] ?? '';
        tier.value = response['tier'] ?? '';
        
        // Register push notification device token after successful session check
        _registerPushToken();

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
        
        // Register push notification device token immediately after successful login
        _registerPushToken();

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

  Future<void> _registerPushToken() async {
    if (_pushNotificationService == null || _registerDeviceTokenUseCase == null) return;
    try {
      final token = await _pushNotificationService.getDeviceToken();
      if (token == null || token.isEmpty) return;

      // Avoid duplicate registration if already registered during this session
      if (_registeredToken == token) return;

      final platform = _pushNotificationService.platform;
      final success = await _registerDeviceTokenUseCase(
        RegisterDeviceTokenParams(deviceToken: token, platform: platform),
      );

      if (success) {
        _registeredToken = token;
        debugPrint('Successfully registered device token: $token ($platform)');
      }
    } catch (e) {
      debugPrint('Device token registration error: $e');
    }
  }

  Future<void> _unregisterPushToken() async {
    if (_unregisterDeviceTokenUseCase == null) return;
    try {
      final token = _registeredToken ?? await _pushNotificationService?.getDeviceToken();
      if (token != null && token.isNotEmpty) {
        await _unregisterDeviceTokenUseCase(
          UnregisterDeviceTokenParams(deviceToken: token),
        );
        debugPrint('Successfully requested unregistration for token: $token');
      }
    } catch (e) {
      debugPrint('Device token unregistration error: $e');
    } finally {
      _registeredToken = null;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      // First attempt to unregister device token while session cookie is still valid
      await _unregisterPushToken();
      
      // Perform server logout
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
