/// Model notifikasi & intervensi cerdas yang selaras dengan tabel `notifications`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.interventionType = 'reminder',
    required this.scheduledAt,
    this.isRead = false,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String message;

  /// Jenis intervensi: `reminder`, `preflight`, `deadline`, `burnout_guard`.
  final String interventionType;
  final DateTime scheduledAt;
  final bool isRead;
  final DateTime createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'local-user').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      interventionType: (json['intervention_type'] ?? 'reminder').toString(),
      scheduledAt:
          DateTime.tryParse((json['scheduled_at'] ?? '').toString()) ?? now,
      isRead: json['is_read'] == true,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? now,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'intervention_type': interventionType,
      'scheduled_at': scheduledAt.toIso8601String(),
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? interventionType,
    DateTime? scheduledAt,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      interventionType: interventionType ?? this.interventionType,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
