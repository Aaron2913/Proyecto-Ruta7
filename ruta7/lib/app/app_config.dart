abstract final class AppConfig {
  static const appName = 'RUTA 7 MACARÁ';
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get hasSupabaseConfiguration =>
      supabaseUrl.trim().isNotEmpty ||
      supabasePublishableKey.trim().isNotEmpty;

  static bool get usesSupabase =>
      supabaseConfigurationError == null &&
      supabaseUrl.trim().isNotEmpty &&
      supabasePublishableKey.trim().isNotEmpty;

  static String? get supabaseConfigurationError {
    final url = supabaseUrl.trim();
    final key = supabasePublishableKey.trim();
    if (url.isEmpty && key.isEmpty) return null;
    if (url.isEmpty) return 'Falta SUPABASE_URL.';
    if (key.isEmpty) return 'Falta SUPABASE_PUBLISHABLE_KEY.';

    final parsedUrl = Uri.tryParse(url);
    if (parsedUrl == null ||
        !parsedUrl.hasAuthority ||
        parsedUrl.host.isEmpty ||
        !{'http', 'https'}.contains(parsedUrl.scheme)) {
      return 'SUPABASE_URL debe ser una URL HTTP o HTTPS válida.';
    }
    return null;
  }

  static void validateSupabaseConfiguration() {
    final error = supabaseConfigurationError;
    if (error != null) throw StateError(error);
  }
}
