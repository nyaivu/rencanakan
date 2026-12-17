import '../models/study_schedule.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk mengelola jadwal kuliah, praktikum, dan ujian (`schedules`)
/// dengan dukungan cache lokal dan sinkronisasi Supabase.
class ScheduleRepository {
  ScheduleRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
    bool seedInitialData = true,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient(),
        _seedInitialData = seedInitialData;

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;
  final bool _seedInitialData;

  static const String _schedulesCacheKey = 'schedules_cache';

  Future<List<StudySchedule>> getSchedules({bool preferRemote = true}) async {
    final cachedRaw = await _cacheStore.readList(_schedulesCacheKey);
    var schedules = cachedRaw.map(StudySchedule.fromJson).toList();

    if (schedules.isEmpty && _seedInitialData) {
      schedules = _buildDefaultSchedules();
      await _cacheStore.writeList(
        _schedulesCacheKey,
        schedules.map((s) => s.toJson()).toList(),
      );
    }

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'schedules',
          orderBy: 'start_time.asc',
        );
        final remoteSchedules = remoteRaw.map(StudySchedule.fromJson).toList();
        if (remoteSchedules.isNotEmpty) {
          schedules = remoteSchedules;
          await _cacheStore.writeList(
            _schedulesCacheKey,
            schedules.map((s) => s.toJson()).toList(),
          );
        }
      } catch (_) {
        // Pertahankan cache lokal saat offline.
      }
    }

    schedules.sort((a, b) => a.startTime.compareTo(b.startTime));
    return schedules;
  }

  List<StudySchedule> _buildDefaultSchedules() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      StudySchedule(
        id: 'sched-1',
        userId: 'local-user',
        title: 'Kuliah Pemrograman Mobile',
        courseName: 'Pemrograman Mobile',
        locationLabel: 'Gedung FIK Ruang 302',
        startTime: today.add(Duration(hours: now.hour + 1, minutes: 0)),
        endTime: today.add(Duration(hours: now.hour + 2, minutes: 40)),
        dayOfWeek: now.weekday,
        createdAt: now,
        updatedAt: now,
      ),
      StudySchedule(
        id: 'sched-2',
        userId: 'local-user',
        title: 'Praktikum Basis Data',
        courseName: 'Sistem Basis Data',
        locationLabel: 'Lab Komputer 2',
        startTime: today.add(const Duration(days: 1, hours: 9)),
        endTime: today.add(const Duration(days: 1, hours: 11)),
        dayOfWeek: now.add(const Duration(days: 1)).weekday,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
