import '../core/utils/uuid_generator.dart';
import '../models/activity_log.dart';
import '../models/app_notification.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk mengelola riwayat aktivitas (`activity_logs`)
/// dan notifikasi cerdas (`notifications`) secara offline-first + Supabase.
class NotificationRepository {
  NotificationRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
    bool seedInitialData = true,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient(),
        _seedInitialData = seedInitialData;

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;
  final bool _seedInitialData;

  static const String _logsCacheKey = 'activity_logs_cache';
  static const String _notificationsCacheKey = 'notifications_cache';

  Future<List<ActivityLog>> getActivityLogs({bool preferRemote = true}) async {
    final raw = await _cacheStore.readList(_logsCacheKey);
    var logs = raw.map(ActivityLog.fromJson).toList();

    if (logs.isEmpty && _seedInitialData) {
      logs = _buildDefaultLogs();
      await _cacheStore.writeList(
        _logsCacheKey,
        logs.map((e) => e.toJson()).toList(),
      );
    }

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'activity_logs',
          orderBy: 'created_at.desc',
        );
        final remoteLogs = remoteRaw.map(ActivityLog.fromJson).toList();
        if (remoteLogs.isNotEmpty) {
          logs = remoteLogs;
          await _cacheStore.writeList(
            _logsCacheKey,
            logs.map((e) => e.toJson()).toList(),
          );
        }
      } catch (_) {}
    }

    logs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return logs;
  }

  Future<ActivityLog> addActivityLog(ActivityLog log) async {
    final logs = await getActivityLogs(preferRemote: false);
    final next = [log, ...logs];
    await _cacheStore.writeList(
      _logsCacheKey,
      next.map((e) => e.toJson()).toList(),
    );

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('activity_logs', log.toJson());
      } catch (_) {}
    }
    return log;
  }

  Future<List<AppNotification>> getNotifications({
    bool preferRemote = true,
  }) async {
    final raw = await _cacheStore.readList(_notificationsCacheKey);
    var items = raw.map(AppNotification.fromJson).toList();

    if (items.isEmpty && _seedInitialData) {
      items = _buildDefaultNotifications();
      await _cacheStore.writeList(
        _notificationsCacheKey,
        items.map((e) => e.toJson()).toList(),
      );
    }

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'notifications',
          orderBy: 'scheduled_at.desc',
        );
        final remoteItems = remoteRaw.map(AppNotification.fromJson).toList();
        if (remoteItems.isNotEmpty) {
          items = remoteItems;
          await _cacheStore.writeList(
            _notificationsCacheKey,
            items.map((e) => e.toJson()).toList(),
          );
        }
      } catch (_) {}
    }

    items.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return items;
  }

  Future<void> saveNotification(AppNotification notification) async {
    final items = await getNotifications(preferRemote: false);
    final exists = items.any((n) => n.id == notification.id);
    final next = exists
        ? items.map((n) => n.id == notification.id ? notification : n).toList()
        : [notification, ...items];

    await _cacheStore.writeList(
      _notificationsCacheKey,
      next.map((e) => e.toJson()).toList(),
    );

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('notifications', notification.toJson());
      } catch (_) {}
    }
  }

  Future<void> markAsRead(String id) async {
    final items = await getNotifications(preferRemote: false);
    AppNotification? target;
    final next = items.map((item) {
      if (item.id == id && !item.isRead) {
        target = item.copyWith(isRead: true);
        return target!;
      }
      return item;
    }).toList();

    await _cacheStore.writeList(
      _notificationsCacheKey,
      next.map((e) => e.toJson()).toList(),
    );

    if (target != null && _remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('notifications', target!.toJson());
      } catch (_) {}
    }
  }

  Future<void> markAllAsRead() async {
    final items = await getNotifications(preferRemote: false);
    final next = items.map((item) => item.copyWith(isRead: true)).toList();
    await _cacheStore.writeList(
      _notificationsCacheKey,
      next.map((e) => e.toJson()).toList(),
    );

    if (_remoteClient.isConfigured) {
      for (final item in next) {
        try {
          await _remoteClient.upsertRow('notifications', item.toJson());
        } catch (_) {}
      }
    }
  }

  List<ActivityLog> _buildDefaultLogs() {
    final now = DateTime.now();
    return [
      ActivityLog(
        id: '55555555-5555-4555-8555-000000000001',
        userId: UuidGenerator.defaultLocalUserId,
        actionType: 'briefing',
        summary: 'Membuka Today\'s Briefing & mengecek tugas prioritas.',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      ActivityLog(
        id: '55555555-5555-4555-8555-000000000002',
        userId: UuidGenerator.defaultLocalUserId,
        actionType: 'preflight',
        summary: 'Memeriksa checklist kesiapan kelas hari ini.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }

  List<AppNotification> _buildDefaultNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: '66666666-6666-4666-8666-000000000001',
        userId: UuidGenerator.defaultLocalUserId,
        title: 'Persiapan Pre-Flight Kelas',
        message: 'Cek perlengkapan kuliah dan laptop 30 menit sebelum kelas dimulai.',
        interventionType: 'preflight',
        scheduledAt: now.add(const Duration(minutes: 30)),
        isRead: false,
        createdAt: now,
      ),
      AppNotification(
        id: '66666666-6666-4666-8666-000000000002',
        userId: UuidGenerator.defaultLocalUserId,
        title: 'Pengingat Tugas Mendesak',
        message: 'Ada tugas dengan tenggat hari ini di Action Queue.',
        interventionType: 'deadline',
        scheduledAt: now,
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
    ];
  }
}
