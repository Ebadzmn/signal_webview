import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('==================================================');
  debugPrint('🔔 [FCM Background Notification Received]');
  debugPrint('Message ID: ${message.messageId}');
  debugPrint('Title: ${message.notification?.title}');
  debugPrint('Body: ${message.notification?.body}');
  debugPrint('Data payload: ${message.data}');
  debugPrint('==================================================');
}

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  String get platform {
    if (kIsWeb) return 'web';
    return Platform.isIOS ? 'ios' : 'android';
  }

  Future<void> initialize() async {
    // Listen for foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('==================================================');
      debugPrint('🔔 [FCM Foreground Notification Received]');
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Title: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      debugPrint('Data payload: ${message.data}');
      debugPrint('==================================================');
    });

    // Listen when notification is clicked/opened
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('==================================================');
      debugPrint('📩 [FCM Notification Clicked/Opened]');
      debugPrint('Message ID: ${message.messageId}');
      debugPrint('Title: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      debugPrint('Data payload: ${message.data}');
      debugPrint('==================================================');
    });

    // Automatically fetch and print FCM token on startup
    await getDeviceToken();
  }

  Future<String?> getDeviceToken() async {
    try {
      if (Platform.isIOS) {
        NotificationSettings settings = await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        if (settings.authorizationStatus == AuthorizationStatus.denied) {
          debugPrint('⚠️ Push notification permission denied on iOS');
          return null;
        }
      }
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        debugPrint('==================================================');
        debugPrint('🔥 [FCM DEVICE TOKEN]:');
        debugPrint(token);
        debugPrint('==================================================');
      } else {
        debugPrint('⚠️ FCM Token is null');
      }
      return token;
    } catch (e) {
      debugPrint('❌ Failed to get FCM device token: $e');
      return null;
    }
  }
}
