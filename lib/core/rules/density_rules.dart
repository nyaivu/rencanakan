import '../../models/study_schedule.dart';
import '../../models/study_task.dart';

/// Tingkat kepadatan aktivitas harian untuk mendeteksi hari rawan burnout.
enum DensityLevel {
  ringan(label: 'Ringan'),
  sedang(label: 'Sedang'),
  padat(label: 'Padat'),
  rawanBurnout(label: 'Rawan Burnout');

  const DensityLevel({required this.label});
  final String label;
}

/// Ringkasan kepadatan satu hari yang menggabungkan jadwal dan deadline tugas.
class DayDensitySummary {
  const DayDensitySummary({
    required this.date,
    required this.schedules,
    required this.tasksDue,
    required this.score,
    required this.level,
  });

  final DateTime date;
  final List<StudySchedule> schedules;
  final List<StudyTask> tasksDue;
  final int score;
  final DensityLevel level;

  String get summaryText =>
      '${schedules.length} jadwal • ${tasksDue.length} tenggat tugas';
}

/// Aturan deterministik untuk menghitung skor kepadatan harian dan mingguan.
class DensityRules {
  DensityRules._();

  static DayDensitySummary evaluateDay({
    required DateTime date,
    required List<StudySchedule> schedules,
    required List<StudyTask> tasks,
  }) {
    final daySchedules = schedules
        .where((s) => _isSameDay(s.startTime, date))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final dayTasks = tasks
        .where((t) => !t.isDone && _isSameDay(t.deadline, date))
        .toList()
      ..sort((a, b) => b.weight.compareTo(a.weight));

    var score = daySchedules.length * 2;
    for (final task in dayTasks) {
      score += task.weight >= 4 ? 3 : 2;
    }

    final DensityLevel level;
    if (score >= 8) {
      level = DensityLevel.rawanBurnout;
    } else if (score >= 5) {
      level = DensityLevel.padat;
    } else if (score >= 2) {
      level = DensityLevel.sedang;
    } else {
      level = DensityLevel.ringan;
    }

    return DayDensitySummary(
      date: DateTime(date.year, date.month, date.day),
      schedules: daySchedules,
      tasksDue: dayTasks,
      score: score,
      level: level,
    );
  }

  static List<DayDensitySummary> buildWeeklySummaries({
    required DateTime startDate,
    required List<StudySchedule> schedules,
    required List<StudyTask> tasks,
    int days = 7,
  }) {
    final base = DateTime(startDate.year, startDate.month, startDate.day);
    return List.generate(
      days,
      (index) => evaluateDay(
        date: base.add(Duration(days: index)),
        schedules: schedules,
        tasks: tasks,
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
