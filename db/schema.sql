-- Skema Database Aplikasi Rencanakan (PostgreSQL / Supabase)
-- Selaraskan dengan struktur model & repository pada docs/ARCHITECTURE.md

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Profil & Preferensi / Aturan Asisten Pengguna
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  nim TEXT NOT NULL DEFAULT '',
  study_program TEXT NOT NULL DEFAULT '',
  semester INT NOT NULL DEFAULT 1 CHECK (semester >= 1 AND semester <= 14),
  assistant_style TEXT NOT NULL DEFAULT 'singkat' CHECK (assistant_style IN ('singkat', 'detail')),
  proactive_level TEXT NOT NULL DEFAULT 'proaktif' CHECK (proactive_level IN ('tenang', 'proaktif')),
  active_mode TEXT NOT NULL DEFAULT 'kelas' CHECK (active_mode IN ('kelas', 'fokus', 'ujian', 'istirahat')),
  daily_task_limit INT NOT NULL DEFAULT 5 CHECK (daily_task_limit >= 1 AND daily_task_limit <= 30),
  active_start_hour INT NOT NULL DEFAULT 7 CHECK (active_start_hour >= 0 AND active_start_hour <= 23),
  active_end_hour INT NOT NULL DEFAULT 22 CHECK (active_end_hour >= 0 AND active_end_hour <= 23),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Daftar Tugas & Tindak Lanjut (Action Queue)
CREATE TABLE IF NOT EXISTS tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  course_name TEXT NOT NULL DEFAULT '',
  description TEXT NOT NULL DEFAULT '',
  deadline TIMESTAMPTZ NOT NULL,
  weight INT NOT NULL DEFAULT 3 CHECK (weight >= 1 AND weight <= 5),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'done')),
  priority_reason TEXT NOT NULL DEFAULT '',
  attachment_url TEXT,
  local_attachment_path TEXT,
  sync_status TEXT NOT NULL DEFAULT 'synced' CHECK (sync_status IN ('synced', 'pending_sync')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_tasks_user_deadline ON tasks (user_id, deadline);
CREATE INDEX IF NOT EXISTS idx_tasks_user_status ON tasks (user_id, status);

-- 3. Sub-langkah Eksekusi Tugas (Detail Tugas & Panduan Eksekusi)
CREATE TABLE IF NOT EXISTS task_steps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  sort_order INT NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_task_steps_task_order ON task_steps (task_id, sort_order);

-- 4. Jadwal Kuliah, Praktikum & Ujian (Kalender & Linimasa Kepadatan)
CREATE TABLE IF NOT EXISTS schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  course_name TEXT NOT NULL DEFAULT '',
  location_label TEXT NOT NULL DEFAULT '',
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  day_of_week INT CHECK (day_of_week >= 1 AND day_of_week <= 7),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_schedule_time_range CHECK (end_time > start_time)
);

CREATE INDEX IF NOT EXISTS idx_schedules_user_start ON schedules (user_id, start_time);

-- 5. Catatan Cepat & Hasil Olahan Inbox (Quick Capture & Inbox)
CREATE TABLE IF NOT EXISTS quick_notes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  raw_text TEXT NOT NULL DEFAULT '',
  voice_transcript TEXT,
  image_path TEXT,
  image_url TEXT,
  suggested_type TEXT NOT NULL DEFAULT 'note' CHECK (suggested_type IN ('task', 'schedule', 'note')),
  is_processed BOOLEAN NOT NULL DEFAULT FALSE,
  is_converted BOOLEAN NOT NULL DEFAULT FALSE,
  converted_task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_quick_notes_user_processed ON quick_notes (user_id, is_processed, created_at DESC);

-- Pastikan kolom baru tetap ditambahkan jika tabel quick_notes sudah dibuat sebelumnya
ALTER TABLE quick_notes
  ADD COLUMN IF NOT EXISTS is_converted BOOLEAN NOT NULL DEFAULT FALSE;

-- 6. Checklist Kesiapan Pra-Berangkat (Asisten Persiapan / Pre-Flight)
CREATE TABLE IF NOT EXISTS preflight_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  schedule_id UUID REFERENCES schedules(id) ON DELETE SET NULL,
  category TEXT NOT NULL DEFAULT 'kelas' CHECK (category IN ('kelas', 'praktikum', 'ujian')),
  item_name TEXT NOT NULL,
  is_checked BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_preflight_user_category ON preflight_items (user_id, category);

-- 7. Riwayat & Log Aktivitas
CREATE TABLE IF NOT EXISTS activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  action_type TEXT NOT NULL,
  summary TEXT NOT NULL,
  related_id UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_activity_logs_user_created ON activity_logs (user_id, created_at DESC);

-- 8. Pusat Notifikasi & Intervensi Cerdas
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  intervention_type TEXT NOT NULL DEFAULT 'reminder',
  scheduled_at TIMESTAMPTZ NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications (user_id, is_read, scheduled_at DESC);

-- 9. Row Level Security (RLS) per pengguna
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE quick_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE preflight_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_owner_all" ON profiles
  FOR ALL USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

CREATE POLICY "tasks_owner_all" ON tasks
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "task_steps_owner_all" ON task_steps
  FOR ALL USING (
    EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_steps.task_id AND tasks.user_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_steps.task_id AND tasks.user_id = auth.uid())
  );

CREATE POLICY "schedules_owner_all" ON schedules
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "quick_notes_owner_all" ON quick_notes
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "preflight_items_owner_all" ON preflight_items
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "activity_logs_owner_all" ON activity_logs
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "notifications_owner_all" ON notifications
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- 10. Storage Bucket untuk lampiran foto (Quick Capture & Detail Tugas)
INSERT INTO storage.buckets (id, name, public)
VALUES ('attachments', 'attachments', TRUE)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "attachments_public_insert" ON storage.objects
  FOR INSERT TO anon, authenticated
  WITH CHECK (bucket_id = 'attachments');

CREATE POLICY "attachments_public_update" ON storage.objects
  FOR UPDATE TO anon, authenticated
  USING (bucket_id = 'attachments')
  WITH CHECK (bucket_id = 'attachments');

CREATE POLICY "attachments_public_read" ON storage.objects
  FOR SELECT TO public
  USING (bucket_id = 'attachments');