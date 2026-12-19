import '../core/utils/uuid_generator.dart';

/// Model catatan cepat dari Quick Capture sebelum/sesudah diolah di Inbox
/// yang selaras dengan tabel `quick_notes` di Supabase.
class QuickNote {
  const QuickNote({
    required this.id,
    this.userId = UuidGenerator.defaultLocalUserId,
    required this.content,
    required this.createdAt,
    this.imagePath,
    this.imageUrl,
    this.isDraft = true,
    this.category = 'note',
    this.isConverted = false,
    this.convertedTaskId,
  });

  final String id;
  final String userId;
  final String content;
  final DateTime createdAt;
  final String? imagePath;
  final String? imageUrl;
  final bool isDraft;

  /// Kategori hasil olahan: `task`, `schedule`, atau `note`.
  final String category;
  final bool isConverted;
  final String? convertedTaskId;

  factory QuickNote.fromJson(Map<String, dynamic> json) {
    final rawUserId = (json['user_id'] ?? '').toString();
    return QuickNote(
      id: (json['id'] ?? '').toString(),
      userId: (rawUserId.isEmpty || rawUserId == 'local-user')
          ? UuidGenerator.defaultLocalUserId
          : rawUserId,
      content: (json['raw_text'] ?? json['content'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      imagePath: json['image_path']?.toString(),
      imageUrl: json['image_url']?.toString(),
      isDraft: json['is_processed'] == null
          ? (json['is_draft'] != false)
          : (json['is_processed'] != true),
      category: (json['suggested_type'] ?? json['category'] ?? 'note')
          .toString(),
      isConverted: json['is_converted'] == true ||
          json['converted_task_id'] != null,
      convertedTaskId: json['converted_task_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'raw_text': content,
      'image_path': imagePath,
      'image_url': imageUrl,
      'suggested_type': category,
      'is_processed': !isDraft,
      'is_converted': isConverted,
      'converted_task_id':
          (convertedTaskId != null && convertedTaskId!.isNotEmpty)
              ? convertedTaskId
              : null,
      'created_at': createdAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  QuickNote copyWith({
    String? id,
    String? userId,
    String? content,
    DateTime? createdAt,
    String? imagePath,
    String? imageUrl,
    bool? isDraft,
    String? category,
    bool? isConverted,
    String? convertedTaskId,
  }) {
    return QuickNote(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      isDraft: isDraft ?? this.isDraft,
      category: category ?? this.category,
      isConverted: isConverted ?? this.isConverted,
      convertedTaskId: convertedTaskId ?? this.convertedTaskId,
    );
  }
}
