import 'dart:convert';
import 'dart:io';

import '../core/constants/supabase_config.dart';
import '../core/errors/app_exception.dart';

/// Hasil sesi autentikasi dari Supabase Auth (`/auth/v1`).
class SupabaseAuthSession {
  const SupabaseAuthSession({
    required this.userId,
    required this.email,
    this.accessToken,
    this.fullName,
  });

  final String userId;
  final String email;
  final String? accessToken;
  final String? fullName;
}

/// Client REST ringan untuk berkomunikasi dengan Supabase PostgREST, Storage,
/// dan Supabase Auth menggunakan konfigurasi `.env`.
class SupabaseRestClient {
  SupabaseRestClient({SupabaseConfig? config})
      : config = config ?? SupabaseConfig.load();

  final SupabaseConfig config;

  static String? _sessionAccessToken;

  /// Menyimpan atau menghapus JWT access token aktif dari Supabase Auth
  /// agar seluruh request REST & Storage memakai `auth.uid()` yang valid.
  static void setSessionToken(String? token) {
    _sessionAccessToken =
        (token != null && token.trim().isNotEmpty) ? token.trim() : null;
  }

  static String? get sessionToken => _sessionAccessToken;

  bool get isConfigured => config.isConfigured;

  /// Mengambil seluruh baris dari tabel Supabase [table].
  Future<List<Map<String, dynamic>>> fetchTable(
    String table, {
    String? orderBy,
    String? queryFilter,
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final params = <String>[
      if (queryFilter != null && queryFilter.isNotEmpty) queryFilter,
      if (orderBy != null && orderBy.isNotEmpty) 'order=$orderBy',
    ];
    final query = params.isEmpty ? '' : '?${params.join('&')}';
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
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = _extractPostgrestError(body);
        throw AppException(
          'Gagal mengirim data ke $table (HTTP ${response.statusCode})${detail.isNotEmpty ? ': $detail' : '.'}',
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
    String? contentType,
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final file = File(localFilePath);
    if (!await file.exists()) {
      throw const AppException('File lokal tidak ditemukan untuk diunggah.');
    }

    final lower = localFilePath.toLowerCase();
    final resolvedContentType = contentType ??
        (lower.endsWith('.png')
            ? 'image/png'
            : lower.endsWith('.webp')
                ? 'image/webp'
                : 'image/jpeg');

    final bytes = await file.readAsBytes();
    final uri = Uri.parse('${config.url}/storage/v1/object/$bucket/$objectPath');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.postUrl(uri);
      _applyHeaders(request.headers);
      request.headers.set('x-upsert', 'true');
      request.headers.set(HttpHeaders.contentTypeHeader, resolvedContentType);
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

  /// Login menggunakan email & password ke Supabase Auth (`/auth/v1/token`).
  Future<SupabaseAuthSession> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final uri = Uri.parse('${config.url}/auth/v1/token?grant_type=password');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.postUrl(uri);
      request.headers.set('apikey', config.anonKey);
      request.headers.set('Authorization', 'Bearer ${config.anonKey}');
      request.headers.set('Accept', 'application/json');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'email': email.trim(),
        'password': password,
      }));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeJson(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded is Map<String, dynamic>) {
          final user = decoded['user'] as Map?;
          final meta = user?['user_metadata'] as Map?;
          final token = decoded['access_token']?.toString();
          final userId = (user?['id'] ?? '').toString();
          if (token == null || token.isEmpty || userId.isEmpty) {
            throw const AppException(
              'Respons login Supabase tidak lengkap. Coba lagi.',
            );
          }
          setSessionToken(token);
          return SupabaseAuthSession(
            userId: userId,
            email: (user?['email'] ?? email.trim()).toString(),
            accessToken: token,
            fullName: meta?['full_name']?.toString(),
          );
        }
      }

      throw AppException(_extractAuthError(decoded, response.statusCode));
    } on SocketException {
      throw const AppException(
        'Tidak ada koneksi internet untuk validasi login ke Supabase.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Registrasi akun baru ke Supabase Auth (`/auth/v1/signup`).
  Future<SupabaseAuthSession> signUpWithPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!isConfigured) {
      throw const AppException('Konfigurasi Supabase (.env) belum aktif.');
    }

    final uri = Uri.parse('${config.url}/auth/v1/signup');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.postUrl(uri);
      request.headers.set('apikey', config.anonKey);
      request.headers.set('Authorization', 'Bearer ${config.anonKey}');
      request.headers.set('Accept', 'application/json');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'email': email.trim(),
        'password': password,
        'data': {'full_name': fullName.trim()},
      }));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeJson(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded is Map<String, dynamic>) {
          final user = (decoded['user'] as Map?) ?? decoded;
          final token = decoded['access_token']?.toString();
          final userId = (user['id'] ?? '').toString();
          // Supabase mengembalikan identities kosong tanpa error bila email sudah terdaftar
          // saat email confirmation aktif.
          final identities = user['identities'];
          if (identities is List && identities.isEmpty) {
            throw const AppException(
              'Email sudah terdaftar. Silakan gunakan tab Masuk.',
            );
          }
          if (token != null && token.isNotEmpty) {
            setSessionToken(token);
          }
          return SupabaseAuthSession(
            userId: userId,
            email: (user['email'] ?? email.trim()).toString(),
            accessToken: token,
            fullName: fullName.trim(),
          );
        }
      }

      throw AppException(_extractAuthError(decoded, response.statusCode));
    } on SocketException {
      throw const AppException(
        'Tidak ada koneksi internet untuk mendaftar ke Supabase.',
        isNetworkError: true,
      );
    } finally {
      client.close(force: true);
    }
  }

  dynamic _tryDecodeJson(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String _extractPostgrestError(String body) {
    final decoded = _tryDecodeJson(body);
    if (decoded is Map) {
      final msg = (decoded['message'] ?? decoded['error'] ?? decoded['hint'] ?? '')
          .toString()
          .trim();
      if (msg.isNotEmpty) return msg;
    }
    return '';
  }

  String _extractAuthError(dynamic decoded, int statusCode) {
    if (decoded is Map) {
      final raw = (decoded['error_description'] ??
              decoded['msg'] ??
              decoded['message'] ??
              decoded['error'] ??
              '')
          .toString();
      final lower = raw.toLowerCase();
      if (lower.contains('invalid login credentials')) {
        return 'Email atau password salah.';
      }
      if (lower.contains('email not confirmed')) {
        return 'Email belum diverifikasi. Cek kotak masuk Anda terlebih dahulu.';
      }
      if (lower.contains('user already registered')) {
        return 'Email sudah terdaftar. Silakan gunakan tab Masuk.';
      }
      if (raw.isNotEmpty) return raw;
    }
    return 'Autentikasi Supabase gagal (HTTP $statusCode).';
  }

  void _applyHeaders(HttpHeaders headers) {
    headers.set('apikey', config.anonKey);
    headers.set(
      'Authorization',
      'Bearer ${_sessionAccessToken ?? config.anonKey}',
    );
    headers.set('Accept', 'application/json');
  }
}
