import '../models/user_profile.dart';

/// Repository untuk mengelola sesi pengguna, profil, dan status onboarding secara lokal.
class AuthRepository {
  bool _hasSeenOnboarding = false;
  bool _hasActiveSession = false;
  UserProfile? _currentProfile;

  /// Mengambil status apakah pengguna sudah pernah melihat onboarding.
  Future<bool> hasSeenOnboarding() async {
    return _hasSeenOnboarding;
  }

  /// Menyimpan status onboarding secara lokal.
  Future<void> setHasSeenOnboarding(bool value) async {
    _hasSeenOnboarding = value;
  }

  /// Mengecek apakah terdapat sesi login aktif secara lokal.
  Future<bool> hasActiveSession() async {
    return _hasActiveSession;
  }

  /// Menyimpan status sesi aktif secara lokal.
  Future<void> setActiveSession(bool value) async {
    _hasActiveSession = value;
  }

  /// Mengambil profil pengguna yang sedang aktif secara lokal.
  Future<UserProfile?> getCurrentProfile() async {
    return _currentProfile;
  }

  /// Masuk dengan email dan password (validasi lokal/stub sebelum integrasi cloud).
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.length < 6) {
      throw ArgumentError('Email atau password tidak valid.');
    }

    final profile = _currentProfile ??
        UserProfile(
          id: 'local-user',
          name: email.split('@').first,
          email: email.trim(),
        );
    _currentProfile = profile;
    _hasActiveSession = true;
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
    _currentProfile = profile;
    _hasActiveSession = true;
    return profile;
  }

  /// Menghapus sesi aktif pengguna.
  Future<void> signOut() async {
    _hasActiveSession = false;
  }

  /// Memperbarui profil mahasiswa dan aturan asisten secara lokal.
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _currentProfile = profile;
    return profile;
  }
}
