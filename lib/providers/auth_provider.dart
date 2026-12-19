import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/uuid_generator.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Provider untuk mengelola state autentikasi, sesi awal, dan konteks waktu lokal.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;
  bool _hasSeenOnboarding = false;
  bool _hasActiveSession = false;
  String _timeContextLabel = '';
  UserProfile? _currentProfile;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get hasActiveSession => _hasActiveSession;
  String get timeContextLabel => _timeContextLabel;
  UserProfile? get currentProfile => _currentProfile;

  void clearMessages() {
    if (_errorMessage == null && _infoMessage == null) return;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();
  }

  /// Menentukan label konteks waktu lokal berdasarkan jam perangkat.
  String resolveLocalTimeContext(DateTime now) {
    final hour = now.hour;
    if (hour >= 4 && hour < 11) {
      return 'Pagi — Siapkan fokus & jadwal kuliah hari ini';
    }
    if (hour >= 11 && hour < 15) {
      return 'Siang — Pantau kelas & tindak lanjut tugas';
    }
    if (hour >= 15 && hour < 19) {
      return 'Sore — Evaluasi progres & rapikan Inbox';
    }
    return 'Malam — Siapkan Pre-Flight & istirahat cukup';
  }

  /// Memuat sesi lokal, status onboarding, dan konteks waktu lokal.
  Future<void> initializeSession() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _timeContextLabel = resolveLocalTimeContext(DateTime.now());
      _hasSeenOnboarding = await _repository.hasSeenOnboarding();
      _hasActiveSession = await _repository.hasActiveSession();
      _currentProfile = await _repository.getCurrentProfile();
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi lokal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menandai onboarding telah dilihat dan menyimpannya secara lokal.
  Future<bool> completeOnboarding() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.setHasSeenOnboarding(true);
      _hasSeenOnboarding = true;
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan status onboarding: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Masuk dengan email dan password.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      _currentProfile = await _repository.signIn(
        email: email,
        password: password,
      );
      _hasActiveSession = true;
      return true;
    } catch (e) {
      _errorMessage = e is AppException ? e.message : 'Gagal masuk: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Daftar akun baru dan simpan preferensi gaya bantuan asisten.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String assistantVerbosity,
    required String assistantTone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      _currentProfile = await _repository.register(
        name: name,
        email: email,
        password: password,
        assistantVerbosity: assistantVerbosity,
        assistantTone: assistantTone,
      );
      _hasActiveSession = await _repository.hasActiveSession();
      if (!_hasActiveSession) {
        _infoMessage =
            'Pendaftaran berhasil. Silakan cek email untuk verifikasi lalu masuk.';
        return false;
      }
      return true;
    } catch (e) {
      _errorMessage = e is AppException ? e.message : 'Gagal mendaftar: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Keluar dari sesi aktif.
  Future<void> signOut() async {
    await _repository.signOut();
    _hasActiveSession = false;
    notifyListeners();
  }

  /// Memperbarui profil mahasiswa, jam aktif/istirahat, dan batas tugas harian.
  Future<bool> updateProfileAndRules({
    required String name,
    required int activeStartHour,
    required int activeEndHour,
    required int maxDailyTasks,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final base = _currentProfile ??
          const UserProfile(
            id: UuidGenerator.defaultLocalUserId,
            name: 'Mahasiswa',
            email: 'mahasiswa@kampus.ac.id',
          );
      final updated = base.copyWith(
        name: name.trim(),
        activeStartHour: activeStartHour,
        activeEndHour: activeEndHour,
        maxDailyTasks: maxDailyTasks,
      );
      _currentProfile = await _repository.updateProfile(updated);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan aturan asisten: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

/// InheritedNotifier untuk menyediakan [AuthProvider] ke pohon widget.
class AuthScope extends InheritedNotifier<AuthProvider> {
  const AuthScope({
    super.key,
    required AuthProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AuthProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
