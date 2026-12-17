import 'dart:io';

/// Konfigurasi Supabase dari `--dart-define` atau file `.env` lokal.
/// Tidak pernah menyimpan hardcode key atau `service_role` key di dalam kode.
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.anonKey,
  });

  final String url;
  final String anonKey;

  bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !url.contains('your-project-id') &&
      !anonKey.contains('your-supabase-anon-key');

  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Memuat konfigurasi dari dart-define terlebih dahulu, lalu fallback ke file `.env`.
  static SupabaseConfig load({String envFilePath = '.env'}) {
    if (_envUrl.isNotEmpty && _envAnonKey.isNotEmpty) {
      return const SupabaseConfig(url: _envUrl, anonKey: _envAnonKey);
    }

    final parsed = _readDotEnv(envFilePath);
    return SupabaseConfig(
      url: parsed['SUPABASE_URL'] ?? '',
      anonKey: parsed['SUPABASE_ANON_KEY'] ?? '',
    );
  }

  static Map<String, String> _readDotEnv(String path) {
    try {
      final file = File(path);
      if (!file.existsSync()) return const {};
      final result = <String, String>{};
      for (final rawLine in file.readAsLinesSync()) {
        final line = rawLine.trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        final eqIndex = line.indexOf('=');
        if (eqIndex <= 0) continue;
        final key = line.substring(0, eqIndex).trim();
        var value = line.substring(eqIndex + 1).trim();
        if ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'"))) {
          value = value.substring(1, value.length - 1);
        }
        result[key] = value;
      }
      return result;
    } catch (_) {
      return const {};
    }
  }
}
