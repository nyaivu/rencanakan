import 'dart:io';

import 'package:flutter/material.dart';

/// Widget thumbnail preview untuk lampiran foto lokal maupun URL cloud,
/// dengan fallback ikon apabila file tidak tersedia.
class AttachmentPreview extends StatelessWidget {
  const AttachmentPreview({
    super.key,
    this.path,
    this.imageUrl,
    this.size = 48,
    this.onTap,
  });

  final String? path;
  final String? imageUrl;
  final double size;
  final VoidCallback? onTap;

  static bool hasAttachment({String? path, String? imageUrl}) {
    final hasLocal = path != null && path.isNotEmpty;
    final hasUrl = imageUrl != null && imageUrl.startsWith('http');
    return hasLocal || hasUrl;
  }

  @override
  Widget build(BuildContext context) {
    final widget = _buildImage();
    if (onTap == null) return widget;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: widget,
    );
  }

  Widget _buildImage() {
    final localPath = path;
    final isLocalUri = localPath == null || localPath.startsWith('local://');
    final file = isLocalUri ? null : File(localPath);
    if (file != null && file.existsSync()) {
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

    final url = imageUrl;
    if (url != null && url.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              Icon(Icons.broken_image_outlined, size: size * 0.65),
        ),
      );
    }

    return Icon(Icons.image_outlined, size: size * 0.65);
  }
}

/// Dialog untuk melihat foto lampiran secara penuh dengan dukungan zoom (`InteractiveViewer`).
class AttachmentViewerDialog extends StatelessWidget {
  const AttachmentViewerDialog({
    super.key,
    this.localPath,
    this.imageUrl,
    this.title = 'Foto Terlampir',
  });

  final String? localPath;
  final String? imageUrl;
  final String title;

  static Future<void> show(
    BuildContext context, {
    String? localPath,
    String? imageUrl,
    String title = 'Foto Terlampir',
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => AttachmentViewerDialog(
        localPath: localPath,
        imageUrl: imageUrl,
        title: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = (localPath != null &&
            localPath!.isNotEmpty &&
            !localPath!.startsWith('local://'))
        ? File(localPath!)
        : null;
    final hasLocalFile = file != null && file.existsSync();
    final hasNetwork = imageUrl != null && imageUrl!.startsWith('http');

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(title),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Tutup',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.65,
              maxWidth: MediaQuery.of(context).size.width,
            ),
            child: hasLocalFile
                ? InteractiveViewer(
                    child: Image.file(
                      file,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const _MissingPhotoView(),
                    ),
                  )
                : hasNetwork
                    ? InteractiveViewer(
                        child: Image.network(
                          imageUrl!,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const SizedBox(
                              height: 220,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (_, _, _) => const _MissingPhotoView(),
                        ),
                      )
                    : const _MissingPhotoView(),
          ),
        ],
      ),
    );
  }
}

class _MissingPhotoView extends StatelessWidget {
  const _MissingPhotoView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, size: 56),
          SizedBox(height: 12),
          Text(
            'File foto tidak ditemukan di perangkat maupun cloud.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
