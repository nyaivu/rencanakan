# Ide Awal Proyek — Rencanakan

## 1. Judul / Nama Aplikasi

**Rencanakan** — Aplikasi _Student Planner context-aware_ berbasis Flutter.

## 2. Permasalahan Nyata

Mahasiswa sering mengelola jadwal kuliah, praktikum, tenggat tugas, catatan materi/foto papan tulis, dan persiapan berangkat di tempat yang terpisah. Akibatnya:

- Sulit menentukan tugas mana yang paling mendesak dikerjakan terlebih dahulu saat jadwal padat.
- Sering lupa barang/dokumen wajib sebelum berangkat kuliah, praktikum, atau ujian.
- Catatan cepat atau foto materi mudah tercecer dan tidak langsung berubah menjadi langkah tindakan.
- Beban tugas dan jadwal menumpuk tanpa peringatan dini sehingga rawan _burnout_.

## 3. Pengguna Sasaran & Peran

- **Mahasiswa Aktif (Pengguna Utama):** Mengatur jadwal, memantau _Today's Briefing_ & _Mode Situasi_, mengeksekusi tugas di _Action Queue_ & _Detail Tugas_, mengecek _Pre-Flight Readiness_, menangkap catatan di _Quick Capture_ & _Inbox_, memantau _Kalender Kepadatan_, meninjau _Riwayat_ & _Notifikasi_, serta mengatur preferensi/aturan asisten.
- **Konfigurasi Konteks / Preferensi:** Pengguna mengatur gaya bantuan (_singkat/detail_, _tenang/proaktif_), mode aktif (_Mode Kelas_, _Fokus Tugas_, _Minggu Ujian_, _Istirahat / Anti-Burnout_), jam aktif/istirahat, dan batas beban harian.

## 4. Gambaran Solusi Utuh (Alur Awal ke Akhir)

1. Pengguna membuka aplikasi (**Splash Screen**), melihat pengenalan singkat (**Onboarding**), lalu masuk dan mengatur preferensi awal (**Login / Setup Awal**).
2. Di **Beranda Asisten (Today's Briefing)**, pengguna melihat ringkasan situasi hari ini, kelas terdekat, tugas paling mendesak beserta alasannya, serta saran tindakan berikutnya, lalu menyesuaikan **Mode Situasi**.
3. Catatan atau foto cepat masuk lewat **Quick Capture** (tersimpan lokal dulu bila perlu), dirapikan di **Inbox**, dan dikonversi menjadi tugas di **Action Queue**.
4. Tugas dipecah menjadi _sub-step_ dan diberi lampiran foto di **Detail Tugas & Panduan Eksekusi**.
5. Sebelum berangkat kuliah/ujian, pengguna memeriksa perlengkapan di **Asisten Persiapan (Pre-Flight)** dan memantau **Pusat Notifikasi**.
6. Pengguna mengevaluasi beban hari/minggu di **Kalender & Linimasa Kepadatan**, melihat rekap di **Riwayat & Log Aktivitas**, serta mengatur aturan/privasi/halaman _About_ tim di **Profil & Aturan Asisten** dan **Pengaturan Aplikasi & Privasi**.

## 5. Batasan (Scope & Out-of-Scope)

- **Dalam Cakupan:** 15 layar fungsional terhubung, arsitektur `Screen - Provider - Repository`, _backend cloud_ + penyimpanan lokal (_offline-ready_/draft), autentikasi, kamera/galeri + _upload_ gambar, notifikasi lokal terjadwal (serta dukungan lokasi bila diperlukan pada persiapan/jadwal), validasi form, penanganan _loading/empty/error_, dan rilis APK di GitHub Releases.
- **Di Luar Cakupan:** Tidak memakai LLM eksternal berbayar/berkuota untuk analisis catatan (aturan prioritas, klasifikasi _inbox_, dan skor kepadatan memakai logika deterministik di kode agar stabil, aman, dan mudah dijelaskan tanpa AI saat presentasi).
