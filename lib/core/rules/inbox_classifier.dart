/// Klasifikator deterministik untuk mengolah catatan mentah Quick Capture
/// menjadi kategori `task`, `schedule`, atau `note` tanpa LLM berbayar.
class InboxClassifier {
  InboxClassifier._();

  static const List<String> _taskKeywords = [
    'tugas',
    'kumpul',
    'deadline',
    'laporan',
    'kerjakan',
    'submit',
    'revisi',
    'proyek',
  ];

  static const List<String> _scheduleKeywords = [
    'jam',
    'pukul',
    'kuliah',
    'kelas',
    'praktikum',
    'ujian',
    'uts',
    'uas',
    'besok',
    'senin',
    'selasa',
    'rabu',
    'kamis',
    'jumat',
    'sabtu',
  ];

  /// Mengklasifikasikan teks catatan ke `task`, `schedule`, atau `note`.
  static String classify(String text) {
    final lower = text.toLowerCase();
    if (_taskKeywords.any(lower.contains)) {
      return 'task';
    }
    if (_scheduleKeywords.any(lower.contains)) {
      return 'schedule';
    }
    return 'note';
  }
}
