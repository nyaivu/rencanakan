/// Model profil mahasiswa beserta preferensi gaya bantuan dan aturan asisten.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.assistantVerbosity = 'singkat',
    this.assistantTone = 'tenang',
    this.activeStartHour = 7,
    this.activeEndHour = 21,
    this.maxDailyTasks = 5,
  });

  final String id;
  final String name;
  final String email;

  /// Gaya ringkasan asisten: `singkat` atau `detail`.
  final String assistantVerbosity;

  /// Gaya sapaan asisten: `tenang` atau `proaktif`.
  final String assistantTone;

  /// Jam mulai aktif harian (0-23).
  final int activeStartHour;

  /// Jam selesai aktif / mulai istirahat harian (0-23).
  final int activeEndHour;

  /// Batas maksimal tugas harian sebelum indikator beban kerja penuh.
  final int maxDailyTasks;

  /// Menghitung label indikator beban kerja harian berdasarkan jumlah tugas aktif.
  String workloadIndicator(int currentTasks) {
    if (maxDailyTasks <= 0 || currentTasks > maxDailyTasks) {
      return 'Melebihi Batas ($currentTasks/$maxDailyTasks tugas)';
    }
    final ratio = currentTasks / maxDailyTasks;
    if (ratio >= 0.8) {
      return 'Padat ($currentTasks/$maxDailyTasks tugas)';
    }
    if (ratio >= 0.4) {
      return 'Sedang ($currentTasks/$maxDailyTasks tugas)';
    }
    return 'Ringan ($currentTasks/$maxDailyTasks tugas)';
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? 'local-user').toString(),
      name: (json['full_name'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      assistantVerbosity:
          (json['assistant_style'] ?? json['assistant_verbosity'] ?? 'singkat')
              .toString(),
      assistantTone:
          (json['proactive_level'] ?? json['assistant_tone'] ?? 'tenang')
              .toString(),
      activeStartHour: (json['active_start_hour'] as num?)?.toInt() ?? 7,
      activeEndHour: (json['active_end_hour'] as num?)?.toInt() ?? 21,
      maxDailyTasks:
          (json['daily_task_limit'] as num?)?.toInt() ??
              (json['max_daily_tasks'] as num?)?.toInt() ??
              5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': name,
      'assistant_style': assistantVerbosity,
      'proactive_level': assistantTone,
      'daily_task_limit': maxDailyTasks,
      'active_start_hour': activeStartHour,
      'active_end_hour': activeEndHour,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? assistantVerbosity,
    String? assistantTone,
    int? activeStartHour,
    int? activeEndHour,
    int? maxDailyTasks,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      assistantVerbosity: assistantVerbosity ?? this.assistantVerbosity,
      assistantTone: assistantTone ?? this.assistantTone,
      activeStartHour: activeStartHour ?? this.activeStartHour,
      activeEndHour: activeEndHour ?? this.activeEndHour,
      maxDailyTasks: maxDailyTasks ?? this.maxDailyTasks,
    );
  }
}
