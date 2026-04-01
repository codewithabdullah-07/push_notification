import 'package:push_notification/app/app.locator.dart';
import 'package:push_notification/app/app.router.dart';
import 'package:push_notification/model/notification_model.dart';
import 'package:push_notification/service/notification_service.dart';

import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class HomeViewModel extends BaseViewModel {
  final _notificationService = locator<NotificationService>();
  final _navigationService = locator<NavigationService>();

  List<NotificationModel> get notifications =>
      _notificationService.notifications;

  int get unreadCount => _notificationService.unreadCount;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  bool _showToken = false;
  bool get showToken => _showToken;

  // ─── Init ─────────────────────────────────────────────────────────────────

  Future<void> init() async {
    _fcmToken = await _notificationService.getFCMToken();

    // Register listener to refresh UI on new notification
    _notificationService.addListener(_onNewNotification);

    notifyListeners();
  }

  void _onNewNotification(NotificationModel notification) {
    notifyListeners();
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  void toggleTokenVisibility() {
    _showToken = !_showToken;
    notifyListeners();
  }

  void onNotificationTapped(NotificationModel notification) {
    _notificationService.markAsRead(notification.id);
    notifyListeners();
    _navigationService.navigateTo(
      Routes.notificationDetailView,
      arguments: {
        'title': notification.title,
        'body': notification.body,
        'receivedAt': notification.receivedAt,
      },
    );
  }

  void markAllAsRead() {
    _notificationService.markAllAsRead();
    notifyListeners();
  }

  void clearAll() {
    _notificationService.clearAll();
    notifyListeners();
  }

  Future<void> subscribeToTopic(String topic) async {
    await _notificationService.subscribeToTopic(topic);
  }

  // ─── Cleanup ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _notificationService.removeListener(_onNewNotification);
    super.dispose();
  }
}