import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_config.dart';
import '../../../../app/app_providers.dart';
import '../../domain/entities/app_notification.dart';

final notificationStreamProvider =
    StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final userId = ref.watch(authControllerProvider).user?.id;
  if (!AppConfig.usesSupabase || userId == null) {
    return Stream.value(const []);
  }
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
});
