import '../models/user_profile.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk mengelola sesi pengguna, profil, dan status onboarding
/// secara persisten (cache lokal + sinkronisasi tabel `profiles` Supabase).
class AuthRepository {
  AuthRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient();

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;

  static const String _authCacheKey = 'auth_state_cache';

  Future<Map<String, dynamic>> _readState() async {
    final list = await _cacheStore.readList(_authCacheKey);
    if (list.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(list.first);
  }

  Future<void> _writeState(Map<String, dynamic> state) async {
    await _cacheStore.writeList(_authCacheKey, [state]);
  }

  /// Mengambil status apakah pengguna sudah pernah melihat onboarding.
  Future<bool> hasSeenOnboarding() async {
    final state = await _readState();
    return state['has_seen_onboarding'] == true;
  }

  /// Menyimpan status onboarding secara lokal.
  Future<void> setHasSeenOnboarding(bool value) async {
    final state = await _readState();
    state['has_seen_onboarding'] = value;
    await _writeState(state);
  }

  /// Mengecek apakah terdapat sesi login aktif secara lokal.
  Future<bool> hasActiveSession() async {
    final state = await _readState();
    return state['has_active_session'] == true;
  }

  /// Menyimpan status sesi aktif secara lokal.
  Future<void> setActiveSession(bool value) async {
    final state = await _readState();
    state['has_active_session'] = value;
    await _writeState(state);
  }

  /// Mengambil profil pengguna yang sedang aktif dari cache lokal.
  Future<UserProfile?> getCurrentProfile() async {
    final state = await _readState();
    final rawProfile = state['profile'];
    if (rawProfile is Map) {
      return UserProfile.fromJson(Map<String, dynamic>.from(rawProfile));
    }
    return null;
  }

  /// Masuk dengan email dan password serta menyinkronkan profil ke lokal & Supabase.
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.length < 6) {
      throw ArgumentError('Email atau password tidak valid.');
    }

    final existing = await getCurrentProfile();
    final profile = existing ??
        UserProfile(
          id: 'local-user',
          name: email.split('@').first,
          email: email.trim(),
        );
    await _persistSessionAndProfile(profile, activeSession: true);
    await _syncProfileRemote(profile);
    return profile;
  }

  /// Mendaftar akun baru sekaligus menyimpan profil awal dan gaya bantuan asisten.
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
    required String assistantVerbosity,
    required String assistantTone,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
      throw ArgumentError('Data pendaftaran belum lengkap atau tidak valid.');
    }

    final profile = UserProfile(
      id: 'local-user',
      name: name.trim(),
      email: email.trim(),
      assistantVerbosity: assistantVerbosity,
      assistantTone: assistantTone,
    );
    await _persistSessionAndProfile(profile, activeSession: true);
    await _syncProfileRemote(profile);
    return profile;
  }

  /// Menghapus sesi aktif pengguna.
  Future<void> signOut() async {
    await setActiveSession(false);
  }

  /// Memperbarui profil mahasiswa dan aturan asisten secara lokal & Supabase.
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final state = await _readState();
    state['profile'] = profile.toJson();
    await _writeState(state);
    await _syncProfileRemote(profile);
    return profile;
  }

  Future<void> _persistSessionAndProfile(
    UserProfile profile, {
    required bool activeSession,
  }) async {
    final state = await _readState();
    state['has_active_session'] = activeSession;
    state['profile'] = profile.toJson();
    await _writeState(state);
  }

  Future<void> _syncProfileRemote(UserProfile profile) async {
    if (!_remoteClient.isConfigured) return;
    try {
      await _remoteClient.upsertRow('profiles', profile.toJson());
    } catch (_) {
      // Tetap gunakan cache lokal saat offline atau sebelum UUID auth Supabase aktif.
    }
  }
}
