import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/utils/attachment_preview.dart';
import '../core/utils/media_picker_helper.dart';
import '../providers/note_provider.dart';

/// Layar Quick Capture untuk mencatat instruksi dosen atau foto papan tulis sebagai draft lokal.
class QuickCaptureScreen extends StatefulWidget {
  const QuickCaptureScreen({super.key});

  @override
  State<QuickCaptureScreen> createState() => _QuickCaptureScreenState();
}

class _QuickCaptureScreenState extends State<QuickCaptureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  String? _selectedImagePath;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool _isPickingImage = false;

  Future<void> _attachFromSource(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final path = await MediaPickerHelper.pickImage(source);
      if (!mounted || path == null) return;
      setState(() => _selectedImagePath = path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _saveDraft() async {
    final hasText = _noteController.text.trim().isNotEmpty;
    final hasImage = _selectedImagePath != null;

    if (!hasText && !hasImage) {
      _formKey.currentState?.validate();
      return;
    }

    final noteProvider = NoteScope.of(context);
    final ok = await noteProvider.addQuickNote(
      content: _noteController.text,
      imagePath: _selectedImagePath,
    );

    if (!mounted) return;
    if (ok) {
      _noteController.clear();
      setState(() => _selectedImagePath = null);
      final warning = noteProvider.lastSyncWarning;
      final message = warning != null
          ? 'Draft tersimpan lokal (sync cloud gagal: $warning)'
          : noteProvider.isCloudConfigured
              ? 'Draft & lampiran tersimpan ke lokal dan cloud.'
              : 'Draft tersimpan lokal (mode offline / .env belum aktif).';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = NoteScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Capture')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Catat cepat instruksi dosen, ide, atau foto papan tulis. Tersimpan sebagai draft lokal meski offline.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Cepat',
                    hintText: 'Contoh: Kumpulkan laporan praktikum Jumat jam 17.00',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if ((value?.trim().isEmpty ?? true) &&
                        _selectedImagePath == null) {
                      return 'Isi catatan atau lampirkan foto terlebih dahulu';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPickingImage
                            ? null
                            : () => _attachFromSource(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Kamera'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPickingImage
                            ? null
                            : () => _attachFromSource(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galeri'),
                      ),
                    ),
                  ],
                ),
                if (_selectedImagePath != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: AttachmentPreview(path: _selectedImagePath!),
                      title: const Text('Lampiran foto siap disimpan'),
                      subtitle: Text(
                        _selectedImagePath!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _selectedImagePath = null),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (noteProvider.errorMessage != null) ...[
                  Text(
                    noteProvider.errorMessage!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton.icon(
                  onPressed: noteProvider.isLoading ? null : _saveDraft,
                  icon: noteProvider.isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Simpan Draft Lokal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
