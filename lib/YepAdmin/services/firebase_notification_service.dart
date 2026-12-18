import 'dart:convert';
import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../firebase_options.dart';
import 'admin_navigation_service.dart';

/// Top-level background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('--- [FCM] Handling background message: ${message.messageId}');
  debugPrint('--- [FCM] Background message data: ${message.data}');

  // If the app is closed and a data-only payload is received, display heads-up banner with app logo
  if (message.notification == null && message.data.isNotEmpty) {
    await FirebaseNotificationService.showNotificationFromRemoteMessage(message);
  }
}

class FirebaseNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static const String channelId = 'yep_admin_heads_up_channel';
  static const String channelName = 'Yep Admin Alerts';
  static const String channelDescription = 'Instant heads-up notifications for orders, approvals, and platform alerts.';
  static const String legacyChannelId = 'high_importance_channel';

  /// Optional callback invoked when a notification is clicked/opened
  static void Function(Map<String, dynamic> data)? onNotificationTapped;

  /// Optional callback invoked when a notification is received in foreground
  static void Function(RemoteMessage message)? onForegroundMessage;

  /// Current device FCM token
  static String? fcmToken;

  /// Initializes FCM and local notifications
  static Future<void> initialize() async {
    try {
      // 1. Request notification permissions (required for iOS and Android 13+)
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: false,
        announcement: false,
      );

      debugPrint('--- [FCM] Notification authorization status: ${settings.authorizationStatus}');

      // 2. Set presentation options for iOS foreground notifications
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 3. Register background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // 4. Setup Local Notifications (for Android foreground heads-up banner)
      await _initLocalNotifications();

      // 5. Retrieve and cache FCM token
      await _fetchAndSaveToken();

      // 6. Listen for token refreshes
      _messaging.onTokenRefresh.listen((newToken) async {
        fcmToken = newToken;
        _logToken(newToken, title: 'FCM TOKEN REFRESHED');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', newToken);
      });

      // 7. Auto-subscribe to admin topics so admins receive broadcast push notifications
      try {
        await _messaging.subscribeToTopic('all_admins');
        await _messaging.subscribeToTopic('admin');
        await _messaging.subscribeToTopic('orders');
        debugPrint('--- [FCM] Auto-subscribed to admin topics: all_admins, admin, orders');
      } catch (topicErr) {
        debugPrint('--- [FCM] Topic subscription notice: $topicErr');
      }

      // 8. Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('--- [FCM] Foreground message received: ${message.notification?.title ?? message.data['title'] ?? 'data message'}');
        onForegroundMessage?.call(message);
        _showForegroundLocalNotification(message);
      });

      // 9. Handle notification tapped while app in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final data = _extractFullData(message);
        debugPrint('--- [FCM] Notification opened app from background: $data');
        AdminNavigationService.navigateToNotification(data);
        onNotificationTapped?.call(data);
      });

      // 10. Check if app was opened directly from a terminated state notification
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        final data = _extractFullData(initialMessage);
        debugPrint('--- [FCM] App launched from terminated state via notification: $data');
        AdminNavigationService.setPendingNotification(data);
        onNotificationTapped?.call(data);
      }
    } catch (e, stack) {
      debugPrint('--- [FCM] Error initializing push notifications: $e\n$stack');
    }
  }

  /// Helper to merge notification title/body into data payload for rich navigation context
  static Map<String, dynamic> _extractFullData(RemoteMessage message) {
    final data = Map<String, dynamic>.from(message.data);
    if (message.notification != null) {
      if (message.notification!.title != null) {
        data['title'] ??= message.notification!.title;
      }
      if (message.notification!.body != null) {
        data['body'] ??= message.notification!.body;
      }
    }
    return data;
  }

  /// Configures FlutterLocalNotificationsPlugin
  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@drawable/ic_notification');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          try {
            final data = jsonDecode(response.payload!) as Map<String, dynamic>;
            debugPrint('--- [FCM] Local notification tapped with payload: $data');
            AdminNavigationService.navigateToNotification(data);
            onNotificationTapped?.call(data);
          } catch (e) {
            debugPrint('--- [FCM] Error parsing local notification payload: $e');
          }
        }
      },
    );

    // Create high-importance heads-up notification channels for Android (Importance.max for top-of-screen banner)
    const androidChannel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showBadge: true,
    );

    const legacyChannel = AndroidNotificationChannel(
      legacyChannelId,
      'High Importance Notifications',
      description: 'This channel is used for important push notifications.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showBadge: true,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(androidChannel);
    await androidPlugin?.createNotificationChannel(legacyChannel);
  }

  /// Displays foreground notification using local notification plugin
  static void _showForegroundLocalNotification(RemoteMessage message) {
    showNotificationFromRemoteMessage(message);
  }

  /// Displays a heads-up pop-up banner on top of the screen with the app logo as large icon
  static Future<void> showNotificationFromRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ??
        message.data['title']?.toString() ??
        message.data['heading']?.toString() ??
        'Yep Admin Alert';
    final body = notification?.body ??
        message.data['body']?.toString() ??
        message.data['message']?.toString() ??
        '';

    // If both notification payload and data payload are empty, skip
    if (notification == null && message.data.isEmpty) return;

    // Ensure local notifications plugin is initialized
    const androidSettings = AndroidInitializationSettings('@drawable/ic_notification');
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);

    const androidChannel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showBadge: true,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.max,
      icon: '@drawable/ic_notification',
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      color: const Color(0xFF2563EB),
      playSound: true,
      enableVibration: true,
      enableLights: true,
      category: AndroidNotificationCategory.reminder,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: 'Yep Admin',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payloadMap = Map<String, dynamic>.from(message.data);
    payloadMap['title'] ??= title;
    payloadMap['body'] ??= body;

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(payloadMap),
    );
  }

  /// Logs FCM registration token clearly across all console streams
  static void _logToken(String token, {String title = 'FCM REGISTRATION TOKEN'}) {
    developer.log(token, name: 'FCM_TOKEN');
    debugPrint('\n==================== [$title] ====================');
    debugPrint('Copy this token into Firebase Console -> Messaging -> Send test message:');
    debugPrint(token);
    debugPrint('===================================================================\n');
    print('\n==================== [$title] ====================');
    print('Copy this token into Firebase Console -> Messaging -> Send test message:');
    print(token);
    print('===================================================================\n');
  }

  /// Explicitly prints current token or retrieves it if not cached yet
  static Future<String?> printToken() async {
    final token = await getToken();
    if (token != null) {
      _logToken(token, title: 'MANUAL FCM TOKEN INSPECTION');
    } else {
      debugPrint('--- [FCM] Token is currently null or unavailable.');
    }
    return token;
  }

  /// Public getter to retrieve current or fresh FCM token
  static Future<String?> getToken({bool forceRefresh = false}) async {
    if (!forceRefresh && fcmToken != null && fcmToken!.isNotEmpty) {
      return fcmToken;
    }
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('fcm_token');
    if (!forceRefresh && cached != null && cached.isNotEmpty) {
      fcmToken = cached;
      return cached;
    }
    return await _fetchAndSaveToken();
  }

  /// Fetches FCM token and stores in local preferences
  static Future<String?> _fetchAndSaveToken() async {
    try {
      fcmToken = await _messaging.getToken();

      // Retry once after 2 seconds if token is not immediately generated by Google Play Services
      if (fcmToken == null) {
        await Future.delayed(const Duration(seconds: 2));
        fcmToken = await _messaging.getToken();
      }

      if (fcmToken != null) {
        _logToken(fcmToken!);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', fcmToken!);
      } else {
        print('\n[FCM] Token was null. Ensure google-services.json is configured & device is connected.\n');
        debugPrint('--- [FCM] Token was null. Retrying in background...');
        Future.delayed(const Duration(seconds: 5), () async {
          fcmToken = await _messaging.getToken();
          if (fcmToken != null) {
            _logToken(fcmToken!);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('fcm_token', fcmToken!);
          }
        });
      }
      return fcmToken;
    } catch (e) {
      print('\n[FCM] Error fetching FCM token: $e\n');
      debugPrint('--- [FCM] Error fetching FCM token: $e');
      return null;
    }
  }

  /// Subscribe to a Firebase topic (e.g. 'all_admins', 'orders', etc.)
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('--- [FCM] Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('--- [FCM] Error subscribing to topic $topic: $e');
    }
  }

  /// Unsubscribe from a Firebase topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('--- [FCM] Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('--- [FCM] Error unsubscribing from topic $topic: $e');
    }
  }
}
