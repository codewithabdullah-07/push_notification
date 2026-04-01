import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:push_notification/model/notification_model.dart';
import 'package:push_notification/ui/viewmodel/home_viewmodel.dart';
import 'package:stacked/stacked.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeViewModel>.reactive(
      viewModelBuilder: () => HomeViewModel(),
      onViewModelReady: (vm) => vm.init(),
      builder: (context, vm, child) {
        final theme = Theme.of(context);
        final cs = theme.colorScheme;

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: _buildAppBar(context, vm, cs),
          body: vm.notifications.isEmpty
              ? _buildEmptyState(cs)
              : _buildNotificationList(vm, cs),
          floatingActionButton: _buildFAB(context, vm, cs),
        );
      },
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(
      BuildContext context, HomeViewModel vm, ColorScheme cs) {
    return AppBar(
      backgroundColor: cs.primary,
      title: Column(
        children: [
          const Text(
            'Push Notifications',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          if (vm.unreadCount > 0)
            Text(
              '${vm.unreadCount} unread',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
        ],
      ),
      actions: [
        if (vm.notifications.isNotEmpty)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'read_all') vm.markAllAsRead();
              if (value == 'clear_all') vm.clearAll();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'read_all', child: Text('Mark all as read')),
              const PopupMenuItem(
                  value: 'clear_all', child: Text('Clear all')),
            ],
          ),
        IconButton(
          icon: Icon(
            vm.showToken ? Icons.key_off : Icons.key,
            color: Colors.white,
          ),
          tooltip: 'FCM Token',
          onPressed: vm.toggleTokenVisibility,
        ),
      ],
      bottom: vm.showToken ? _buildTokenBanner(context, vm) : null,
    );
  }

  PreferredSize _buildTokenBanner(BuildContext context, HomeViewModel vm) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        color: Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                vm.fcmToken ?? 'Token not available',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, color: Colors.white70, size: 18),
              onPressed: () {
                Clipboard.setData(
                    ClipboardData(text: vm.fcmToken ?? ''));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Token copied to clipboard')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none_rounded,
              size: 80, color: cs.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Push notifications will appear here',
            style: TextStyle(color: cs.outline),
          ),
        ],
      ),
    );
  }

  // ─── Notification List ────────────────────────────────────────────────────

  Widget _buildNotificationList(HomeViewModel vm, ColorScheme cs) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: vm.notifications.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final n = vm.notifications[index];
        return _NotificationTile(
          notification: n,
          onTap: () => vm.onNotificationTapped(n),
          cs: cs,
        );
      },
    );
  }

  // ─── FAB (Subscribe to topic) ─────────────────────────────────────────────

  Widget _buildFAB(
      BuildContext context, HomeViewModel vm, ColorScheme cs) {
    return FloatingActionButton.extended(
      backgroundColor: cs.primary,
      foregroundColor: Colors.white,
      onPressed: () => _showSubscribeDialog(context, vm),
      icon: const Icon(Icons.add_alert_rounded),
      label: const Text('Subscribe to Topic'),
    );
  }

  void _showSubscribeDialog(BuildContext context, HomeViewModel vm) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Subscribe to Topic'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g. news, offers, alerts',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                vm.subscribeToTopic(controller.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Subscribed to topic: ${controller.text.trim()}'),
                  ),
                );
              }
            },
            child: const Text('Subscribe'),
          ),
        ],
      ),
    );
  }
}

// ─── Notification Tile Widget ──────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final ColorScheme cs;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr =
        DateFormat('MMM d, hh:mm a').format(notification.receivedAt);

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: notification.isRead
                ? cs.surfaceContainerHighest
                : cs.primaryContainer,
            child: Icon(
              Icons.notifications_rounded,
              color: notification.isRead
                  ? cs.onSurfaceVariant
                  : cs.primary,
            ),
          ),
          if (!notification.isRead)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: cs.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight:
              notification.isRead ? FontWeight.normal : FontWeight.bold,
          color: cs.onSurface,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            timeStr,
            style: TextStyle(fontSize: 11, color: cs.outline),
          ),
        ],
      ),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}