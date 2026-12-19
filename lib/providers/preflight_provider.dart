import 'package:flutter/material.dart';

import '../core/utils/uuid_generator.dart';
import '../models/preflight_item.dart';
import '../repositories/preflight_repository.dart';

/// Provider untuk mengelola checklist kesiapan pra-berangkat (Pre-Flight)
/// per jenis kegiatan (`kelas`, `praktikum`, `ujian`) serta estimasi lokasi.
class PreflightProvider extends ChangeNotifier {
  PreflightProvider({PreflightRepository? repository})
      : _repository = repository ?? PreflightRepository();

  final PreflightRepository _repository;

  List<PreflightItem> _items = [];
  String _selectedCategory = 'kelas';
  bool _locationEnabled = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<PreflightItem> get items => List.unmodifiable(_items);
  String get selectedCategory => _selectedCategory;
  bool get locationEnabled => _locationEnabled;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<PreflightItem> get filteredItems => _items
      .where((item) => item.category == _selectedCategory)
      .toList();

  double get readinessProgress {
    final current = filteredItems;
    if (current.isEmpty) return 0;
    final checked = current.where((item) => item.isChecked).length;
    return checked / current.length;
  }

  /// Estimasi waktu perjalanan & persiapan (menit) saat fitur lokasi diaktifkan.
  int get estimatedMinutes {
    if (!_locationEnabled) return 0;
    switch (_selectedCategory) {
      case 'ujian':
        return 35;
      case 'praktikum':
        return 25;
      default:
        return 20;
    }
  }

  String get departureAdvice {
    if (!_locationEnabled) {
      return 'Aktifkan estimasi lokasi untuk saran waktu berangkat.';
    }
    switch (_selectedCategory) {
      case 'ujian':
        return 'Berangkat minimal 35 menit lebih awal untuk verifikasi ruang ujian.';
      case 'praktikum':
        return 'Berangkat 25 menit lebih awal agar siap sebelum sesi lab dimulai.';
      default:
        return 'Berangkat 20 menit lebih awal menuju gedung kuliah.';
    }
  }

  Future<void> loadItems({bool preferRemote = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.getItems(preferRemote: preferRemote);
    } catch (e) {
      _errorMessage = 'Gagal memuat checklist persiapan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setLocationEnabled(bool enabled) {
    if (_locationEnabled == enabled) return;
    _locationEnabled = enabled;
    notifyListeners();
  }

  Future<bool> addItem(String itemName) async {
    final trimmed = itemName.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Nama item perlengkapan wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      final now = DateTime.now();
      final item = PreflightItem(
        id: UuidGenerator.v4(),
        userId: UuidGenerator.currentUserId(),
        category: _selectedCategory,
        itemName: trimmed,
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.addItem(item);
      _items = await _repository.getItems(preferRemote: false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah item: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleItem(String id) async {
    await _repository.toggleItem(id);
    _items = await _repository.getItems(preferRemote: false);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    await _repository.deleteItem(id);
    _items = await _repository.getItems(preferRemote: false);
    notifyListeners();
  }
}

/// InheritedNotifier untuk menyediakan [PreflightProvider] ke widget tree.
class PreflightScope extends InheritedNotifier<PreflightProvider> {
  const PreflightScope({
    super.key,
    required PreflightProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static PreflightProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PreflightScope>();
    assert(scope != null, 'PreflightScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
