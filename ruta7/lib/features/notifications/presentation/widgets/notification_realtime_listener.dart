import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../core/widgets/app_scaffold_messenger.dart';
import '../providers/notification_providers.dart';

class NotificationRealtimeListener extends ConsumerStatefulWidget {
  const NotificationRealtimeListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<NotificationRealtimeListener> createState() =>
      _NotificationRealtimeListenerState();
}

class _NotificationRealtimeListenerState
    extends ConsumerState<NotificationRealtimeListener> {
  final Set<String> _knownIds = {};
  bool _receivedInitialSnapshot = false;
  String? _shownError;
  String? _currentUserId;

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authControllerProvider).user?.id;
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _knownIds.clear();
      _receivedInitialSnapshot = false;
      _shownError = null;
    }
    ref.listen(notificationStreamProvider, (previous, next) {
      next.when(
        data: (notifications) {
          _shownError = null;
          if (!_receivedInitialSnapshot) {
            _knownIds.addAll(notifications.map((item) => item.id));
            _receivedInitialSnapshot = true;
            return;
          }
          final incoming = notifications
              .where((item) => _knownIds.add(item.id))
              .toList(growable: false);
          for (final notification in incoming) {
            appScaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('${notification.title}: ${notification.message}'),
              ),
            );
            unawaited(_markAsRead(notification.id));
          }
        },
        loading: () {},
        error: (error, _) {
          final message = error.toString();
          if (_shownError == message) return;
          _shownError = message;
          appScaffoldMessengerKey.currentState?.showSnackBar(
            const SnackBar(
              content: Text('No se pudieron cargar las notificaciones.'),
            ),
          );
        },
      );
    });
    ref.watch(notificationStreamProvider);
    return widget.child;
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await ref.read(notificationRepositoryProvider).markAsRead(notificationId);
    } catch (error) {
      appScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('No se pudo marcar el aviso como leído: $error'),
        ),
      );
    }
  }
}
