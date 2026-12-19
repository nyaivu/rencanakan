import '../core/errors/app_exception.dart';
import '../core/utils/uuid_generator.dart';
import '../models/user_profile.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk mengelola sesi pengguna, profil, dan status onboarding
/// dengan validasi Supabase Auth (`/auth/v1`) serta persistensi cache lokal.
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

  /// Mengecek apakah terdapat sesi login aktif dan memulihkan token Supabase Auth.
  Future<bool> hasActiveSession() async {
    final state = await _readState();
    final active = state['has_active_session'] == true;
    final token = state['access_token']?.toString();
    if (active && token != null && token.isNotEmpty) {
      SupabaseRestClient.setSessionToken(token);
    }
    return active;
  }

  /// Menyimpan status sesi aktif secara lokal.
  Future<void> setActiveSession(bool value) async {
    final state = await _readState();
    state['has_active_session'] = value;
    if (!value) {
      state.remove('access_token');
      SupabaseRestClient.setSessionToken(null);
      UuidGenerator.activeUserId = null;
    }
    await _writeState(state);
  }

  /// Mengambil profil pengguna yang sedang aktif dari cache lokal.
  Future<UserProfile?> getCurrentProfile() async {
    final state = await _readState();
    final rawProfile = state['profile'];
    if (rawProfile is Map) {
      final profile = UserProfile.fromJson(Map<String, dynamic>.from(rawProfile));
      UuidGenerator.activeUserId = profile.id;
      return profile;
    }
    return null;
  }

  /// Masuk dengan email & password (divalidasi langsung ke Supabase Auth bila `.env` aktif).
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.length < 6) {
      throw ArgumentError('Email atau password tidak valid.');
    }

    if (_remoteClient.isConfigured) {
      final session = await _remoteClient.signInWithPassword(
        email: email,
        password: password,
      );
      final remoteProfile = await _fetchProfileRemote(session.userId);
      final existing = await getCurrentProfile();

      final UserProfile profile;
      if (remoteProfile != null) {
        profile = remoteProfile;
      } else if (existing != null && existing.id == session.userId) {
        profile = existing.copyWith(email: session.email);
      } else {
        profile = UserProfile(
          id: session.userId.isNotEmpty
              ? session.userId
              : UuidGenerator.defaultLocalUserId,
          name: (session.fullName != null && session.fullName!.isNotEmpty)
              ? session.fullName!
              : session.email.split('@').first,
          email: session.email,
        );
      }

      await _persistSessionAndProfile(
        profile,
        activeSession: true,
        accessToken: session.accessToken,
      );
      if (remoteProfile == null) {
        await _syncProfileRemote(profile);
      }
      return profile;
    }

    final existing = await getCurrentProfile();
    final profile = existing ??
        UserProfile(
          id: UuidGenerator.defaultLocalUserId,
          name: email.split('@').first,
          email: email.trim(),
        );
    await _persistSessionAndProfile(profile, activeSession: true);
    return profile;
  }

  /// Mendaftar akun baru ke Supabase Auth sekaligus menyimpan profil awal.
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

    if (_remoteClient.isConfigured) {
      final session = await _remoteClient.signUpWithPassword(
        email: email,
        password: password,
        fullName: name,
      );

      final profile = UserProfile(
        id: session.userId.isNotEmpty
            ? session.userId
            : UuidGenerator.defaultLocalUserId,
        name: name.trim(),
        email: session.email,
        assistantVerbosity: assistantVerbosity,
        assistantTone: assistantTone,
      );

      final hasToken =
          session.accessToken != null && session.accessToken!.isNotEmpty;
      await _persistSessionAndProfile(
        profile,
        activeSession: hasToken,
        accessToken: session.accessToken,
      );
      if (hasToken) {
        await _syncProfileRemote(profile);
      }
      return profile;
    }

    final profile = UserProfile(
      id: UuidGenerator.defaultLocalUserId,
      name: name.trim(),
      email: email.trim(),
      assistantVerbosity: assistantVerbosity,
      assistantTone: assistantTone,
    );
    await _persistSessionAndProfile(profile, activeSession: true);
    return profile;
  }

  /// Menghapus sesi aktif pengguna dan token Supabase Auth.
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
    String? accessToken,
  }) async {
    final state = await _readState();
    state['has_active_session'] = activeSession;
    state['profile'] = profile.toJson();
    if (activeSession) {
      UuidGenerator.activeUserId = profile.id;
    }
    if (accessToken != null && accessToken.isNotEmpty) {
      state['access_token'] = accessToken;
    }
    await _writeState(state);
  }

  Future<UserProfile?> _fetchProfileRemote(String userId) async {
    if (!_remoteClient.isConfigured || userId.isEmpty) return null;
    try {
      final rows = await _remoteClient.fetchTable(
        'profiles',
        queryFilter: 'id=eq.$userId',
      );
      if (rows.isNotEmpty) {
        return UserProfile.fromJson(rows.first);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _syncProfileRemote(UserProfile profile) async {
    if (!_remoteClient.isConfigured) return;
    try {
      await _remoteClient.upsertRow('profiles', profile.toJson());
    } catch (_) {
      // Tetap gunakan cache lokal bila sinkronisasi profil tertunda.
    }
  }
}
