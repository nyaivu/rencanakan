import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/utils/attachment_preview.dart';
import '../models/study_task.dart';
import '../providers/context_mode_provider.dart';
import '../providers/task_provider.dart';

/// Layar Action Queue untuk mengelola daftar tugas (CRUD), pencarian/filter,
/// serta urutan prioritas deterministik dengan alasan "kenapa penting sekarang".
class ActionQueueScreen extends StatefulWidget {
  const ActionQueueScreen({super.key});

  @override
  State<ActionQueueScreen> createState() => _ActionQueueScreenState();
}

class _ActionQueueScreenState extends State<ActionQueueScreen> {
  final _searchController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          TaskScope.of(context).loadTasks();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openTaskForm({StudyTask? existing}) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final courseController =
        TextEditingController(text: existing?.courseName ?? '');
    final descController =
        TextEditingController(text: existing?.description ?? '');
    var selectedWeight = existing?.weight ?? 3;
    var selectedDeadline =
        existing?.deadline ?? DateTime.now().add(const Duration(days: 1));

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
                        existing == null ? 'Tambah Tugas Baru' : 'Ubah Tugas',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Judul Tugas *',
                          hintText: 'Contoh: Kumpulkan Laporan Praktikum',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Judul tugas wajib diisi';
                          }
                          if (value.trim().length < 3) {
                            return 'Judul tugas minimal 3 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                          hintText: 'Contoh: Pemrograman Mobile',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Singkat',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: selectedWeight,
                              decoration: const InputDecoration(
                                labelText: 'Bobot (1-5)',
                              ),
                              items: [1, 2, 3, 4, 5]
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w,
                                      child: Text('Bobot $w'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setModalState(() => selectedWeight = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDeadline,
                                  firstDate: DateTime.now()
                                      .subtract(const Duration(days: 30)),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                );
                                if (pickedDate == null) return;
                                setModalState(() {
                                  selectedDeadline = DateTime(
                                    pickedDate.year,
                                    pickedDate.month,
                                    pickedDate.day,
                                    selectedDeadline.hour,
                                    selectedDeadline.minute,
                                  );
                                });
                              },
                              icon: const Icon(Icons.calendar_today_outlined),
                              label: Text(
                                '${selectedDeadline.day}/${selectedDeadline.month}',
                              ),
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
                        child: Text(
                          existing == null ? 'Simpan Tugas' : 'Perbarui Tugas',
                        ),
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
    final taskProvider = TaskScope.of(context);
    if (existing == null) {
      await taskProvider.createTask(
        title: titleController.text,
        courseName: courseController.text,
        description: descController.text,
        deadline: selectedDeadline,
        weight: selectedWeight,
      );
    } else {
      await taskProvider.updateTask(
        existing.copyWith(
          title: titleController.text.trim(),
          courseName: courseController.text.trim(),
          description: descController.text.trim(),
          deadline: selectedDeadline,
          weight: selectedWeight,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = TaskScope.of(context);
    final modeProvider = ContextModeScope.of(context);
    final tasks = taskProvider.filteredTasks(modeProvider.activeMode);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Action Queue'),
        actions: [
          if (taskProvider.pendingSyncCount > 0)
            TextButton.icon(
              onPressed: () async {
                final synced = await taskProvider.syncPending();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      synced > 0
                          ? '$synced tugas berhasil disinkronkan.'
                          : 'Perubahan tetap tersimpan lokal (offline).',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.sync_rounded),
              label: Text('Sync (${taskProvider.pendingSyncCount})'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Tugas'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari judul atau mata kuliah...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: taskProvider.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          taskProvider.setSearchQuery('');
                        },
                      )
                    : null,
              ),
              onChanged: taskProvider.setSearchQuery,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChipItem(
                  label: 'Semua',
                  selected: taskProvider.statusFilter == 'all',
                  onSelected: () => taskProvider.setStatusFilter('all'),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Pending',
                  selected: taskProvider.statusFilter == 'pending',
                  onSelected: () => taskProvider.setStatusFilter('pending'),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Dikerjakan',
                  selected: taskProvider.statusFilter == 'in_progress',
                  onSelected: () => taskProvider.setStatusFilter('in_progress'),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Selesai',
                  selected: taskProvider.statusFilter == 'done',
                  onSelected: () => taskProvider.setStatusFilter('done'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: taskProvider.isLoading && taskProvider.tasks.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : taskProvider.errorMessage != null &&
                        taskProvider.tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline_rounded, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                taskProvider.errorMessage!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => taskProvider.loadTasks(),
                                child: const Text('Muat Ulang'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : tasks.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.task_alt_rounded,
                                    size: 52,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Belum ada tugas sesuai filter',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tambahkan tugas baru atau ubah kata kunci pencarian.',
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => taskProvider.loadTasks(),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                              itemCount: tasks.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final task = tasks[index];
                                return _TaskQueueCard(
                                  task: task,
                                  onTap: () {
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.taskDetail,
                                      arguments: task.id,
                                    );
                                  },
                                  onStatusToggle: () {
                                    final nextStatus =
                                        task.isDone ? 'pending' : 'done';
                                    taskProvider.updateTaskStatus(
                                      task.id,
                                      nextStatus,
                                    );
                                  },
                                  onEdit: () => _openTaskForm(existing: task),
                                  onDelete: () =>
                                      taskProvider.deleteTask(task.id),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _TaskQueueCard extends StatelessWidget {
  const _TaskQueueCard({
    required this.task,
    required this.onTap,
    required this.onStatusToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyTask task;
  final VoidCallback onTap;
  final VoidCallback onStatusToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: task.isDone,
                    onChanged: (_) => onStatusToggle(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration:
                                task.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (task.courseName.isNotEmpty)
                          Text(
                            task.courseName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                task.priorityReason,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(
                    label: Text('Bobot ${task.weight}/5'),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(
                      task.syncStatus == 'pending_sync'
                          ? 'Menunggu Sync'
                          : 'Tersimpan',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (AttachmentPreview.hasAttachment(
                    path: task.localAttachmentPath,
                    imageUrl: task.attachmentUrl,
                  ))
                    ActionChip(
                      avatar: AttachmentPreview(
                        path: task.localAttachmentPath,
                        imageUrl: task.attachmentUrl,
                        size: 20,
                      ),
                      label: const Text('Lihat Foto'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => AttachmentViewerDialog.show(
                        context,
                        localPath: task.localAttachmentPath,
                        imageUrl: task.attachmentUrl,
                        title: task.title,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
