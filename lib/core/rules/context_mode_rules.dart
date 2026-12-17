/// Mode situasi aktif yang memengaruhi urutan dan filter prioritas asisten.
enum ContextMode {
  classMode(
    id: 'class_mode',
    label: 'Mode Kelas',
    description: 'Prioritaskan jadwal kuliah terdekat & persiapan perlengkapan.',
    priorityRule: 'Jadwal kelas terdekat di atas, tugas non-mendesak ditunda.',
  ),
  taskFocus(
    id: 'task_focus',
    label: 'Fokus Tugas',
    description: 'Sorot tugas dengan tenggat terdekat & sub-step eksekusi.',
    priorityRule: 'Urutkan tugas berdasarkan tenggat terdekat dan bobot dampak.',
  ),
  examWeek(
    id: 'exam_week',
    label: 'Minggu Ujian',
    description: 'Fokus pada materi ujian, latihan soal, dan jadwal ujian.',
    priorityRule: 'Tugas & catatan berkategori ujian naik ke prioritas tertinggi.',
  ),
  restAntiBurnout(
    id: 'rest_anti_burnout',
    label: 'Istirahat / Anti-Burnout',
    description: 'Batasi beban tugas harian dan tampilkan pengingat jeda.',
    priorityRule: 'Sembunyikan tugas opsional; tampilkan maksimal 2 tugas inti.',
  );

  const ContextMode({
    required this.id,
    required this.label,
    required this.description,
    required this.priorityRule,
  });

  final String id;
  final String label;
  final String description;
  final String priorityRule;

  static ContextMode fromId(String id) {
    return ContextMode.values.firstWhere(
      (mode) => mode.id == id,
      orElse: () => ContextMode.taskFocus,
    );
  }
}
