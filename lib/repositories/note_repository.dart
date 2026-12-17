import '../models/quick_note.dart';

/// Repository untuk menyimpan dan mengelola catatan cepat (draft lokal).
class NoteRepository {
  final List<QuickNote> _localNotes = [];

  /// Mengambil seluruh catatan dari penyimpanan lokal.
  Future<List<QuickNote>> getAllNotes() async {
    return List.unmodifiable(_localNotes);
  }

  /// Menyimpan catatan baru sebagai draft lokal (aman saat offline).
  Future<QuickNote> saveDraft(QuickNote note) async {
    _localNotes.insert(0, note);
    return note;
  }

  /// Memperbarui catatan yang sudah ada di penyimpanan lokal.
  Future<void> updateNote(QuickNote updated) async {
    final index = _localNotes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      _localNotes[index] = updated;
    }
  }

  /// Menghapus catatan berdasarkan ID.
  Future<void> deleteNote(String id) async {
    _localNotes.removeWhere((n) => n.id == id);
  }
}
