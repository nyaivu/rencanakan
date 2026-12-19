import 'dart:math';

/// Generator UUID v4 dan UUID deterministik berbasis nama agar seluruh ID lokal
/// selaras dengan kolom `UUID` pada skema PostgreSQL/Supabase.
class UuidGenerator {
  UuidGenerator._();

  static const String defaultLocalUserId =
      '00000000-0000-4000-8000-000000000001';

  /// ID pengguna aktif dari Supabase Auth (`auth.uid()`), atau null saat offline.
  static String? activeUserId;

  static String currentUserId() => activeUserId ?? defaultLocalUserId;

  static final Random _random = Random.secure();

  /// Menghasilkan UUID v4 acak (`xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx`).
  static String v4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // Versi 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // Varian RFC 4122
    return _formatUuid(bytes);
  }

  /// Menghasilkan UUID deterministik dari [seed] (untuk deduplikasi notifikasi).
  static String deterministicFromSeed(String seed) {
    final bytes = List<int>.filled(16, 0);
    for (var i = 0; i < seed.length; i++) {
      final code = seed.codeUnitAt(i);
      bytes[i % 16] = (bytes[i % 16] * 31 + code + i) & 0xff;
    }
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    return _formatUuid(bytes);
  }

  static String _formatUuid(List<int> bytes) {
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }
}
