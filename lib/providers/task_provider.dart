import 'package:flutter/material.dart';

import '../core/rules/context_mode_rules.dart';
import '../core/rules/task_priority_rules.dart';
import '../core/utils/uuid_generator.dart';
import '../models/study_task.dart';
import '../models/task_step.dart';
import '../repositories/task_repository.dart';

/// Provider untuk mengelola daftar tugas (Action Queue), prioritas deterministik,
/// sub-step eksekusi, catatan pendukung, dan lampiran foto.
class TaskProvider extends ChangeNotifier {
  TaskProvider({TaskRepository? repository})
      : _repository = repository ?? TaskRepository();

  final TaskRepository _repository;

  List<StudyTask> _tasks = [];
  final Map<String, List<TaskStep>> _stepsByTaskId = {};
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'all';

  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  bool get isCloudConfigured => _repository.isCloudConfigured;
  int get pendingSyncCount =>
      _tasks.where((t) => t.syncStatus == 'pending_sync').length;

  /// Mengambil daftar sub-step untuk tugas tertentu.
  List<TaskStep> stepsFor(String taskId) {
    return List.unmodifiable(_stepsByTaskId[taskId] ?? const []);
  }

  /// Mencari tugas berdasarkan [taskId].
  StudyTask? findById(String taskId) {
    for (final task in _tasks) {
      if (task.id == taskId) return task;
    }
    return null;
  }

  /// Memuat seluruh tugas dari repository (cache lokal + sinkronisasi Supabase).
  Future<void> loadTasks({bool preferRemote = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks(preferRemote: preferRemote);
    } catch (e) {
      _errorMessage = 'Gagal memuat tugas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengembalikan daftar tugas terurut deterministik dengan alasan prioritasnya.
  List<StudyTask> prioritizedTasks(
    ContextMode mode, {
    int? maxItems,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final sorted = TaskPriorityRules.sortTasks(_tasks, mode: mode, now: current)
        .map(
          (t) => t.copyWith(
            priorityReason: TaskPriorityRules.buildPriorityReason(
              t,
              mode: mode,
              now: current,
            ),
          ),
        )
        .toList();

    if (maxItems != null && sorted.length > maxItems) {
      return sorted.take(maxItems).toList();
    }
    return sorted;
  }

  /// Mengembalikan tugas yang telah difilter pencarian/status lalu diurutkan sesuai [mode].
  List<StudyTask> filteredTasks(ContextMode mode, {DateTime? now}) {
    final query = _searchQuery.trim().toLowerCase();
    final allSorted = prioritizedTasks(mode, now: now);

    return allSorted.where((task) {
      final matchesStatus =
          _statusFilter == 'all' || task.status == _statusFilter;
      if (!matchesStatus) return false;

      if (query.isEmpty) return true;
      return task.title.toLowerCase().contains(query) ||
          task.courseName.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);
    }).toList();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  /// Menambahkan tugas baru dengan validasi dasar.
  Future<bool> createTask({
    required String title,
    String courseName = '',
    String description = '',
    required DateTime deadline,
    int weight = 3,
    String? userId,
    String? localAttachmentPath,
    String? attachmentUrl,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      _errorMessage = 'Judul tugas wajib diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final newTask = StudyTask(
        id: UuidGenerator.v4(),
        userId: userId ?? UuidGenerator.currentUserId(),
        title: trimmedTitle,
        courseName: courseName.trim(),
        description: description.trim(),
        deadline: deadline,
        weight: weight.clamp(1, 5),
        status: 'pending',
        localAttachmentPath: localAttachmentPath,
        attachmentUrl: attachmentUrl,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.createTask(newTask);
      _tasks = await _repository.getTasks(preferRemote: false);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah tugas: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui detail tugas yang sudah ada.
  Future<bool> updateTask(StudyTask updated) async {
    if (updated.title.trim().isEmpty) {
      _errorMessage = 'Judul tugas tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.updateTask(updated);
      _tasks = await _repository.getTasks(preferRemote: false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui tugas: $e';
      notifyListeners();
      return false;
    }
  }

  /// Mengubah status tugas (`pending`, `in_progress`, `done`).
  Future<void> updateTaskStatus(String taskId, String status) async {
    final target = findById(taskId);
    if (target == null) return;
    await updateTask(target.copyWith(status: status));
  }

  /// Menghapus tugas dari cache lokal dan Supabase.
  Future<void> deleteTask(String taskId) async {
    _errorMessage = null;
    try {
      await _repository.deleteTask(taskId);
      _stepsByTaskId.remove(taskId);
      _tasks = await _repository.getTasks(preferRemote: false);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menghapus tugas: $e';
      notifyListeners();
    }
  }

  /// Menyinkronkan tugas yang masih `pending_sync` ke Supabase.
  Future<int> syncPending() async {
    final count = await _repository.syncPendingTasks();
    _tasks = await _repository.getTasks(preferRemote: false);
    notifyListeners();
    return count;
  }

  /// Memuat daftar sub-step untuk tugas [taskId].
  Future<void> loadSteps(String taskId) async {
    try {
      final steps = await _repository.getStepsForTask(taskId);
      _stepsByTaskId[taskId] = steps;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat sub-step: $e';
      notifyListeners();
    }
  }

  /// Menambahkan sub-step baru pada tugas [taskId].
  Future<bool> addStep({
    required String taskId,
    required String title,
  }) async {
    if (title.trim().isEmpty) {
      _errorMessage = 'Judul sub-step wajib diisi.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    try {
      await _repository.addStep(taskId: taskId, title: title);
      _stepsByTaskId[taskId] = await _repository.getStepsForTask(taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah sub-step: $e';
      notifyListeners();
      return false;
    }
  }

  /// Mengubah status selesai sub-step.
  Future<void> toggleStep(String taskId, String stepId) async {
    await _repository.toggleStep(stepId);
    _stepsByTaskId[taskId] = await _repository.getStepsForTask(taskId);
    notifyListeners();
  }

  /// Menghapus sub-step.
  Future<void> deleteStep(String taskId, String stepId) async {
    await _repository.deleteStep(stepId);
    _stepsByTaskId[taskId] = await _repository.getStepsForTask(taskId);
    notifyListeners();
  }

  /// Menyimpan catatan pendukung pada tugas [taskId].
  Future<bool> saveTaskNotes(String taskId, String notes) async {
    final target = findById(taskId);
    if (target == null) return false;
    return updateTask(target.copyWith(description: notes.trim()));
  }

  /// Melampirkan foto dari kamera atau galeri ke tugas [taskId].
  Future<bool> attachTaskPhoto(
    String taskId, {
    required String localPath,
  }) async {
    final target = findById(taskId);
    if (target == null) return false;
    return updateTask(
      target.copyWith(
        localAttachmentPath: localPath,
        attachmentUrl: _repository.isCloudConfigured ? localPath : null,
      ),
    );
  }
}

/// InheritedNotifier untuk menyediakan [TaskProvider] ke widget tree.
class TaskScope extends InheritedNotifier<TaskProvider> {
  const TaskScope({
    super.key,
    required TaskProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static TaskProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TaskScope>();
    assert(scope != null, 'TaskScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
