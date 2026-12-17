## 2026-12-17 | T01 - Setup Repo, Tema, Navigasi & Folder Arsitektur

- **Prompt Asli:** Kerjakan T01: Setup Repo, Tema, Navigasi & Folder Arsitektur untuk proyek Rencanakan (Flutter). Ikuti aturan AGENTS.md, ARCHITECTURE.md, dan PRD.md.
- **Tindakan Agen:**
  - Memperbarui `.gitignore` untuk mengabaikan `.env`, `*.key`, `*.jks`, `*.keystore`, `key.properties`, `google-services.json`, `GoogleService-Info.plist`, dan `secrets/`.
  - Menyusun struktur folder `lib/` (`core/`, `models/`, `repositories/`, `providers/`, `screens/`) sesuai `docs/ARCHITECTURE.md`.
  - Menambahkan `lib/core/theme/app_theme.dart`, `lib/core/routes/app_routes.dart` (15 rute layar), `lib/app.dart`, `lib/main.dart`, dan 15 placeholder screen di `lib/screens/`.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T02 - Splash Screen & Onboarding

- **Prompt Asli:** lanjutkan per task pengerjaanyakalau sudah task 2 suruh aku confirm dulu
- **Tindakan Agen:**
  - Menambahkan `lib/repositories/auth_repository.dart` untuk menyimpan/membaca `has_seen_onboarding` dan status sesi lokal.
  - Menambahkan `lib/providers/auth_provider.dart` (`AuthProvider` & `AuthScope`) untuk memuat sesi, konteks waktu lokal, serta menyelesaikan onboarding.
  - Mengimplementasikan `lib/screens/splash_screen.dart`, `lib/screens/onboarding_screen.dart`, dan menghubungkan `AuthScope` di `lib/app.dart`.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T03 - Login / Setup Awal & Auth Repository

- **Prompt Asli:** ayo lanjutkan ke to 3
- **Tindakan Agen:**
  - Menambahkan `lib/models/user_profile.dart` untuk menyimpan profil mahasiswa dan preferensi gaya bantuan asisten (`singkat`/`detail`, `tenang`/`proaktif`).
  - Memperluas `lib/repositories/auth_repository.dart` dan `lib/providers/auth_provider.dart` untuk `signIn`, `register`, `getCurrentProfile`, dan `signOut`.
  - Mengimplementasikan `lib/screens/login_setup_screen.dart` dengan validasi form nama/email/password, pilihan gaya asisten, serta state loading/error.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T04 - Mode Situasi / Konteks Aktif

- **Prompt Asli:** lanjutkan to 4 cukup flutter analyze  di to 8
- **Tindakan Agen:**
  - Menambahkan `lib/core/rules/context_mode_rules.dart` untuk 4 mode situasi (`Mode Kelas`, `Fokus Tugas`, `Minggu Ujian`, `Istirahat / Anti-Burnout`).
  - Menambahkan `lib/providers/context_mode_provider.dart` (`ContextModeProvider` & `ContextModeScope`) dan menghubungkannya di `lib/app.dart`.
  - Mengimplementasikan `lib/screens/context_mode_screen.dart` untuk memilih mode dan melihat dampaknya pada aturan prioritas.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T05 - Quick Capture (Catatan, Teks/Suara & Kamera/Galeri)

- **Prompt Asli:** lanjutkan ke to5
- **Tindakan Agen:**
  - Menambahkan `lib/models/quick_note.dart` dan `lib/repositories/note_repository.dart` untuk penyimpanan draft catatan lokal.
  - Menambahkan `lib/providers/note_provider.dart` (`NoteProvider` & `NoteScope`) dan menghubungkannya di `lib/app.dart`.
  - Mengimplementasikan `lib/screens/quick_capture_screen.dart` dengan input catatan, lampiran kamera/galeri, validasi, serta state loading/error.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T06 - Inbox / Hasil Olahan Asisten

- **Prompt Asli:** lanjutkan
- **Tindakan Agen:**
  - Menambahkan `lib/core/rules/inbox_classifier.dart` untuk klasifikasi deterministik catatan ke `task`, `schedule`, atau `note`.
  - Memperluas `lib/providers/note_provider.dart` dengan `classifyAllDrafts()` dan `convertToActionQueue()`.
  - Mengimplementasikan `lib/screens/inbox_screen.dart` dengan empty state, olah otomatis, dan konversi ke Action Queue.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T07 - Profil & Aturan Asisten (Assistant Rules)

- **Prompt Asli:** lanjutkan ke TO 7
- **Tindakan Agen:**
  - Memperluas `lib/models/user_profile.dart` dengan `activeStartHour`, `activeEndHour`, `maxDailyTasks`, dan helper `workloadIndicator()`.
  - Menambahkan `updateProfile()` di `lib/repositories/auth_repository.dart` dan `updateProfileAndRules()` di `lib/providers/auth_provider.dart`.
  - Mengimplementasikan `lib/screens/assistant_rules_screen.dart` dengan pengaturan jam aktif/istirahat, batas tugas harian, dan indikator beban kerja.
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-17 | T08 - Pengaturan Aplikasi, Privasi & Halaman About Tim

- **Prompt Asli:** lanjutkan ke TO 8
- **Tindakan Agen:**
  - Mengimplementasikan `lib/screens/settings_privacy_screen.dart` dengan pengaturan sinkronisasi otomatis, izin akses perangkat (Kamera/Galeri & Notifikasi), pembersihan cache lokal, dan bagian About Tim (Ripa & Marvello).
- **Verifikasi Mahasiswa:** [diisi mahasiswa setelah cek di HP & paham kodenya]

