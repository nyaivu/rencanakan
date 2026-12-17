import '../../models/study_task.dart';
import 'context_mode_rules.dart';

/// Aturan deterministik untuk menghitung skor prioritas dan alasan "kenapa penting sekarang".
class TaskPriorityRules {
  TaskPriorityRules._();

  /// Menghitung skor prioritas numerik (semakin tinggi semakin mendesak).
  static int computeScore(
    StudyTask task, {
    required ContextMode mode,
    DateTime? now,
  }) {
    if (task.isDone) return -10000;

    final current = now ?? DateTime.now();
    final hoursLeft = task.deadline.difference(current).inHours;

    var score = task.weight * 15;

    if (hoursLeft < 0) {
      score += 200; // Terlambat
    } else if (hoursLeft <= 6) {
      score += 150;
    } else if (hoursLeft <= 24) {
      score += 100;
    } else if (hoursLeft <= 72) {
      score += 55;
    } else {
      score += 15;
    }

    if (task.status == 'in_progress') {
      score += 20;
    }

    final text = '${task.title} ${task.courseName}'.toLowerCase();
    switch (mode) {
      case ContextMode.classMode:
        if (_containsAny(text, ['kelas', 'kuliah', 'praktikum', 'modul', 'lab'])) {
          score += 35;
        }
        break;
      case ContextMode.taskFocus:
        score += task.weight * 8;
        break;
      case ContextMode.examWeek:
        if (_containsAny(text, ['ujian', 'uts', 'uas', 'kuis', 'latihan', 'materi'])) {
          score += 60;
        }
        break;
      case ContextMode.restAntiBurnout:
        if (task.weight <= 2 && hoursLeft > 48) {
          score -= 40;
        }
        break;
    }

    return score;
  }

  /// Menghasilkan alasan singkat "kenapa penting sekarang" secara deterministik.
  static String buildPriorityReason(
    StudyTask task, {
    required ContextMode mode,
    DateTime? now,
  }) {
    if (task.isDone) {
      return 'Tugas sudah selesai.';
    }

    final current = now ?? DateTime.now();
    final diff = task.deadline.difference(current);
    final hoursLeft = diff.inHours;

    final timeReason = hoursLeft < 0
        ? 'Sudah melewati tenggat'
        : hoursLeft <= 6
            ? 'Tenggat kurang dari 6 jam'
            : hoursLeft <= 24
                ? 'Tenggat hari ini (${hoursLeft}j lagi)'
                : hoursLeft <= 72
                    ? 'Tenggat dalam ${diff.inDays + 1} hari'
                    : 'Tenggat masih cukup longgar';

    final weightReason = task.weight >= 4 ? 'bobot tinggi (${task.weight}/5)' : 'bobot ${task.weight}/5';

    final text = '${task.title} ${task.courseName}'.toLowerCase();
    if (mode == ContextMode.examWeek &&
        _containsAny(text, ['ujian', 'uts', 'uas', 'kuis', 'latihan'])) {
      return '$timeReason • Prioritas Minggu Ujian ($weightReason)';
    }
    if (mode == ContextMode.classMode &&
        _containsAny(text, ['kelas', 'kuliah', 'praktikum', 'modul', 'lab'])) {
      return '$timeReason • Terkait agenda kelas/praktikum ($weightReason)';
    }
    if (mode == ContextMode.restAntiBurnout) {
      return '$timeReason • Disaring untuk menjaga fokus inti ($weightReason)';
    }
    if (task.status == 'in_progress') {
      return '$timeReason • Sedang dikerjakan ($weightReason)';
    }
    return '$timeReason • $weightReason';
  }

  /// Mengurutkan daftar tugas secara deterministik sesuai [mode] aktif.
  static List<StudyTask> sortTasks(
    List<StudyTask> tasks, {
    required ContextMode mode,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final sorted = List<StudyTask>.from(tasks);
    sorted.sort((a, b) {
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1;
      }
      final scoreB = computeScore(b, mode: mode, now: current);
      final scoreA = computeScore(a, mode: mode, now: current);
      if (scoreB != scoreA) {
        return scoreB.compareTo(scoreA);
      }
      return a.deadline.compareTo(b.deadline);
    });
    return sorted;
  }

  static bool _containsAny(String source, List<String> keywords) {
    for (final keyword in keywords) {
      if (source.contains(keyword)) return true;
    }
    return false;
  }
}
