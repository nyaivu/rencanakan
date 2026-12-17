/// Model jadwal kuliah, praktikum, dan ujian yang selaras dengan tabel `schedules` di Supabase.
class StudySchedule {
  const StudySchedule({
    required this.id,
    required this.userId,
    required this.title,
    this.courseName = '',
    this.locationLabel = '',
    this.latitude,
    this.longitude,
    required this.startTime,
    required this.endTime,
    this.dayOfWeek,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String courseName;
  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final DateTime startTime;
  final DateTime endTime;
  final int? dayOfWeek;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  factory StudySchedule.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return StudySchedule(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'local-user').toString(),
      title: (json['title'] ?? '').toString(),
      courseName: (json['course_name'] ?? '').toString(),
      locationLabel: (json['location_label'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      startTime: DateTime.tryParse((json['start_time'] ?? '').toString()) ?? now,
      endTime: DateTime.tryParse((json['end_time'] ?? '').toString()) ??
          now.add(const Duration(minutes: 90)),
      dayOfWeek: (json['day_of_week'] as num?)?.toInt(),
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
      'location_label': locationLabel,
      'latitude': latitude,
      'longitude': longitude,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'day_of_week': dayOfWeek,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  StudySchedule copyWith({
    String? id,
    String? userId,
    String? title,
    String? courseName,
    String? locationLabel,
    double? latitude,
    double? longitude,
    DateTime? startTime,
    DateTime? endTime,
    int? dayOfWeek,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudySchedule(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      locationLabel: locationLabel ?? this.locationLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
