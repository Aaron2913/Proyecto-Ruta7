import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_notification.dart';
import 'notification_remote_data_source.dart';

class SupabaseNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  const SupabaseNotificationRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map(
          (rows) => rows
              .map(
                (row) => AppNotification(
                  id: row['id'] as String,
                  title: row['title'] as String,
                  message: row['body'] as String,
                  createdAt: DateTime.parse(row['created_at'] as String),
                  rideId: row['ride_id'] as String?,
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Inicia sesión para actualizar tus notificaciones.');
    }
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notificationId)
        .eq('user_id', userId);
  }
}
