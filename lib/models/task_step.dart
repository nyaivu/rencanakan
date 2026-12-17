/// Model sub-langkah eksekusi tugas yang selaras dengan tabel `task_steps` di Supabase.
class TaskStep {
  const TaskStep({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    this.sortOrder = 1,
    required this.createdAt,
  });

  final String id;
  final String taskId;
  final String title;
  final bool isCompleted;
  final int sortOrder;
  final DateTime createdAt;

  factory TaskStep.fromJson(Map<String, dynamic> json) {
    return TaskStep(
      id: (json['id'] ?? '').toString(),
      taskId: (json['task_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      isCompleted: json['is_completed'] == true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TaskStep copyWith({
    String? id,
    String? taskId,
    String? title,
    bool? isCompleted,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return TaskStep(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
