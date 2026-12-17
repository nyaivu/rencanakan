# Aturan Kerja Agen AI — Rencanakan

Berkas ini menjadi panduan wajib bagi seluruh anggota tim dan agen AI saat mengembangkan proyek **Rencanakan**.

## 1. Sumber Rujukan Arsitektur & Konteks

- Selalu patuhi alur dan struktur pada `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/TASKS.md`.
- Gunakan arsitektur **Screen – Provider – Repository** secara konsisten:
  - `Screen` (`lib/screens/`): UI, validasi form, dan _state_ `loading` / `empty` / `error` / `success`.
  - `Provider` (`lib/providers/`): _state management_ dan aturan logika _context-aware_ (prioritas, mode situasi, kepadatan, konversi _inbox_).
  - `Repository` (`lib/repositories/`): akses data _cloud_ dan penyimpanan lokal (_cache_ / _draft_ / sinkronisasi).
- Jangan membuat _one-shot_ perubahan lintas banyak modul di luar task yang sedang dikerjakan. Kerjakan bertahap per ID task di `docs/TASKS.md`.

## 2. Keamanan & Kebersihan Kode

- **Dilarang keras** menuliskan API key, _secret key_, token, atau _password_ ke dalam kode sumber, konfigurasi yang ter-track Git, maupun berkas `ai-log`.
- Pastikan `.env` dan berkas kredensial lokal tetap diabaikan oleh `.gitignore`.
- Jangan meng-commit kode yang belum dipahami; jika diminta, jelaskan perubahan fungsi/alur kode baris demi baris atau tahap demi tahap agar anggota tim siap presentasi tanpa AI.

## 3. Konvensi Git & Penamaan

- Sertakan ID task pada pesan commit/PR (contoh: `T04: tambah mode situasi dan aturan prioritas`).
- Jaga agar perubahan terfokus pada file/modul yang relevan dengan task anggota masing-masing.

## Aturan Wajib Pencatatan AI-Log (Otomatis oleh Agen)

Setiap kali selesai mengerjakan satu task, fitur, atau perbaikan bug:

1. Agen WAJIB otomatis menambahkan catatan baru (append, jangan hapus catatan lama)
   ke berkas docs/ai-log/<NIM_atau_Nama>.md.
2. Isi setiap catatan wajib singkat dan memuat:

- Tanggal & ID Task (misal: 2026-12-10 | T03 - Form Laporan)
  - Prompt Asli: (salin persis perintah pengguna apa adanya, jangan diubah)
  - Tindakan Agen: (maks. 4 baris: ringkasan solusi & daftar file yang diubah)
  - Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

3. Dilarang menulis API key, token, atau password ke dalam ai-log.
