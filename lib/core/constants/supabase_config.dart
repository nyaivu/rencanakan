import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Konfigurasi Supabase dari `flutter_dotenv` (`.env` di root), `--dart-define`,
/// atau fallback file `.env` lokal. Tidak pernah menyimpan hardcode key atau `service_role`.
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

  /// Memuat file `.env` melalui `flutter_dotenv` saat aplikasi dimulai.
  static Future<void> init({String fileName = '.env'}) async {
    try {
      await dotenv.load(fileName: fileName);
    } catch (_) {
      // Tetap lanjut dalam mode cache lokal bila .env tidak tersedia.
    }
  }

  /// Memuat konfigurasi dari `dotenv` (bila sudah diinisialisasi),
  /// lalu `--dart-define`, lalu fallback membaca file `.env` lokal.
  static SupabaseConfig load({String envFilePath = '.env'}) {
    if (dotenv.isInitialized) {
      final url = dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '';
      final anonKey = dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '';
      if (url.isNotEmpty && anonKey.isNotEmpty) {
        return SupabaseConfig(url: url, anonKey: anonKey);
      }
    }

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
