import 'package:get/get.dart';
import 'package:signal_webview/features/auth/controllers/auth_controller.dart';
import 'package:flutter/material.dart';

class SplashController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _initApp();
  }

  Future<void> _initApp() async {
    // Delay for branding
    await Future.delayed(const Duration(seconds: 3));
    
    // Check session
    final authController = Get.find<AuthController>();
    await authController.checkSession();
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
