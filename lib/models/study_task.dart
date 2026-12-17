/// Model tugas belajar / Action Queue yang selaras dengan tabel `tasks` di Supabase.
class StudyTask {
  const StudyTask({
    required this.id,
    required this.userId,
    required this.title,
    this.courseName = '',
    this.description = '',
    required this.deadline,
    this.weight = 3,
    this.status = 'pending',
    this.priorityReason = '',
    this.attachmentUrl,
    this.localAttachmentPath,
    this.syncStatus = 'synced',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String courseName;
  final String description;
  final DateTime deadline;

  /// Bobot dampak tugas (1..5).
  final int weight;

  /// Status tugas: `pending`, `in_progress`, atau `done`.
  final String status;

  /// Alasan deterministik "kenapa penting sekarang".
  final String priorityReason;

  final String? attachmentUrl;
  final String? localAttachmentPath;

  /// Status sinkronisasi: `synced` atau `pending_sync`.
  final String syncStatus;

  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isDone => status == 'done';

  bool isOverdue(DateTime now) => !isDone && deadline.isBefore(now);

  factory StudyTask.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return StudyTask(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'local-user').toString(),
      title: (json['title'] ?? '').toString(),
      courseName: (json['course_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      deadline: DateTime.tryParse((json['deadline'] ?? '').toString()) ?? now,
      weight: (json['weight'] as num?)?.toInt() ?? 3,
      status: (json['status'] ?? 'pending').toString(),
      priorityReason: (json['priority_reason'] ?? '').toString(),
      attachmentUrl: json['attachment_url']?.toString(),
      localAttachmentPath: json['local_attachment_path']?.toString(),
      syncStatus: (json['sync_status'] ?? 'synced').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? now,
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? now,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'course_name': courseName,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'weight': weight,
      'status': status,
      'priority_reason': priorityReason,
      'attachment_url': attachmentUrl,
      'local_attachment_path': localAttachmentPath,
      'sync_status': syncStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  StudyTask copyWith({
    String? id,
    String? userId,
    String? title,
    String? courseName,
    String? description,
    DateTime? deadline,
    int? weight,
    String? status,
    String? priorityReason,
    String? attachmentUrl,
    bool clearAttachmentUrl = false,
    String? localAttachmentPath,
    bool clearLocalAttachmentPath = false,
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudyTask(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      weight: weight ?? this.weight,
      status: status ?? this.status,
      priorityReason: priorityReason ?? this.priorityReason,
      attachmentUrl:
          clearAttachmentUrl ? null : (attachmentUrl ?? this.attachmentUrl),
      localAttachmentPath: clearLocalAttachmentPath
          ? null
          : (localAttachmentPath ?? this.localAttachmentPath),
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
