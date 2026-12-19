import 'package:flutter/material.dart';

import '../core/utils/uuid_generator.dart';
import '../models/study_schedule.dart';
import '../repositories/schedule_repository.dart';

/// Provider untuk mengelola daftar jadwal kuliah, praktikum, dan ujian.
class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider({ScheduleRepository? repository})
      : _repository = repository ?? ScheduleRepository();

  final ScheduleRepository _repository;

  List<StudySchedule> _schedules = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StudySchedule> get schedules => List.unmodifiable(_schedules);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Memuat jadwal dari repository (cache lokal + Supabase).
  Future<void> loadSchedules({bool preferRemote = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _schedules = await _repository.getSchedules(preferRemote: preferRemote);
    } catch (e) {
      _errorMessage = 'Gagal memuat jadwal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menambahkan jadwal baru dengan validasi judul dan rentang waktu.
  Future<bool> createSchedule({
    required String title,
    String courseName = '',
    String locationLabel = '',
    required DateTime startTime,
    required DateTime endTime,
    String? userId,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      _errorMessage = 'Judul jadwal wajib diisi.';
      notifyListeners();
      return false;
    }
    if (!endTime.isAfter(startTime)) {
      _errorMessage = 'Jam selesai harus lebih akhir dari jam mulai.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      final now = DateTime.now();
      final schedule = StudySchedule(
        id: UuidGenerator.v4(),
        userId: userId ?? UuidGenerator.currentUserId(),
        title: trimmedTitle,
        courseName: courseName.trim(),
        locationLabel: locationLabel.trim(),
        startTime: startTime,
        endTime: endTime,
        dayOfWeek: startTime.weekday,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.createSchedule(schedule);
      _schedules = await _repository.getSchedules(preferRemote: false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  /// Menghapus jadwal berdasarkan [id].
  Future<void> deleteSchedule(String id) async {
    await _repository.deleteSchedule(id);
    _schedules = await _repository.getSchedules(preferRemote: false);
    notifyListeners();
  }

  /// Mengambil jadwal terdekat yang belum berakhir.
  StudySchedule? upcomingSchedule({DateTime? now}) {
    final current = now ?? DateTime.now();
    for (final schedule in _schedules) {
      if (schedule.endTime.isAfter(current)) {
        return schedule;
      }
    }
    return null;
  }

  /// Mengambil jadwal untuk hari ini.
  List<StudySchedule> todaySchedules({DateTime? now}) {
    final current = now ?? DateTime.now();
    return _schedules.where((s) {
      return s.startTime.year == current.year &&
          s.startTime.month == current.month &&
          s.startTime.day == current.day;
    }).toList();
  }
}

/// InheritedNotifier untuk menyediakan [ScheduleProvider] ke widget tree.
class ScheduleScope extends InheritedNotifier<ScheduleProvider> {
  const ScheduleScope({
    super.key,
    required ScheduleProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ScheduleProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ScheduleScope>();
    assert(scope != null, 'ScheduleScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
