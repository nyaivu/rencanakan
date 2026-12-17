# Arsitektur Aplikasi — Rencanakan

## 1. Pola Arsitektur: Screen – Provider – Repository

- **Screen (`lib/screens/`):** Menampilkan UI, menangkap input/validasi form, serta merender _state_ `loading`, `empty`, `error`, dan `success` tanpa meletakkan _query_ database atau _logic_ jaringan langsung di _widget_.
- **Provider (`lib/providers/`):** Mengelola _state_ fitur, memanggil _use case_ / aturan _context-aware_ (prioritas tugas, mode situasi, skor kepadatan, konversi _inbox_), dan meneruskan hasil ke `Screen`.
- **Repository (`lib/repositories/`):** Menjadi perantara tunggal ke sumber data _cloud_ (Supabase/REST) dan penyimpanan lokal (SQLite / penyimpanan lokal terstruktur), termasuk manajemen _cache_, _draft_ lokal, dan _error mapping_.

## 2. Rekomendasi Struktur Folder

```text
lib/
  main.dart
  app.dart
  core/
    constants/
    errors/
    rules/          # Logika deterministik prioritas, mode situasi & kepadatan
    utils/
  models/
    user_profile.dart
    study_task.dart
    task_step.dart
    study_schedule.dart
    quick_note.dart
    preflight_item.dart
    activity_log.dart
    app_notification.dart
  repositories/
    auth_repository.dart
    task_repository.dart
    schedule_repository.dart
    note_repository.dart
    preflight_repository.dart
    notification_repository.dart
  providers/
    auth_provider.dart
    context_mode_provider.dart
    task_provider.dart
    schedule_provider.dart
    note_provider.dart
    preflight_provider.dart
    notification_provider.dart
  screens/
    splash_screen.dart
    onboarding_screen.dart
    login_setup_screen.dart
    briefing_home_screen.dart
    context_mode_screen.dart
    action_queue_screen.dart
    task_detail_screen.dart
    preflight_screen.dart
    quick_capture_screen.dart
    inbox_screen.dart
    calendar_density_screen.dart
    activity_history_screen.dart
    notifications_screen.dart
    assistant_rules_screen.dart
    settings_privacy_screen.dart
```
