import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remoteDataSource);

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) =>
      _remoteDataSource.watchNotifications(userId);

  @override
  Future<void> markAsRead(String notificationId) =>
      _remoteDataSource.markAsRead(notificationId);
}
