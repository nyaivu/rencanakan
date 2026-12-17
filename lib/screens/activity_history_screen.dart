import 'package:flutter/material.dart';

import '../providers/notification_provider.dart';

/// Layar Riwayat & Log Aktivitas untuk memantau jejak tindakan pengguna
/// yang tersimpan di cache lokal dan tersinkronisasi ke Supabase.
class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          NotificationScope.of(context).loadAll();
        }
      });
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'preflight':
        return Icons.checklist_rounded;
      case 'notification':
        return Icons.notifications_active_outlined;
      case 'task':
        return Icons.task_alt_rounded;
      default:
        return Icons.history_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = NotificationScope.of(context);
    final logs = provider.logs;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadAll(),
          ),
        ],
      ),
      body: provider.isLoading && logs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null && logs.isEmpty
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
                          onPressed: () => provider.loadAll(),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : logs.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_toggle_off_rounded,
                              size: 52,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Belum ada riwayat aktivitas',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Aktivitas tugas, briefing, dan persiapan akan tercatat di sini.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => provider.loadAll(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: logs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          return Card(
                            child: ListTile(
                              leading: Icon(_iconForType(log.actionType)),
                              title: Text(log.summary),
                              subtitle: Text(
                                '${log.actionType.toUpperCase()} • ${_formatDateTime(log.createdAt)}',
                              ),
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
