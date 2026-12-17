# Rencanakan

Aplikasi mobile **Student Planner _context-aware_** berbasis **Flutter** yang membantu mahasiswa mengatur jadwal kuliah, prioritas tugas, persiapan sebelum berangkat, catatan cepat, serta kepadatan aktivitas harian agar tidak mudah _burnout_.

## Fitur Utama

- **Today's Briefing & Mode Situasi:** Ringkasan situasi hari ini dan penyesuaian mode konteks (_Mode Kelas_, _Fokus Tugas_, _Minggu Ujian_, _Istirahat / Anti-Burnout_).
- **Action Queue & Detail Eksekusi:** Daftar tugas berprioritas dengan alasan "kenapa penting sekarang", pemecahan _sub-step_, dan lampiran foto.
- **Pre-Flight Readiness & Quick Capture:** Cek kesiapan sebelum berangkat kuliah/ujian serta tangkapan catatan/foto cepat yang dirapikan ke _Inbox_.
- **Kalender Kepadatan, Riwayat & Notifikasi:** Pemantauan kepadatan jadwal harian/mingguan, log aktivitas, dan pengingat kontekstual.
- **Offline-Ready & Cloud Sync:** Menggunakan arsitektur `Screen - Provider - Repository` dengan dukungan penyimpanan lokal serta _backend cloud_.

## Arsitektur Singkat

Proyek ini menerapkan pola **Screen – Provider – Repository** dengan pemisahan antarmuka (`screens/`), _state management_ (`providers/`), dan akses data (`repositories/`), dilengkapi penyimpanan lokal serta _backend cloud_ tanpa menyimpan kredensial rahasia di dalam kode sumber.

## Dokumen AIDLC Proyek

- `docs/input/ide.md` — Ide awal dan permasalahan studi kasus
- `docs/PRD.md` — Product Requirements Document
- `AGENTS.md` — Aturan kerja agen AI dan pencatatan `docs/ai-log/<NIM>.md`
- `docs/ARCHITECTURE.md` — Struktur folder, alur data, dan skema tabel
- `docs/TASKS.md` — Daftar task ber-ID, penanggung jawab, dan kriteria uji
- `docs/ai-log/` — Log penggunaan AI per anggota

## Identitas Kelompok & Rilis APK

- **Mata Kuliah:** Pengembangan Aplikasi Mobile
- **Dosen Pengampu:** Dr. Ir. I Ketut Resika Arthana, S.T., M.Kom.
- **Teaching Assistant:** Made Yuda Sadewa, S.Pd.
- **Anggota Kelompok:**
  - Marvello Adwitya Nyahu 2455011013
  - Kadek Ripa Adi Putra 2455011011
- **Rilis APK:** Tersedia melalui menu **GitHub Releases** pada repository ini.
