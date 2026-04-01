import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:push_notification/app/app.locator.dart';
import 'package:push_notification/app/app.router.dart';
import 'package:push_notification/service/notification_service.dart';
import 'package:stacked_services/stacked_services.dart';

/// Background message handler — must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message, dynamic DefaultFirebaseOptions) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('📩 Background message: ${message.messageId}');
}

Future<void> main(dynamic DefaultFirebaseOptions) async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Init Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Register background handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler as BackgroundMessageHandler);

  // 3. Setup DI
  await setupLocator();

  // 4. Init notification service
  await locator<NotificationService>().init();

  runApp(const PushNotifyApp());
}

class PushNotifyApp extends StatelessWidget {
  const PushNotifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Push Notify',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      navigatorKey: StackedService.navigatorKey,
      onGenerateRoute: StackedRouter().onGenerateRoute,
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6C63FF),
        brightness: Brightness.light,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}