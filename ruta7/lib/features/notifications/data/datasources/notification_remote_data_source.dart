import '../../domain/entities/app_notification.dart';

abstract interface class NotificationRemoteDataSource {
  Stream<List<AppNotification>> watchNotifications(String userId);
  Future<void> markAsRead(String notificationId);
}
