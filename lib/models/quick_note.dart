/// Model catatan cepat dari Quick Capture sebelum/sesudah diolah di Inbox.
class QuickNote {
  const QuickNote({
    required this.id,
    required this.content,
    required this.createdAt,
    this.imagePath,
    this.isDraft = true,
    this.category = 'note',
    this.isConverted = false,
  });

  final String id;
  final String content;
  final DateTime createdAt;
  final String? imagePath;
  final bool isDraft;

  /// Kategori hasil olahan: `task`, `schedule`, atau `note`.
  final String category;
  final bool isConverted;

  QuickNote copyWith({
    String? id,
    String? content,
    DateTime? createdAt,
    String? imagePath,
    bool? isDraft,
    String? category,
    bool? isConverted,
  }) {
    return QuickNote(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      imagePath: imagePath ?? this.imagePath,
      isDraft: isDraft ?? this.isDraft,
      category: category ?? this.category,
      isConverted: isConverted ?? this.isConverted,
    );
  }
}
