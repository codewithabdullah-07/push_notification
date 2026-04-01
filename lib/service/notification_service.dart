import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:push_notification/model/notification_model.dart';

typedef NotificationCallback = void Function(NotificationModel notification);

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final List<NotificationModel> _notifications = [];
  final List<NotificationCallback> _listeners = [];

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications.reversed.toList());

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ─── Init ──────────────────────────────────────────────────────────────────

  Future<void> init() async {
    await _requestPermissions();
    await _configureLocalNotifications();
    await _setupFCMHandlers();
    await _printFCMToken();
  }

  // ─── Permissions ──────────────────────────────────────────────────────────

  Future<void> _requestPermissions() async {
    // ✅ FIXED Android permission call
    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidImplementation?.requestNotificationsPermission();

    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint(
      '🔔 Notification permission: ${settings.authorizationStatus.name}',
    );
  }

  // ─── Local Notifications Setup ────────────────────────────────────────────

  Future<void> _configureLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    await _localNotifications.initialize(
     settings:  const InitializationSettings(android: androidSettings),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Used for important push notifications',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidImplementation?.createNotificationChannel(channel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('📲 Notification tapped: ${response.payload}');
  }

  // ─── FCM Handlers ─────────────────────────────────────────────────────────

  Future<void> _setupFCMHandlers() async {
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        '🚀 App launched from notification: ${initialMessage.messageId}',
      );
      _storeNotification(initialMessage);
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('📨 Foreground message: ${message.notification?.title}');
    _storeNotification(message);
    await _showLocalNotification(message);
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint(
      '📂 App opened from notification: ${message.notification?.title}',
    );
    _storeNotification(message);
  }

  // ─── Local Notification Display ───────────────────────────────────────────

 Future<void> _showLocalNotification(RemoteMessage message) async {
  final notification = message.notification;
  if (notification == null) return;

  await _localNotifications.show(
  id: Random().nextInt(99999),
  title: notification.title,
  body: notification.body,
  notificationDetails: const NotificationDetails(
    android: AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'Used for important push notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
    ),
  ),
);
}

  // ─── Store & Notify ───────────────────────────────────────────────────────

  void _storeNotification(RemoteMessage message) {
    final model = NotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'New Notification',
      body: message.notification?.body ?? '',
      receivedAt: message.sentTime ?? DateTime.now(),
      data: message.data,
    );

    _notifications.add(model);

    for (final listener in _listeners) {
      listener(model);
    }
  }

  // ─── Public API ───────────────────────────────────────────────────────────

  void addListener(NotificationCallback callback) => _listeners.add(callback);

  void removeListener(NotificationCallback callback) =>
      _listeners.remove(callback);

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  void clearAll() => _notifications.clear();

  Future<String?> getFCMToken() => _fcm.getToken();

  Future<void> subscribeToTopic(String topic) => _fcm.subscribeToTopic(topic);

  Future<void> unsubscribeFromTopic(String topic) =>
      _fcm.unsubscribeFromTopic(topic);

  Future<void> _printFCMToken() async {
    final token = await _fcm.getToken();
    debugPrint('🔑 FCM Token: $token');
  }
}
