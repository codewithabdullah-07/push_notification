import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:push_notification/ui/viewmodel/notification_detailviewmodel.dart';
import 'package:stacked/stacked.dart';

class NotificationDetailView extends StatelessWidget {
  final String title;
  final String body;
  final DateTime receivedAt;

  const NotificationDetailView({
    super.key,
    required this.title,
    required this.body,
    required this.receivedAt,
  });

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NotificationDetailViewModel>.reactive(
      viewModelBuilder: () => NotificationDetailViewModel(
        title: title,
        body: body,
        receivedAt: receivedAt,
      ),
      builder: (context, vm, child) {
        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: cs.primary,
            title: const Text(
              'Notification Detail',
              style: TextStyle(color: Colors.white),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 48,
                      color: cs.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Title
                _InfoCard(
                  label: 'Title',
                  value: vm.title,
                  icon: Icons.title,
                  cs: cs,
                ),

                const SizedBox(height: 16),

                // Body
                _InfoCard(
                  label: 'Message',
                  value: vm.body.isEmpty ? 'No message body' : vm.body,
                  icon: Icons.message_rounded,
                  cs: cs,
                ),

                const SizedBox(height: 16),

                // Received time
                _InfoCard(
                  label: 'Received at',
                  value: DateFormat('EEEE, MMMM d yyyy — hh:mm a')
                      .format(vm.receivedAt),
                  icon: Icons.access_time_rounded,
                  cs: cs,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final ColorScheme cs;

  const _InfoCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cs.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: cs.outline,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}