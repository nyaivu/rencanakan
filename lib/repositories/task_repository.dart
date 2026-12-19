import '../core/utils/uuid_generator.dart';
import '../models/study_task.dart';
import '../models/task_step.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository tunggal untuk mengelola tugas (`tasks`) dan sub-langkah (`task_steps`)
/// dengan pola offline-first (cache lokal + sinkronisasi Supabase).
class TaskRepository {
  TaskRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
    bool seedInitialData = true,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient(),
        _seedInitialData = seedInitialData;

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;
  final bool _seedInitialData;

  static const String _tasksCacheKey = 'tasks_cache';
  static const String _stepsCacheKey = 'task_steps_cache';

  bool get isCloudConfigured => _remoteClient.isConfigured;

  /// Mengambil daftar tugas dari cache lokal dan menyinkronkan dengan Supabase bila tersedia.
  Future<List<StudyTask>> getTasks({bool preferRemote = true}) async {
    final cachedRaw = await _cacheStore.readList(_tasksCacheKey);
    var tasks = cachedRaw.map(StudyTask.fromJson).toList();

    if (tasks.isEmpty && _seedInitialData) {
      tasks = _buildDefaultTasks();
      await _saveTasksCache(tasks);
    }

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'tasks',
          orderBy: 'deadline.asc',
        );
        final remoteTasks = remoteRaw.map(StudyTask.fromJson).toList();
        if (remoteTasks.isNotEmpty) {
          final pendingLocal =
              tasks.where((t) => t.syncStatus == 'pending_sync').toList();
          final merged = <String, StudyTask>{
            for (final t in remoteTasks) t.id: t,
            for (final t in pendingLocal) t.id: t,
          };
          tasks = merged.values.toList();
          await _saveTasksCache(tasks);
        }
      } catch (_) {
        // Pertahankan cache lokal saat offline atau gagal koneksi.
      }
    }

    return tasks;
  }

  /// Menyimpan tugas baru ke cache lokal dan mencoba sinkronisasi ke Supabase.
  Future<StudyTask> createTask(StudyTask task) async {
    final tasks = await getTasks(preferRemote: false);
    var saved = task.copyWith(syncStatus: 'pending_sync');

    if (_remoteClient.isConfigured) {
      saved = await _uploadTaskAttachmentIfNeeded(saved);
      try {
        await _remoteClient.upsertRow('tasks', saved.copyWith(syncStatus: 'synced').toJson());
        saved = saved.copyWith(syncStatus: 'synced');
      } catch (_) {
        // Tetap simpan sebagai pending_sync di lokal.
      }
    }

    final updatedList = [saved, ...tasks];
    await _saveTasksCache(updatedList);
    return saved;
  }

  /// Memperbarui tugas yang ada di cache lokal dan mencoba sinkronisasi ke Supabase.
  Future<StudyTask> updateTask(StudyTask task) async {
    final tasks = await getTasks(preferRemote: false);
    var updated = task.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: 'pending_sync',
    );

    if (_remoteClient.isConfigured) {
      updated = await _uploadTaskAttachmentIfNeeded(updated);
      try {
        await _remoteClient.upsertRow(
          'tasks',
          updated.copyWith(syncStatus: 'synced').toJson(),
        );
        updated = updated.copyWith(syncStatus: 'synced');
      } catch (_) {
        // Tetap simpan sebagai pending_sync di lokal.
      }
    }

    final nextList = tasks.map((t) => t.id == updated.id ? updated : t).toList();
    await _saveTasksCache(nextList);
    return updated;
  }

  /// Menghapus tugas berdasarkan [taskId] dari cache lokal dan Supabase.
  Future<void> deleteTask(String taskId) async {
    final tasks = await getTasks(preferRemote: false);
    final nextTasks = tasks.where((t) => t.id != taskId).toList();
    await _saveTasksCache(nextTasks);

    final steps = await _readAllSteps();
    final nextSteps = steps.where((s) => s.taskId != taskId).toList();
    await _saveStepsCache(nextSteps);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.deleteRow('tasks', taskId);
      } catch (_) {
        // Penghapusan lokal tetap dipertahankan.
      }
    }
  }

  /// Mengambil daftar sub-step untuk tugas [taskId].
  Future<List<TaskStep>> getStepsForTask(String taskId) async {
    var allSteps = await _readAllSteps();
    if (allSteps.isEmpty && _seedInitialData) {
      allSteps = _buildDefaultSteps();
      await _saveStepsCache(allSteps);
    }

    final filtered = allSteps.where((s) => s.taskId == taskId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return filtered;
  }

  /// Menambahkan sub-step baru pada tugas [taskId].
  Future<TaskStep> addStep({
    required String taskId,
    required String title,
  }) async {
    final allSteps = await _readAllSteps();
    final existing = allSteps.where((s) => s.taskId == taskId).toList();
    final nextOrder = existing.isEmpty
        ? 1
        : existing.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

    final step = TaskStep(
      id: UuidGenerator.v4(),
      taskId: taskId,
      title: title.trim(),
      isCompleted: false,
      sortOrder: nextOrder,
      createdAt: DateTime.now(),
    );

    allSteps.add(step);
    await _saveStepsCache(allSteps);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('task_steps', step.toJson());
      } catch (_) {}
    }

    return step;
  }

  /// Mengubah status centang sub-step [stepId].
  Future<void> toggleStep(String stepId) async {
    final allSteps = await _readAllSteps();
    TaskStep? target;
    final nextSteps = allSteps.map((step) {
      if (step.id == stepId) {
        target = step.copyWith(isCompleted: !step.isCompleted);
        return target!;
      }
      return step;
    }).toList();

    await _saveStepsCache(nextSteps);
    if (target != null && _remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('task_steps', target!.toJson());
      } catch (_) {}
    }
  }

  /// Menghapus sub-step [stepId].
  Future<void> deleteStep(String stepId) async {
    final allSteps = await _readAllSteps();
    final nextSteps = allSteps.where((s) => s.id != stepId).toList();
    await _saveStepsCache(nextSteps);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.deleteRow('task_steps', stepId);
      } catch (_) {}
    }
  }

  /// Menyinkronkan seluruh tugas berstatus `pending_sync` ke Supabase.
  Future<int> syncPendingTasks() async {
    if (!_remoteClient.isConfigured) return 0;
    final tasks = await getTasks(preferRemote: false);
    var syncedCount = 0;
    final updated = <StudyTask>[];

    for (final task in tasks) {
      if (task.syncStatus == 'pending_sync') {
        try {
          final syncedTask = task.copyWith(syncStatus: 'synced');
          await _remoteClient.upsertRow('tasks', syncedTask.toJson());
          updated.add(syncedTask);
          syncedCount++;
        } catch (_) {
          updated.add(task);
        }
      } else {
        updated.add(task);
      }
    }

    await _saveTasksCache(updated);
    return syncedCount;
  }

  Future<StudyTask> _uploadTaskAttachmentIfNeeded(StudyTask task) async {
    final path = task.localAttachmentPath;
    if (path == null || path.isEmpty || path.startsWith('local://')) {
      return task;
    }
    if (task.attachmentUrl != null && task.attachmentUrl!.startsWith('http')) {
      return task;
    }
    try {
      final url = await _remoteClient.uploadFile(
        bucket: 'attachments',
        objectPath: 'tasks/${task.id}.jpg',
        localFilePath: path,
      );
      return task.copyWith(attachmentUrl: url);
    } catch (_) {
      return task;
    }
  }

  Future<List<TaskStep>> _readAllSteps() async {
    final raw = await _cacheStore.readList(_stepsCacheKey);
    return raw.map(TaskStep.fromJson).toList();
  }

  Future<void> _saveTasksCache(List<StudyTask> tasks) async {
    await _cacheStore.writeList(
      _tasksCacheKey,
      tasks.map((t) => t.toJson()).toList(),
    );
  }

  Future<void> _saveStepsCache(List<TaskStep> steps) async {
    await _cacheStore.writeList(
      _stepsCacheKey,
      steps.map((s) => s.toJson()).toList(),
    );
  }

  List<StudyTask> _buildDefaultTasks() {
    final now = DateTime.now();
    return [
      StudyTask(
        id: '11111111-1111-4111-8111-000000000001',
        userId: UuidGenerator.defaultLocalUserId,
        title: 'Kumpulkan Laporan Praktikum Mobile',
        courseName: 'Pemrograman Mobile',
        description: 'Pastikan screenshot hasil build dan ringkasan arsitektur sudah dilampirkan.',
        deadline: now.add(const Duration(hours: 5)),
        weight: 5,
        status: 'in_progress',
        syncStatus: 'synced',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      StudyTask(
        id: '11111111-1111-4111-8111-000000000002',
        userId: UuidGenerator.defaultLocalUserId,
        title: 'Latihan Soal Kuis Basis Data',
        courseName: 'Sistem Basis Data',
        description: 'Fokus pada normalisasi 3NF dan optimasi query join.',
        deadline: now.add(const Duration(hours: 20)),
        weight: 4,
        status: 'pending',
        syncStatus: 'synced',
        createdAt: now.subtract(const Duration(hours: 12)),
        updatedAt: now,
      ),
      StudyTask(
        id: '11111111-1111-4111-8111-000000000003',
        userId: UuidGenerator.defaultLocalUserId,
        title: 'Ringkas Slide Rekayasa Perangkat Lunak',
        courseName: 'RPL',
        description: 'Buat poin utama diagram sequence dan use case.',
        deadline: now.add(const Duration(days: 3)),
        weight: 2,
        status: 'pending',
        syncStatus: 'synced',
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now,
      ),
    ];
  }

  List<TaskStep> _buildDefaultSteps() {
    final now = DateTime.now();
    return [
      TaskStep(
        id: '22222222-2222-4222-8222-000000000001',
        taskId: '11111111-1111-4111-8111-000000000001',
        title: 'Cek format penamaan file PDF',
        isCompleted: true,
        sortOrder: 1,
        createdAt: now,
      ),
      TaskStep(
        id: '22222222-2222-4222-8222-000000000002',
        taskId: '11111111-1111-4111-8111-000000000001',
        title: 'Lampirkan screenshot layar utama',
        isCompleted: false,
        sortOrder: 2,
        createdAt: now,
      ),
      TaskStep(
        id: '22222222-2222-4222-8222-000000000003',
        taskId: '11111111-1111-4111-8111-000000000002',
        title: 'Kerjakan 5 soal latihan SQL Join',
        isCompleted: false,
        sortOrder: 1,
        createdAt: now,
      ),
    ];
  }
}
