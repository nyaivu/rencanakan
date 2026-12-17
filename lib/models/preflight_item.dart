/// Model item checklist kesiapan pra-berangkat yang selaras dengan tabel `preflight_items`.
class PreflightItem {
  const PreflightItem({
    required this.id,
    required this.userId,
    this.scheduleId,
    this.category = 'kelas',
    required this.itemName,
    this.isChecked = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String? scheduleId;

  /// Kategori kegiatan: `kelas`, `praktikum`, atau `ujian`.
  final String category;
  final String itemName;
  final bool isChecked;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PreflightItem.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return PreflightItem(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? 'local-user').toString(),
      scheduleId: json['schedule_id']?.toString(),
      category: (json['category'] ?? 'kelas').toString(),
      itemName: (json['item_name'] ?? '').toString(),
      isChecked: json['is_checked'] == true,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? now,
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? now,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'schedule_id': scheduleId,
      'category': category,
      'item_name': itemName,
      'is_checked': isChecked,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PreflightItem copyWith({
    String? id,
    String? userId,
    String? scheduleId,
    String? category,
    String? itemName,
    bool? isChecked,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PreflightItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      scheduleId: scheduleId ?? this.scheduleId,
      category: category ?? this.category,
      itemName: itemName ?? this.itemName,
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
