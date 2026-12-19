import 'dart:convert';
import 'dart:io';

import '../core/constants/supabase_config.dart';
import '../core/errors/app_exception.dart';

/// Client REST ringan untuk berkomunikasi dengan Supabase PostgREST menggunakan `.env`.
class SupabaseRestClient {
  SupabaseRestClient({SupabaseConfig? config})
      : config = config ?? SupabaseConfig.load();

  final SupabaseConfig config;

  bool get isConfigured => config.isConfigured;

  /// Mengambil seluruh baris dari tabel Supabase [table].
  Future<List<Map<String, dynamic>>> fetchTable(
    String table, {
    String? orderBy,
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final query = orderBy == null ? '' : '?order=$orderBy';
    final uri = Uri.parse('${config.url}/rest/v1/$table$query');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.getUrl(uri);
      _applyHeaders(request.headers);
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(body);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        return const [];
      }
      throw AppException(
        'Gagal sinkronisasi $table (HTTP ${response.statusCode}).',
        isNetworkError: true,
      );
    } on SocketException {
      throw const AppException(
        'Tidak ada koneksi internet untuk sinkronisasi Supabase.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Melakukan upsert satu baris ke tabel Supabase [table].
  Future<void> upsertRow(String table, Map<String, dynamic> row) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final uri = Uri.parse('${config.url}/rest/v1/$table');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.postUrl(uri);
      _applyHeaders(request.headers);
      request.headers.set('Prefer', 'resolution=merge-duplicates');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(row));
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException(
          'Gagal mengirim data ke $table (HTTP ${response.statusCode}).',
          isNetworkError: true,
        );
      }
    } on SocketException {
      throw const AppException(
        'Offline: perubahan disimpan lokal dan menunggu sinkronisasi.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Menghapus baris berdasarkan [id] di tabel Supabase [table].
  Future<void> deleteRow(String table, String id) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final uri = Uri.parse('${config.url}/rest/v1/$table?id=eq.$id');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.deleteUrl(uri);
      _applyHeaders(request.headers);
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException(
          'Gagal menghapus data di $table (HTTP ${response.statusCode}).',
          isNetworkError: true,
        );
      }
    } on SocketException {
      throw const AppException(
        'Offline: gagal menghapus data di Supabase.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Mengunggah file lokal ke Supabase Storage bucket dan mengembalikan URL publiknya.
  Future<String> uploadFile({
    required String bucket,
    required String objectPath,
    required String localFilePath,
    String contentType = 'image/jpeg',
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final file = File(localFilePath);
    if (!await file.exists()) {
      throw const AppException('File lokal tidak ditemukan untuk diunggah.');
    }

    final bytes = await file.readAsBytes();
    final uri = Uri.parse('${config.url}/storage/v1/object/$bucket/$objectPath');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.postUrl(uri);
      _applyHeaders(request.headers);
      request.headers.set('x-upsert', 'true');
      request.headers.set(HttpHeaders.contentTypeHeader, contentType);
      request.add(bytes);
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return '${config.url}/storage/v1/object/public/$bucket/$objectPath';
      }
      throw AppException(
        'Gagal unggah file ke Storage (HTTP ${response.statusCode}).',
        isNetworkError: true,
      );
    } on SocketException {
      throw const AppException(
        'Offline: lampiran tersimpan lokal dan belum diunggah.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  void _applyHeaders(HttpHeaders headers) {
    headers.set('apikey', config.anonKey);
    headers.set('Authorization', 'Bearer ${config.anonKey}');
    headers.set('Accept', 'application/json');
  }
}
