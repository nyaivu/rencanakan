# Breakdown Task Proyek — Rencanakan

> Isi `Ripa` dan `Marvello` sesuai pembagian tim sebelum mulai mengerjakan.
> Setiap commit / PR sebaiknya menyertakan ID task (misalnya: `T01: setup struktur folder dan tema`).

## Ringkasan Pembagian Task

- **Anggota A (`Ripa`):** `T01` – `T08` (Fondasi proyek, autentikasi & preferensi, mode situasi, quick capture + kamera/lokal, inbox olahan, aturan asisten, pengaturan & halaman About).
- **Anggota B (`Marvello`):** `T09` – `T15` (Penyimpanan lokal & sinkronisasi cloud, today's briefing, action queue, detail tugas & sub-step, pre-flight readiness, kalender kepadatan, riwayat & notifikasi).
- **Bersama (`Ripa` & `Marvello`):** `T16` (Uji end-to-end di HP, audit keamanan secret key, video demo, dan rilis APK di GitHub Releases).

---

## Daftar Task

### T01 — Setup Repo, Tema, Navigasi & Folder Arsitektur

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Proyek Flutter berjalan tanpa error, struktur folder `Screen - Provider - Repository` sesuai `docs/ARCHITECTURE.md`, navigasi antar-halaman rapi, dan `.gitignore` aman dari file kredensial/secret key.

### T02 — Splash Screen & Onboarding

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Splash memuat sesi dan konteks waktu lokal lalu mengarah ke layar tujuan; Onboarding menjelaskan alur _context-aware_ dan status `has_seen_onboarding` tersimpan secara lokal.

### T03 — Login / Setup Awal & Auth Repository

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Validasi form email/password dan profil awal berjalan; pengguna dapat masuk/daftar dan menyimpan gaya bantuan asisten (`singkat`/`detail`, `tenang`/`proaktif`).

### T04 — Mode Situasi / Konteks Aktif

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Pengguna dapat memilih `Mode Kelas`, `Fokus Tugas`, `Minggu Ujian`, atau `Istirahat / Anti-Burnout`; state tersimpan lokal dan memengaruhi aturan urutan/filter prioritas.

### T05 — Quick Capture (Catatan, Teks/Suara & Kamera/Galeri)

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Pengguna dapat menulis catatan cepat dan mengambil/memilih foto dari kamera atau galeri; data tersimpan ke penyimpanan lokal sebagai draft meskipun tanpa koneksi internet.

### T06 — Inbox / Hasil Olahan Asisten

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan daftar catatan mentah dari Quick Capture, merapikannya menjadi poin tindakan/kategori (`task`, `schedule`, `note`), dan mendukung konversi langsung ke Action Queue.

### T07 — Profil & Aturan Asisten (Assistant Rules)

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Perubahan profil mahasiswa, jam aktif/istirahat, dan batas maksimal tugas harian tersimpan ke database serta memengaruhi indikator beban kerja harian.

### T08 — Pengaturan Aplikasi, Privasi & Halaman About Tim

- **Penanggung Jawab:** `Ripa`
- **Status:** `Todo`
- **Kriteria Uji:** Pengaturan sinkronisasi, izin akses perangkat, dan pembersihan cache berjalan; halaman About memuat NIM dan nama lengkap seluruh anggota tim.

### T09 — Model Data, Penyimpanan Lokal & Sinkronisasi Cloud

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Entitas utama tersimpan lokal dan tersinkronisasi dengan backend cloud; kondisi `loading`, data kosong (`empty`), dan gagal koneksi (`error`) tertangani di UI.

### T10 — Beranda Asisten (Today's Briefing)

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan ringkasan situasi hari ini, jadwal terdekat, tugas paling mendesak beserta alasan prioritasnya, dan satu saran langkah berikutnya.

### T11 — Action Queue (Daftar Tugas & Tindak Lanjut)

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan daftar tugas terurut otomatis dengan alasan _"kenapa penting sekarang"_, pencarian/filter, tambah/edit/hapus tugas, dan validasi input form.

### T12 — Detail Tugas & Panduan Eksekusi

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan detail tugas, daftar `sub-step` (tambah, centang, hapus), catatan pendukung, serta unggah/tampil foto lampiran dari kamera/galeri.

### T13 — Asisten Persiapan (Pre-Flight / Readiness)

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan checklist kesiapan per jenis kegiatan (`kelas`, `praktikum`, `ujian`), centang item tersimpan lokal, dan estimasi/lokasi berjalan sesuai kebutuhan fitur perangkat.

### T14 — Kalender & Linimasa Kepadatan

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Menampilkan jadwal kuliah dan deadline harian/mingguan dengan indikator kepadatan agar hari yang terlalu padat/rawan burnout terlihat jelas.

### T15 — Riwayat & Log Aktivitas + Pusat Notifikasi Cerdas

- **Penanggung Jawab:** `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Log aktivitas/tugas selesai tercatat rapi; notifikasi lokal terjadwal muncul pada momen relevan (misalnya persiapan sebelum jadwal atau tugas tertunda) dan bisa ditandai sudah dibaca.

### T16 — Uji Integrasi End-to-End, Audit Keamanan & Rilis APK

- **Penanggung Jawab:** `Ripa`, `Marvello`
- **Status:** `Todo`
- **Kriteria Uji:** Seluruh 15 layar terhubung, alur utama tuntas di HP Android, tidak ada API key/password/secret di repository, dan file APK siap pasang terbit di GitHub Releases.
