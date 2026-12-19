import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/rules/task_priority_rules.dart';
import '../core/utils/attachment_preview.dart';
import '../core/utils/media_picker_helper.dart';
import '../models/study_task.dart';
import '../providers/context_mode_provider.dart';
import '../providers/task_provider.dart';

/// Layar Detail Tugas & Panduan Eksekusi untuk mengelola sub-step (`task_steps`),
/// catatan pendukung, serta lampiran foto dari kamera atau galeri.
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, this.taskId});

  final String? taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _stepController = TextEditingController();
  final _notesController = TextEditingController();
  String? _resolvedTaskId;
  bool _loadedSteps = false;
  bool _notesInitialized = false;
  bool _isPickingPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final taskProvider = TaskScope.of(context);

    final candidateId =
        widget.taskId ?? (routeArg is String ? routeArg : null);
    if (candidateId != null) {
      _resolvedTaskId = candidateId;
    } else if (taskProvider.tasks.isNotEmpty) {
      _resolvedTaskId = taskProvider.tasks.first.id;
    }

    if (!_loadedSteps && _resolvedTaskId != null) {
      _loadedSteps = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _resolvedTaskId != null) {
          taskProvider.loadSteps(_resolvedTaskId!);
        }
      });
    }
  }

  @override
  void dispose() {
    _stepController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addStep(TaskProvider provider, String taskId) async {
    final title = _stepController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama sub-step terlebih dahulu.')),
      );
      return;
    }

    final ok = await provider.addStep(taskId: taskId, title: title);
    if (!mounted) return;
    if (ok) {
      _stepController.clear();
    }
  }

  Future<void> _attachPhoto(
    TaskProvider provider,
    StudyTask task,
    ImageSource source,
  ) async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);

    try {
      final localPath = await MediaPickerHelper.pickImage(source);
      if (!mounted || localPath == null) return;

      final ok = await provider.attachTaskPhoto(task.id, localPath: localPath);
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Foto kamera berhasil dilampirkan.'
                  : 'Foto galeri berhasil dilampirkan.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = TaskScope.of(context);
    final modeProvider = ContextModeScope.of(context);
    final theme = Theme.of(context);

    final task = _resolvedTaskId != null
        ? taskProvider.findById(_resolvedTaskId!)
        : (taskProvider.tasks.isNotEmpty ? taskProvider.tasks.first : null);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tugas')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Tugas tidak ditemukan atau belum dimuat.'),
          ),
        ),
      );
    }

    if (!_notesInitialized) {
      _notesInitialized = true;
      _notesController.text = task.description;
    }

    final steps = taskProvider.stepsFor(task.id);
    final completedCount = steps.where((s) => s.isCompleted).length;
    final priorityReason = TaskPriorityRules.buildPriorityReason(
      task,
      mode: modeProvider.activeMode,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: task.status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(
                  value: 'in_progress',
                  child: Text('Dikerjakan'),
                ),
                DropdownMenuItem(value: 'done', child: Text('Selesai')),
              ],
              onChanged: (value) {
                if (value != null) {
                  taskProvider.updateTaskStatus(task.id, value);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: theme.textTheme.titleLarge),
                  if (task.courseName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.courseName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    priorityReason,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Sub-Step Eksekusi', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                '$completedCount/${steps.length} selesai',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (steps.isNotEmpty)
            LinearProgressIndicator(
              value: completedCount / steps.length,
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _stepController,
                  decoration: const InputDecoration(
                    hintText: 'Tambah langkah kecil...',
                  ),
                  onSubmitted: (_) => _addStep(taskProvider, task.id),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => _addStep(taskProvider, task.id),
                child: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (steps.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Belum ada sub-step. Pecah tugas menjadi langkah kecil agar lebih mudah dimulai.',
                ),
              ),
            )
          else
            ...steps.map(
              (step) => Card(
                child: ListTile(
                  leading: Checkbox(
                    value: step.isCompleted,
                    onChanged: (_) =>
                        taskProvider.toggleStep(task.id, step.id),
                  ),
                  title: Text(
                    step.title,
                    style: TextStyle(
                      decoration:
                          step.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () =>
                        taskProvider.deleteStep(task.id, step.id),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Catatan Pendukung', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Tulis referensi, poin dosen, atau progres terakhir...',
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () async {
                final ok = await taskProvider.saveTaskNotes(
                  task.id,
                  _notesController.text,
                );
                if (!context.mounted) return;
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Catatan pendukung disimpan.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Catatan'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Lampiran Foto', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPickingPhoto
                      ? null
                      : () => _attachPhoto(
                            taskProvider,
                            task,
                            ImageSource.camera,
                          ),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPickingPhoto
                      ? null
                      : () => _attachPhoto(
                            taskProvider,
                            task,
                            ImageSource.gallery,
                          ),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          if (AttachmentPreview.hasAttachment(
            path: task.localAttachmentPath,
            imageUrl: task.attachmentUrl,
          )) ...[
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                onTap: () => AttachmentViewerDialog.show(
                  context,
                  localPath: task.localAttachmentPath,
                  imageUrl: task.attachmentUrl,
                  title: task.title,
                ),
                leading: AttachmentPreview(
                  path: task.localAttachmentPath,
                  imageUrl: task.attachmentUrl,
                ),
                title: const Text('Foto terlampir'),
                subtitle: Text(
                  task.attachmentUrl != null &&
                          task.attachmentUrl!.startsWith('http')
                      ? 'Ketuk untuk melihat foto (tersinkron cloud)'
                      : 'Ketuk untuk melihat foto (tersimpan lokal)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Lihat foto',
                      icon: const Icon(Icons.open_in_full_rounded),
                      onPressed: () => AttachmentViewerDialog.show(
                        context,
                        localPath: task.localAttachmentPath,
                        imageUrl: task.attachmentUrl,
                        title: task.title,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus lampiran',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        taskProvider.updateTask(
                          task.copyWith(
                            clearLocalAttachmentPath: true,
                            clearAttachmentUrl: true,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
