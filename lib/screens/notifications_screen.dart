import 'package:flutter/material.dart';

import '../providers/notification_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';

/// Layar Pusat Notifikasi Cerdas untuk memantau pengingat terjadwal kontekstual
/// (persiapan sebelum jadwal & tugas mendekati tenggat) serta sinkronisasi status baca.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refresh();
      });
    }
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    await NotificationScope.of(context).loadAll();
  }

  Future<void> _generateContextual() async {
    final taskProvider = TaskScope.of(context);
    final scheduleProvider = ScheduleScope.of(context);
    final notifProvider = NotificationScope.of(context);

    if (taskProvider.tasks.isEmpty) {
      await taskProvider.loadTasks();
    }
    if (scheduleProvider.schedules.isEmpty) {
      await scheduleProvider.loadSchedules();
    }

    final created = await notifProvider.generateContextualNotifications(
      tasks: taskProvider.tasks,
      schedules: scheduleProvider.schedules,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created > 0
              ? '$created pengingat kontekstual baru dijadwalkan.'
              : 'Semua pengingat kontekstual sudah mutakhir.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = NotificationScope.of(context);
    final items = provider.notifications;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          provider.unreadCount > 0
              ? 'Pusat Notifikasi (${provider.unreadCount})'
              : 'Pusat Notifikasi',
        ),
        actions: [
          if (provider.unreadCount > 0)
            TextButton(
              onPressed: provider.markAllAsRead,
              child: const Text('Baca Semua'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generateContextual,
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text('Cek Pengingat'),
      ),
      body: provider.isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null && items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48),
                        const SizedBox(height: 12),
                        Text(provider.errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _refresh,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 52,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Belum ada notifikasi',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Tekan "Cek Pengingat" untuk menjadwalkan notifikasi dari jadwal & tugas aktif.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            color: item.isRead
                                ? null
                                : theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.35),
                            child: ListTile(
                              leading: Icon(
                                item.isRead
                                    ? Icons.notifications_outlined
                                    : Icons.notifications_active_rounded,
                                color: item.isRead
                                    ? theme.colorScheme.onSurfaceVariant
                                    : theme.colorScheme.primary,
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: item.isRead
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${item.message}\nJadwal: ${_formatDateTime(item.scheduledAt)}',
                              ),
                              isThreeLine: true,
                              trailing: item.isRead
                                  ? const Icon(Icons.done_all_rounded, size: 18)
                                  : TextButton(
                                      onPressed: () =>
                                          provider.markAsRead(item.id),
                                      child: const Text('Tandai Baca'),
                                    ),
                              onTap: () {
                                if (!item.isRead) {
                                  provider.markAsRead(item.id);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} $hh:$mm';
  }
}
