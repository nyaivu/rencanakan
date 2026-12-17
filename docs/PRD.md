# Product Requirements Document (PRD) — Rencanakan

## 1. Latar Belakang & Masalah Nyata

Mahasiswa sering menghadapi jadwal kuliah, praktikum, tenggat tugas, dan catatan materi yang tersebar di berbagai tempat tanpa keterkaitan prioritas. Akibatnya, mahasiswa kerap lupa perlengkapan sebelum berangkat, bingung menentukan tugas mana yang harus dikerjakan terlebih dahulu, atau memaksakan jadwal hingga mengalami _burnout_.

## 2. Pengguna Sasaran

- **Mahasiswa Aktif:** Mengelola jadwal kelas, daftar tugas (_Action Queue_), _sub-step_ pengerjaan, _pre-flight checklist_, catatan cepat (_Quick Capture_ & _Inbox_), kalender kepadatan, riwayat, notifikasi, dan aturan asisten.
- **Mode / Peran Konteks:** Pengguna tunggal terautentikasi dengan preferensi gaya asisten (_singkat/detail_, _tenang/proaktif_) dan mode situasi aktif (_Mode Kelas_, _Fokus Tugas_, _Minggu Ujian_, _Istirahat / Anti-Burnout_).

## 3. Alur Solusi Utuh (End-to-End)

1. Pengguna membuka aplikasi (**Splash Screen**), melihat pengenalan singkat (**Onboarding** bila pertama kali), lalu masuk dan mengatur preferensi awal (**Login / Setup Awal**).
2. Di **Beranda Asisten (Today's Briefing)**, pengguna melihat ringkasan situasi hari ini, kelas terdekat, tugas paling mendesak beserta alasannya, serta saran langkah berikutnya, dan dapat mengganti **Mode Situasi**.
3. Saat muncul instruksi dosen atau foto papan tulis, pengguna mencatatnya lewat **Quick Capture** (tersimpan lokal dulu jika perlu), meninjau hasil olahannya di **Inbox**, lalu mengubahnya menjadi tugas di **Action Queue**.
4. Saat akan mengerjakan tugas, pengguna membuka **Detail Tugas & Panduan Eksekusi** untuk memecah _sub-step_ dan melampirkan foto referensi.
5. Sebelum berangkat kuliah/ujian, pengguna memeriksa perlengkapan di **Asisten Persiapan (Pre-Flight)** dan memantau pengingat di **Pusat Notifikasi**.
6. Untuk mengatur tempo belajar, pengguna melihat beban hari/minggu di **Kalender & Linimasa Kepadatan**, meninjau progres di **Riwayat & Log Aktivitas**, serta menyesuaikan aturan di **Profil & Aturan Asisten** dan **Pengaturan Aplikasi & Privasi** (termasuk halaman _About_ tim).

## 4. Cakupan 15 Layar Fungsional

1. Splash Screen
2. Onboarding
3. Login / Setup Awal
4. Beranda Asisten (Today's Briefing)
5. Mode Situasi / Konteks Aktif
6. Daftar Tugas & Tindak Lanjut (Action Queue)
7. Detail Tugas & Panduan Eksekusi
8. Asisten Persiapan (Pre-Flight / Readiness)
9. Catatan Cepat & Suara (Quick Capture)
10. Inbox / Hasil Olahan Asisten
11. Kalender & Linimasa Kepadatan
12. Riwayat & Log Aktivitas
13. Pusat Notifikasi & Intervensi Cerdas
14. Profil & Aturan Asisten (Assistant Rules)
15. Pengaturan Aplikasi & Privasi

## 5. Kebutuhan Teknis & Keamanan

- **Arsitektur:** `Screen - Provider - Repository` dengan penanganan _loading_, data kosong (_empty state_), gagal koneksi/error, dan validasi form.
- **Data & Perangkat:** _Backend cloud_ (mis. Supabase/REST API) + penyimpanan lokal (SQLite / penyimpanan lokal terstruktur), autentikasi akun, kamera/galeri + _upload_ gambar, notifikasi lokal terjadwal (dan lokasi/GPS bila dipakai pada fitur persiapan/jadwal).
- **Keamanan:** Dilarang keras menyimpan API key, _secret_, atau _password_ secara langsung di dalam kode repository.

## 6. Batasan (Out of Scope)

- Integrasi LLM eksternal berbayar/berkuota untuk mengolah catatan; logika prioritas ("kenapa penting sekarang"), klasifikasi _inbox_, dan skor kepadatan hari menggunakan aturan deterministik yang terukur dan mudah dijelaskan saat presentasi tanpa AI.
- Fitur kolaborasi tim real-time multi-pengguna skala besar di luar kebutuhan studi kasus inti mahasiswa.
