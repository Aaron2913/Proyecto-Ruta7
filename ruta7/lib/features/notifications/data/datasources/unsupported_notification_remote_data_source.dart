import '../../domain/entities/app_notification.dart';
import 'notification_remote_data_source.dart';

class UnsupportedNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  const UnsupportedNotificationRemoteDataSource();

  StateError _configurationError() =>
      StateError('Configura Supabase para recibir notificaciones.');

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) =>
      Stream.error(_configurationError());

  @override
  Future<void> markAsRead(String notificationId) async =>
      throw _configurationError();
}
