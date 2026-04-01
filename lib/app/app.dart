import 'package:push_notification/service/notification_service.dart';
import 'package:push_notification/ui/views/home_view.dart';
import 'package:push_notification/ui/views/notification_detailview.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';

@StackedApp(
  routes: [
    MaterialRoute(page: HomeView, initial: true),
    MaterialRoute(page: NotificationDetailView),
  ],
  dependencies: [
    // Stacked built-in services
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: SnackbarService),

    // App services
    LazySingleton(classType: NotificationService),
  ],
  logger: StackedLogger(),
)
class App {}