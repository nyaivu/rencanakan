import 'dart:convert';
import 'dart:io';

/// Penyimpanan cache JSON lokal terstruktur untuk mendukung mode offline-first.
class LocalCacheStore {
  LocalCacheStore({Directory? baseDirectory})
      : _baseDirectory = baseDirectory ??
            Directory('${Directory.systemTemp.path}${Platform.pathSeparator}rencanakan_cache');

  final Directory _baseDirectory;
  final Map<String, List<Map<String, dynamic>>> _memoryFallback = {};

  /// Membaca daftar objek JSON dari cache lokal berdasarkan [key].
  Future<List<Map<String, dynamic>>> readList(String key) async {
    try {
      final file = _fileFor(key);
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final list = decoded
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            _memoryFallback[key] = list;
            return list;
          }
        }
      }
    } catch (_) {
      // Fallback ke memori jika disk tidak dapat diakses (mis. environment test).
    }
    return List<Map<String, dynamic>>.from(_memoryFallback[key] ?? const []);
  }

  /// Menulis daftar objek JSON ke cache lokal berdasarkan [key].
  Future<void> writeList(String key, List<Map<String, dynamic>> items) async {
    _memoryFallback[key] = List<Map<String, dynamic>>.from(items);
    try {
      if (!await _baseDirectory.exists()) {
        await _baseDirectory.create(recursive: true);
      }
      final file = _fileFor(key);
      await file.writeAsString(jsonEncode(items));
    } catch (_) {
      // Tetap aman di memori bila filesystem read-only.
    }
  }

  /// Menghapus cache lokal berdasarkan [key].
  Future<void> clear(String key) async {
    _memoryFallback.remove(key);
    try {
      final file = _fileFor(key);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  File _fileFor(String key) {
    final safeKey = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${_baseDirectory.path}${Platform.pathSeparator}$safeKey.json');
  }
}
