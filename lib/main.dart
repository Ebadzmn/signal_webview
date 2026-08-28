import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signal_webview/features/auth/bindings/auth_binding.dart';
import 'package:signal_webview/features/splash/bindings/splash_binding.dart';
import 'package:signal_webview/features/splash/pages/splash_page.dart';
import 'package:signal_webview/services/api_service.dart';
import 'package:signal_webview/services/push_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp();

  // Set up Firebase Messaging background handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize PushNotificationService listeners for debug console logging
  final pushService = PushNotificationService();
  await pushService.initialize();

  // Initialize ApiService before starting the app
  await Get.putAsync<ApiService>(() => ApiService().init(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Signal Webview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialBinding: BindingsBuilder(() {
        AuthBinding().dependencies();
        SplashBinding().dependencies();
      }),
      home: const SplashPage(),
    );
  }
}
