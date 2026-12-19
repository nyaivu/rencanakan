import '../core/utils/uuid_generator.dart';
import '../models/quick_note.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk menyimpan dan mengelola catatan cepat (`quick_notes`)
/// secara persisten (cache lokal offline-first + sinkronisasi Supabase).
class NoteRepository {
  NoteRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient();

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;

  static const String _notesCacheKey = 'quick_notes_cache';

  String? _lastSyncWarning;
  String? get lastSyncWarning => _lastSyncWarning;
  bool get isCloudConfigured => _remoteClient.isConfigured;

  /// Mengambil seluruh catatan dari cache lokal dan menyinkronkan dengan Supabase bila aktif.
  Future<List<QuickNote>> getAllNotes({bool preferRemote = true}) async {
    final cachedRaw = await _cacheStore.readList(_notesCacheKey);
    var notes = cachedRaw.map(QuickNote.fromJson).toList();

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'quick_notes',
          orderBy: 'created_at.desc',
        );
        final remoteNotes = remoteRaw.map(QuickNote.fromJson).toList();
        if (remoteNotes.isNotEmpty) {
          final merged = <String, QuickNote>{
            for (final n in remoteNotes) n.id: n,
            for (final n in notes) n.id: n,
          };
          notes = merged.values.toList();
          await _saveCache(notes);
        }
      } catch (_) {
        // Tetap gunakan cache lokal saat offline.
      }
    }

    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  /// Menyimpan catatan baru sebagai draft lokal dan mencoba sinkronisasi ke Supabase.
  Future<QuickNote> saveDraft(QuickNote note) async {
    final notes = await getAllNotes(preferRemote: false);
    var saved = _normalizeUserId(note);

    if (_remoteClient.isConfigured) {
      _lastSyncWarning = null;
      saved = await _uploadAttachmentIfNeeded(saved);
      try {
        await _remoteClient.upsertRow('quick_notes', saved.toJson());
      } catch (e) {
        _lastSyncWarning = e.toString();
      }
    }

    final next = [saved, ...notes];
    await _saveCache(next);
    return saved;
  }

  /// Memperbarui catatan yang sudah ada di cache lokal dan Supabase.
  Future<void> updateNote(QuickNote updated) async {
    final notes = await getAllNotes(preferRemote: false);
    var target = _normalizeUserId(updated);

    if (_remoteClient.isConfigured) {
      target = await _uploadAttachmentIfNeeded(target);
      try {
        await _remoteClient.upsertRow('quick_notes', target.toJson());
      } catch (_) {}
    }

    final next = notes.map((n) => n.id == target.id ? target : n).toList();
    await _saveCache(next);
  }

  QuickNote _normalizeUserId(QuickNote note) {
    final current = UuidGenerator.currentUserId();
    if (note.userId == UuidGenerator.defaultLocalUserId &&
        current != UuidGenerator.defaultLocalUserId) {
      return note.copyWith(userId: current);
    }
    return note;
  }

  /// Menghapus catatan berdasarkan ID dari cache lokal dan Supabase.
  Future<void> deleteNote(String id) async {
    final notes = await getAllNotes(preferRemote: false);
    final next = notes.where((n) => n.id != id).toList();
    await _saveCache(next);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.deleteRow('quick_notes', id);
      } catch (_) {}
    }
  }

  Future<QuickNote> _uploadAttachmentIfNeeded(QuickNote note) async {
    final path = note.imagePath;
    if (path == null || path.isEmpty || path.startsWith('local://')) {
      return note;
    }
    if (note.imageUrl != null && note.imageUrl!.startsWith('http')) {
      return note;
    }
    try {
      final lower = path.toLowerCase();
      final ext = lower.endsWith('.png')
          ? 'png'
          : lower.endsWith('.webp')
              ? 'webp'
              : 'jpg';
      final url = await _remoteClient.uploadFile(
        bucket: 'attachments',
        objectPath: 'quick_notes/${note.id}.$ext',
        localFilePath: path,
      );
      return note.copyWith(imageUrl: url);
    } catch (e) {
      _lastSyncWarning = e.toString();
      return note;
    }
  }

  Future<void> _saveCache(List<QuickNote> notes) async {
    await _cacheStore.writeList(
      _notesCacheKey,
      notes.map((n) => n.toJson()).toList(),
    );
  }
}
