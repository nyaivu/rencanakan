import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/rules/density_rules.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';

/// Layar Kalender & Linimasa Kepadatan untuk memantau jadwal dan deadline
/// secara harian/mingguan dengan indikator hari padat atau rawan burnout.
class CalendarDensityScreen extends StatefulWidget {
  const CalendarDensityScreen({super.key});

  @override
  State<CalendarDensityScreen> createState() => _CalendarDensityScreenState();
}

class _CalendarDensityScreenState extends State<CalendarDensityScreen> {
  bool _initialized = false;
  bool _isWeeklyView = true;
  int _selectedDayIndex = 0;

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
    await Future.wait([
      ScheduleScope.of(context).loadSchedules(),
      TaskScope.of(context).loadTasks(),
    ]);
  }

  Future<void> _openAddScheduleForm(DateTime baseDate) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final courseController = TextEditingController();
    final locationController = TextEditingController();
    var startTime = TimeOfDay(hour: DateTime.now().hour.clamp(7, 20), minute: 0);
    var durationHours = 2;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tambah Jadwal (${_shortDate(baseDate)})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Jadwal *',
                          hintText: 'Contoh: Kuliah Pemrograman Mobile',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama jadwal wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi / Ruangan',
                          hintText: 'Contoh: Gedung FIK R.302',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: startTime,
                                );
                                if (picked != null) {
                                  setModalState(() => startTime = picked);
                                }
                              },
                              icon: const Icon(Icons.access_time_rounded),
                              label: Text(
                                'Mulai ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: durationHours,
                              decoration: const InputDecoration(
                                labelText: 'Durasi',
                              ),
                              items: [1, 2, 3]
                                  .map(
                                    (h) => DropdownMenuItem(
                                      value: h,
                                      child: Text('$h jam'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setModalState(() => durationHours = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() ?? false) {
                            Navigator.of(sheetContext).pop(true);
                          }
                        },
                        child: const Text('Simpan Jadwal'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (saved != true || !mounted) return;
    final start = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      startTime.hour,
      startTime.minute,
    );
    final end = start.add(Duration(hours: durationHours));
    await ScheduleScope.of(context).createSchedule(
      title: titleController.text,
      courseName: courseController.text,
      locationLabel: locationController.text,
      startTime: start,
      endTime: end,
    );
  }

  Color _levelColor(DensityLevel level, ColorScheme scheme) {
    switch (level) {
      case DensityLevel.rawanBurnout:
        return scheme.error;
      case DensityLevel.padat:
        return Colors.orange.shade700;
      case DensityLevel.sedang:
        return scheme.primary;
      case DensityLevel.ringan:
        return Colors.green.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = ScheduleScope.of(context);
    final taskProvider = TaskScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final isLoading =
        (scheduleProvider.isLoading && scheduleProvider.schedules.isEmpty) ||
            (taskProvider.isLoading && taskProvider.tasks.isEmpty);
    final errorMessage =
        scheduleProvider.errorMessage ?? taskProvider.errorMessage;

    final weekly = DensityRules.buildWeeklySummaries(
      startDate: DateTime.now(),
      schedules: scheduleProvider.schedules,
      tasks: taskProvider.tasks,
    );
    final selectedDay = weekly[_selectedDayIndex.clamp(0, weekly.length - 1)];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Kepadatan'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddScheduleForm(selectedDay.date),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Jadwal'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null &&
                  scheduleProvider.schedules.isEmpty &&
                  taskProvider.tasks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48),
                        const SizedBox(height: 12),
                        Text(errorMessage, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _refresh,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Harian')),
                          ButtonSegment(value: true, label: Text('Mingguan')),
                        ],
                        selected: {_isWeeklyView},
                        onSelectionChanged: (sel) {
                          setState(() => _isWeeklyView = sel.first);
                        },
                      ),
                      const SizedBox(height: 14),
                      if (_isWeeklyView) ...[
                        Text(
                          'Linimasa 7 Hari ke Depan',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 108,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: weekly.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final day = weekly[index];
                              final selected = index == _selectedDayIndex;
                              final badgeColor = _levelColor(day.level, scheme);
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setState(() => _selectedDayIndex = index);
                                },
                                child: Container(
                                  width: 112,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: selected
                                        ? scheme.primaryContainer
                                        : scheme.surface,
                                    border: Border.all(
                                      color: selected
                                          ? scheme.primary
                                          : scheme.outlineVariant,
                                      width: selected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _shortDate(day.date),
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        day.level.label,
                                        style: TextStyle(
                                          color: badgeColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${day.schedules.length} jdw • ${day.tasksDue.length} tgs',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Card(
                        child: ListTile(
                          leading: Icon(
                            selectedDay.level == DensityLevel.rawanBurnout
                                ? Icons.warning_amber_rounded
                                : Icons.calendar_today_rounded,
                            color: _levelColor(selectedDay.level, scheme),
                          ),
                          title: Text(
                            '${_shortDate(selectedDay.date)} • ${selectedDay.level.label}',
                          ),
                          subtitle: Text(selectedDay.summaryText),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Agenda & Tenggat Hari Ini',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (selectedDay.schedules.isEmpty &&
                          selectedDay.tasksDue.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Tidak ada jadwal atau deadline tugas pada tanggal ini.',
                            ),
                          ),
                        )
                      else ...[
                        ...selectedDay.schedules.map(
                          (s) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.schedule_rounded),
                              title: Text(s.title),
                              subtitle: Text(
                                '${_formatTime(s.startTime)} - ${_formatTime(s.endTime)}'
                                '${s.locationLabel.isNotEmpty ? ' • ${s.locationLabel}' : ''}',
                              ),
                              trailing: IconButton(
                                tooltip: 'Hapus jadwal',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => ScheduleScope.of(context)
                                    .deleteSchedule(s.id),
                              ),
                            ),
                          ),
                        ),
                        ...selectedDay.tasksDue.map(
                          (t) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.assignment_late_outlined),
                              title: Text(t.title),
                              subtitle: Text(
                                'Tenggat ${_formatTime(t.deadline)} • Bobot ${t.weight}/5',
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.taskDetail,
                                  arguments: t.id,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  String _shortDate(DateTime d) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return '${days[d.weekday - 1]}, ${d.day}/${d.month}';
  }

  String _formatTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
