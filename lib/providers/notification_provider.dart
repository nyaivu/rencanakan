import 'package:flutter/material.dart';

import '../core/utils/uuid_generator.dart';
import '../models/activity_log.dart';
import '../models/app_notification.dart';
import '../models/study_schedule.dart';
import '../models/study_task.dart';
import '../repositories/notification_repository.dart';

/// Provider untuk mengelola riwayat aktivitas (`activity_logs`)
/// dan pusat notifikasi terjadwal kontekstual (`notifications`).
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository();

  final NotificationRepository _repository;

  List<ActivityLog> _logs = [];
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ActivityLog> get logs => List.unmodifiable(_logs);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadAll({bool preferRemote = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getActivityLogs(preferRemote: preferRemote),
        _repository.getNotifications(preferRemote: preferRemote),
      ]);
      _logs = results[0] as List<ActivityLog>;
      _notifications = results[1] as List<AppNotification>;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat & notifikasi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logActivity({
    required String actionType,
    required String summary,
    String? relatedId,
  }) async {
    final now = DateTime.now();
    final log = ActivityLog(
      id: UuidGenerator.v4(),
      userId: UuidGenerator.currentUserId(),
      actionType: actionType,
      summary: summary,
      relatedId: relatedId,
      createdAt: now,
    );
    await _repository.addActivityLog(log);
    _logs = await _repository.getActivityLogs(preferRemote: false);
    notifyListeners();
  }

  /// Menjadwalkan notifikasi lokal kontekstual dari jadwal terdekat dan tugas mendesak.
  Future<int> generateContextualNotifications({
    required List<StudyTask> tasks,
    required List<StudySchedule> schedules,
  }) async {
    final now = DateTime.now();
    var createdCount = 0;

    for (final schedule in schedules) {
      final minsUntil = schedule.startTime.difference(now).inMinutes;
      if (minsUntil > 0 && minsUntil <= 180) {
        final notifId =
            UuidGenerator.deterministicFromSeed('notif-sched-${schedule.id}');
        if (!_notifications.any((n) => n.id == notifId)) {
          await _repository.saveNotification(
            AppNotification(
              id: notifId,
              userId: UuidGenerator.currentUserId(),
              title: 'Persiapan: ${schedule.title}',
              message:
                  'Jadwal dimulai dalam $minsUntil menit. Cek Pre-Flight sebelum berangkat.',
              interventionType: 'preflight',
              scheduledAt: schedule.startTime.subtract(
                const Duration(minutes: 30),
              ),
              createdAt: now,
            ),
          );
          createdCount++;
        }
      }
    }

    for (final task in tasks.where((t) => !t.isDone)) {
      final hoursLeft = task.deadline.difference(now).inHours;
      if (hoursLeft <= 24) {
        final notifId =
            UuidGenerator.deterministicFromSeed('notif-task-${task.id}');
        if (!_notifications.any((n) => n.id == notifId)) {
          await _repository.saveNotification(
            AppNotification(
              id: notifId,
              userId: UuidGenerator.currentUserId(),
              title: 'Tindak Lanjut: ${task.title}',
              message: hoursLeft < 0
                  ? 'Tugas sudah melewati tenggat. Segera selesaikan atau atur ulang.'
                  : 'Tenggat kurang dari ${hoursLeft + 1} jam lagi.',
              interventionType: 'deadline',
              scheduledAt: now,
              createdAt: now,
            ),
          );
          createdCount++;
        }
      }
    }

    if (createdCount > 0) {
      await logActivity(
        actionType: 'notification',
        summary: 'Membuat $createdCount pengingat kontekstual baru.',
      );
      _notifications = await _repository.getNotifications(preferRemote: false);
      notifyListeners();
    }
    return createdCount;
  }

  Future<void> markAsRead(String id) async {
    await _repository.markAsRead(id);
    _notifications = await _repository.getNotifications(preferRemote: false);
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
    _notifications = await _repository.getNotifications(preferRemote: false);
    notifyListeners();
  }
}

/// InheritedNotifier untuk menyediakan [NotificationProvider] ke widget tree.
class NotificationScope extends InheritedNotifier<NotificationProvider> {
  const NotificationScope({
    super.key,
    required NotificationProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static NotificationProvider of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<NotificationScope>();
    assert(scope != null, 'NotificationScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
