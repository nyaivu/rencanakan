import 'dart:io';

import 'package:flutter/material.dart';

/// Widget thumbnail preview untuk lampiran foto lokal dengan fallback ikon
/// apabila path berasal dari stub/test atau file tidak ditemukan.
class AttachmentPreview extends StatelessWidget {
  const AttachmentPreview({
    super.key,
    required this.path,
    this.size = 48,
  });

  final String path;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isLocalUri = path.startsWith('local://');
    final file = isLocalUri ? null : File(path);
    final exists = file != null && file.existsSync();

    if (!exists) {
      return Icon(Icons.image_outlined, size: size * 0.65);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        file,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            Icon(Icons.broken_image_outlined, size: size * 0.65),
      ),
    );
  }
}
