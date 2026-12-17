/// Model riwayat & log aktivitas yang selaras dengan tabel `activity_logs`.
class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.userId,
    required this.actionType,
    required this.summary,
    this.relatedId,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String actionType;
  final String summary;
  final String? relatedId;
  final DateTime createdAt;

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'local-user').toString(),
      actionType: (json['action_type'] ?? 'system').toString(),
      summary: (json['summary'] ?? '').toString(),
      relatedId: json['related_id']?.toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'action_type': actionType,
      'summary': summary,
      'related_id': relatedId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
