import 'package:flutter/material.dart';

import '../core/rules/inbox_classifier.dart';
import '../core/utils/uuid_generator.dart';
import '../models/quick_note.dart';
import '../repositories/note_repository.dart';

/// Provider untuk mengelola state Quick Capture dan daftar catatan lokal.
class NoteProvider extends ChangeNotifier {
  NoteProvider({NoteRepository? repository})
      : _repository = repository ?? NoteRepository();

  final NoteRepository _repository;

  List<QuickNote> _notes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<QuickNote> get notes => _notes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get lastSyncWarning => _repository.lastSyncWarning;
  bool get isCloudConfigured => _repository.isCloudConfigured;

  /// Memuat seluruh catatan dari penyimpanan lokal.
  Future<void> loadNotes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notes = await _repository.getAllNotes();
    } catch (e) {
      _errorMessage = 'Gagal memuat catatan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menyimpan catatan cepat baru ke draft lokal.
  Future<bool> addQuickNote({
    required String content,
    String? imagePath,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty && (imagePath == null || imagePath.isEmpty)) {
      _errorMessage = 'Isi catatan atau lampirkan foto terlebih dahulu.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final note = QuickNote(
        id: UuidGenerator.v4(),
        userId: UuidGenerator.currentUserId(),
        content: trimmed.isEmpty ? 'Lampiran foto papan tulis' : trimmed,
        createdAt: DateTime.now(),
        imagePath: imagePath,
        isDraft: true,
      );
      await _repository.saveDraft(note);
      _notes = await _repository.getAllNotes();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan draft: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui catatan (digunakan oleh Inbox pada task berikutnya).
  Future<void> updateNote(QuickNote note) async {
    await _repository.updateNote(note);
    _notes = await _repository.getAllNotes();
    notifyListeners();
  }

  /// Mengklasifikasikan seluruh draft catatan secara deterministik.
  Future<void> classifyAllDrafts() async {
    for (final note in _notes) {
      if (note.isDraft) {
        final category = InboxClassifier.classify(note.content);
        await _repository.updateNote(
          note.copyWith(category: category, isDraft: false),
        );
      }
    }
    _notes = await _repository.getAllNotes();
    notifyListeners();
  }

  /// Mengonversi catatan Inbox menjadi item siap tindak lanjut (Action Queue).
  Future<void> convertToActionQueue(
    String noteId, {
    String? convertedTaskId,
  }) async {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index == -1) return;
    final target = _notes[index];
    await _repository.updateNote(
      target.copyWith(
        category: 'task',
        isDraft: false,
        isConverted: true,
        convertedTaskId: convertedTaskId,
      ),
    );
    _notes = await _repository.getAllNotes(preferRemote: false);
    notifyListeners();
  }
}

/// InheritedNotifier untuk menyediakan [NoteProvider] ke widget tree.
class NoteScope extends InheritedNotifier<NoteProvider> {
  const NoteScope({
    super.key,
    required NoteProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static NoteProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NoteScope>();
    assert(scope != null, 'NoteScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
