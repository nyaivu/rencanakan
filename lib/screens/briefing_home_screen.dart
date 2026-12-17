import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/rules/context_mode_rules.dart';
import '../models/study_schedule.dart';
import '../models/study_task.dart';
import '../providers/auth_provider.dart';
import '../providers/context_mode_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';

/// Layar Beranda Asisten (Today's Briefing) yang merangkum situasi hari ini,
/// jadwal terdekat, tugas paling mendesak, dan satu saran langkah berikutnya.
class BriefingHomeScreen extends StatefulWidget {
  const BriefingHomeScreen({super.key});

  @override
  State<BriefingHomeScreen> createState() => _BriefingHomeScreenState();
}

class _BriefingHomeScreenState extends State<BriefingHomeScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshData();
      });
    }
  }

  Future<void> _refreshData() async {
    if (!mounted) return;
    final taskProvider = TaskScope.of(context);
    final scheduleProvider = ScheduleScope.of(context);
    await Future.wait([
      taskProvider.loadTasks(),
      scheduleProvider.loadSchedules(),
    ]);
  }

  String _nextStepSuggestion({
    required ContextMode mode,
    required StudyTask? topTask,
    required StudySchedule? upcoming,
  }) {
    if (mode == ContextMode.restAntiBurnout) {
      return 'Fokus pada maksimal 1–2 tugas inti saja hari ini, lalu ambil jeda istirahat.';
    }
    if (upcoming != null &&
        upcoming.startTime.difference(DateTime.now()).inMinutes <= 90) {
      return 'Siapkan perlengkapan untuk "${upcoming.title}" di ${upcoming.locationLabel.isEmpty ? "lokasi kuliah" : upcoming.locationLabel}.';
    }
    if (topTask != null) {
      return 'Mulai kerjakan "${topTask.title}" selama 25 menit untuk menjaga progres.';
    }
    return 'Semua tugas utama beres. Gunakan Quick Capture bila ada instruksi baru.';
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = TaskScope.of(context);
    final scheduleProvider = ScheduleScope.of(context);
    final modeProvider = ContextModeScope.of(context);
    final authProvider = AuthScope.of(context);
    final theme = Theme.of(context);

    final isLoading =
        (taskProvider.isLoading && taskProvider.tasks.isEmpty) ||
            (scheduleProvider.isLoading && scheduleProvider.schedules.isEmpty);
    final errorMessage =
        taskProvider.errorMessage ?? scheduleProvider.errorMessage;

    final activeMode = modeProvider.activeMode;
    final prioritized = taskProvider.prioritizedTasks(
      activeMode,
      maxItems: modeProvider.suggestedTaskLimit,
    );
    final activeTasks = prioritized.where((t) => !t.isDone).toList();
    final topTask = activeTasks.isNotEmpty ? activeTasks.first : null;
    final upcoming = scheduleProvider.upcomingSchedule();
    final profile = authProvider.currentProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Briefing"),
        actions: [
          IconButton(
            tooltip: 'Mode Situasi',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.contextMode);
            },
          ),
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null && taskProvider.tasks.isEmpty
              ? _ErrorStateView(
                  message: errorMessage,
                  onRetry: _refreshData,
                )
              : RefreshIndicator(
                  onRefresh: _refreshData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _SituationSummaryCard(
                        mode: activeMode,
                        activeTaskCount: activeTasks.length,
                        workloadLabel: profile?.workloadIndicator(
                              activeTasks.length,
                            ) ??
                            '${activeTasks.length} tugas aktif',
                        pendingSyncCount: taskProvider.pendingSyncCount,
                        isCloudConfigured: taskProvider.isCloudConfigured,
                      ),
                      const SizedBox(height: 12),
                      _NextSuggestionCard(
                        suggestion: _nextStepSuggestion(
                          mode: activeMode,
                          topTask: topTask,
                          upcoming: upcoming,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Jadwal Terdekat',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (upcoming == null)
                        const Card(
                          child: ListTile(
                            leading: Icon(Icons.event_available_outlined),
                            title: Text('Tidak ada jadwal mendesak'),
                            subtitle: Text(
                              'Kamu punya ruang fokus untuk menyelesaikan tugas prioritas.',
                            ),
                          ),
                        )
                      else
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.schedule_rounded),
                            title: Text(upcoming.title),
                            subtitle: Text(
                              '${_formatTime(upcoming.startTime)} - ${_formatTime(upcoming.endTime)}'
                              '${upcoming.locationLabel.isNotEmpty ? ' • ${upcoming.locationLabel}' : ''}',
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'Tugas Paling Mendesak',
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.actionQueue);
                            },
                            child: const Text('Lihat Semua'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (topTask == null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 40,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                const Text('Belum ada tugas mendesak saat ini.'),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.actionQueue);
                                  },
                                  icon: const Icon(Icons.add_task_rounded),
                                  label: const Text('Buka Action Queue'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.taskDetail,
                                arguments: topTask.id,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text('Bobot ${topTask.weight}/5'),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 8),
                                      if (topTask.courseName.isNotEmpty)
                                        Expanded(
                                          child: Text(
                                            topTask.courseName,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    topTask.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Kenapa penting sekarang: ${topTask.priorityReason}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.playlist_add_check_rounded),
                            label: const Text('Action Queue'),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.actionQueue),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.bolt_rounded),
                            label: const Text('Quick Capture'),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.quickCapture),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.inbox_outlined),
                            label: const Text('Inbox'),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.inbox),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.settings_outlined),
                            label: const Text('Pengaturan'),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.settingsPrivacy),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }

  String _formatTime(DateTime time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class _SituationSummaryCard extends StatelessWidget {
  const _SituationSummaryCard({
    required this.mode,
    required this.activeTaskCount,
    required this.workloadLabel,
    required this.pendingSyncCount,
    required this.isCloudConfigured,
  });

  final ContextMode mode;
  final int activeTaskCount;
  final String workloadLabel;
  final int pendingSyncCount;
  final bool isCloudConfigured;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assistant_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Situasi: ${mode.label}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              mode.priorityRule,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  label: Text('Beban: $workloadLabel'),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    isCloudConfigured
                        ? (pendingSyncCount > 0
                            ? '$pendingSyncCount menunggu sync'
                            : 'Supabase tersinkron')
                        : 'Mode Cache Lokal',
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextSuggestionCard extends StatelessWidget {
  const _NextSuggestionCard({required this.suggestion});

  final String suggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: ListTile(
        leading: Icon(
          Icons.lightbulb_outline_rounded,
          color: theme.colorScheme.primary,
        ),
        title: const Text('Saran Langkah Berikutnya'),
        subtitle: Text(suggestion),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
