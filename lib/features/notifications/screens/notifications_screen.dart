import 'package:flutter/material.dart';
import 'package:homeease/core/mock/mock_data.dart';
import 'package:homeease/core/models/notification_model.dart';
import 'package:homeease/core/utils/app_constants.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationModel> notifications =
      mockNotifications.map((n) => n).toList();

  void _markAllAsRead() {
    setState(() {
      for (var i = 0; i < notifications.length; i++) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    });
  }

  Color _typeColor(String type) {
    switch (type) {
      case AppConstants.bookingUpdate:
        return Colors.indigo;
      case AppConstants.promotional:
        return Colors.orange;
      case AppConstants.serviceProviderUpdate:
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case AppConstants.bookingUpdate:
        return Icons.calendar_today;
      case AppConstants.promotional:
        return Icons.local_offer;
      case AppConstants.serviceProviderUpdate:
        return Icons.store;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: _markAllAsRead,
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          final color = _typeColor(notification.type);
          return Card(
            elevation: notification.isRead ? 0 : 2,
            color: notification.isRead
                ? Theme.of(context).colorScheme.surface
                : Theme.of(context).colorScheme.primary.withOpacity(0.05),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(_typeIcon(notification.type), color: color),
              ),
              title: Text(notification.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notification.message),
                  const SizedBox(height: 6),
                  Text(
                    notification.timeAgo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(
                  notification.isRead
                      ? Icons.mark_email_read
                      : Icons.mark_email_unread,
                ),
                onPressed: () {
                  setState(() {
                    notifications[index] =
                        notification.copyWith(isRead: !notification.isRead);
                  });
                },
              ),
            ),
          );
        },
      ),
    );
  }
}






