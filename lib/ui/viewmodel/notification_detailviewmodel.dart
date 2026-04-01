import 'package:stacked/stacked.dart';

class NotificationDetailViewModel extends BaseViewModel {
  final String title;
  final String body;
  final DateTime receivedAt;

  NotificationDetailViewModel({
    required this.title,
    required this.body,
    required this.receivedAt,
  });
}