import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_mode_notifier.dart';
import '../core/widgets/app_scaffold_messenger.dart';
import '../features/notifications/presentation/widgets/notification_realtime_listener.dart';
import 'app_config.dart';

class MacaraMovilidadApp extends ConsumerWidget {
  const MacaraMovilidadApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      scaffoldMessengerKey: appScaffoldMessengerKey,
      builder: (context, child) => NotificationRealtimeListener(
        child: child ?? const SizedBox.shrink(),
      ),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
