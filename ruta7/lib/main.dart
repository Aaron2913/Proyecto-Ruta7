import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.hasSupabaseConfiguration) {
    AppConfig.validateSupabaseConfiguration();
  }

  if (AppConfig.usesSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl.trim(),
      publishableKey: AppConfig.supabasePublishableKey.trim(),
    );
  }

  runApp(
    const ProviderScope(
      child: MacaraMovilidadApp(),
    ),
  );
}
