import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rencanakan/core/constants/supabase_config.dart';
import 'package:rencanakan/core/rules/context_mode_rules.dart';
import 'package:rencanakan/core/rules/task_priority_rules.dart';
import 'package:rencanakan/models/study_task.dart';
import 'package:rencanakan/providers/task_provider.dart';
import 'package:rencanakan/repositories/local_cache_store.dart';
import 'package:rencanakan/repositories/supabase_rest_client.dart';
import 'package:rencanakan/repositories/task_repository.dart';

void main() {
  group('T09-T12 Core Flow Tests', () {
    test('SupabaseConfig membaca .env dan mengabaikan placeholder', () {
      final tempDir = Directory.systemTemp.createTempSync('rencanakan_env_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final envFile = File('${tempDir.path}${Platform.pathSeparator}.env');
      envFile.writeAsStringSync(
        'SUPABASE_URL=https://demo.supabase.co\nSUPABASE_ANON_KEY=public-anon-demo\n',
      );

      final config = SupabaseConfig.load(envFilePath: envFile.path);
      expect(config.url, 'https://demo.supabase.co');
      expect(config.anonKey, 'public-anon-demo');
      expect(config.isConfigured, isTrue);
    });

    test('TaskPriorityRules mengurutkan tugas secara deterministik', () {
      final now = DateTime(2026, 12, 17, 10, 0);
      final urgent = StudyTask(
        id: '1',
        userId: 'u1',
        title: 'Latihan Ujian Basis Data',
        deadline: now.add(const Duration(hours: 4)),
        weight: 5,
        createdAt: now,
        updatedAt: now,
      );
      final relaxed = StudyTask(
        id: '2',
        userId: 'u1',
        title: 'Baca Referensi Tambahan',
        deadline: now.add(const Duration(days: 5)),
        weight: 1,
        createdAt: now,
        updatedAt: now,
      );

      final sorted = TaskPriorityRules.sortTasks(
        [relaxed, urgent],
        mode: ContextMode.examWeek,
        now: now,
      );

      expect(sorted.first.id, '1');
      final reason = TaskPriorityRules.buildPriorityReason(
        urgent,
        mode: ContextMode.examWeek,
        now: now,
      );
      expect(reason, contains('Minggu Ujian'));
    });

    test('TaskProvider CRUD, sub-step, catatan, dan lampiran foto lokal', () async {
      final tempDir = Directory.systemTemp.createTempSync('rencanakan_cache_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final repo = TaskRepository(
        cacheStore: LocalCacheStore(baseDirectory: tempDir),
        remoteClient: SupabaseRestClient(
          config: const SupabaseConfig(url: '', anonKey: ''),
        ),
        seedInitialData: false,
      );
      final provider = TaskProvider(repository: repo);

      final created = await provider.createTask(
        title: 'Kerjakan Modul T11',
        courseName: 'Pemrograman Mobile',
        deadline: DateTime.now().add(const Duration(hours: 12)),
        weight: 4,
      );
      expect(created, isTrue);
      expect(provider.tasks.length, 1);

      final taskId = provider.tasks.first.id;
      final addedStep = await provider.addStep(
        taskId: taskId,
        title: 'Tulis unit test',
      );
      expect(addedStep, isTrue);
      expect(provider.stepsFor(taskId).length, 1);

      final stepId = provider.stepsFor(taskId).first.id;
      await provider.toggleStep(taskId, stepId);
      expect(provider.stepsFor(taskId).first.isCompleted, isTrue);

      final savedNotes = await provider.saveTaskNotes(taskId, 'Catatan revisi');
      expect(savedNotes, isTrue);
      expect(provider.findById(taskId)?.description, 'Catatan revisi');

      final attached = await provider.attachTaskPhoto(
        taskId,
        localPath: 'local://camera/test.jpg',
      );
      expect(attached, isTrue);
      expect(
        provider.findById(taskId)?.localAttachmentPath,
        'local://camera/test.jpg',
      );

      await provider.deleteStep(taskId, stepId);
      expect(provider.stepsFor(taskId), isEmpty);

      await provider.deleteTask(taskId);
      expect(provider.tasks, isEmpty);
    });
  });
}
