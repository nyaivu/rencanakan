import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/utils/attachment_preview.dart';
import '../providers/note_provider.dart';
import '../providers/task_provider.dart';

/// Layar Inbox untuk mengolah catatan mentah Quick Capture menjadi poin tindakan.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          NoteScope.of(context).loadNotes();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = NoteScope.of(context);
    final notes = noteProvider.notes;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox Asisten'),
        actions: [
          if (notes.any((n) => n.isDraft))
            TextButton.icon(
              onPressed: noteProvider.classifyAllDrafts,
              icon: const Icon(Icons.auto_fix_high_outlined),
              label: const Text('Olah Otomatis'),
            ),
        ],
      ),
      body: noteProvider.isLoading && notes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 56,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Inbox masih kosong',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Catat instruksi dosen atau foto papan tulis lewat Quick Capture.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(AppRoutes.quickCapture);
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Buka Quick Capture'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => noteProvider.loadNotes(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final hasImage = AttachmentPreview.hasAttachment(
                        path: note.imagePath,
                        imageUrl: note.imageUrl,
                      );
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Chip(
                                    label: Text(note.category.toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const SizedBox(width: 8),
                                  if (note.isDraft)
                                    const Text(
                                      'Draft',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  const Spacer(),
                                  if (note.isConverted)
                                    const Icon(
                                      Icons.check_circle,
                                      size: 18,
                                      color: Colors.green,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(note.content),
                              if (hasImage) ...[
                                const SizedBox(height: 10),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => AttachmentViewerDialog.show(
                                    context,
                                    localPath: note.imagePath,
                                    imageUrl: note.imageUrl,
                                    title: 'Foto Quick Capture',
                                  ),
                                  child: Row(
                                    children: [
                                      AttachmentPreview(
                                        path: note.imagePath,
                                        imageUrl: note.imageUrl,
                                        size: 52,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Lampiran foto',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              note.imageUrl != null &&
                                                      note.imageUrl!
                                                          .startsWith('http')
                                                  ? 'Tersinkron ke cloud • Ketuk untuk lihat'
                                                  : 'Tersimpan lokal • Ketuk untuk lihat',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.open_in_full_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (!note.isConverted) ...[
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      final taskProvider =
                                          TaskScope.of(context);
                                      final created =
                                          await taskProvider.createTask(
                                        title: note.content,
                                        deadline: DateTime.now().add(
                                          const Duration(days: 1),
                                        ),
                                        localAttachmentPath: note.imagePath,
                                        attachmentUrl: note.imageUrl,
                                      );
                                      if (!created) return;
                                      final createdId =
                                          taskProvider.tasks.isNotEmpty
                                              ? taskProvider.tasks.first.id
                                              : null;
                                      await noteProvider.convertToActionQueue(
                                        note.id,
                                        convertedTaskId: createdId,
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Dikonversi dan dikirim ke Action Queue.',
                                          ),
                                        ),
                                      );
                                    },
                                    icon:
                                        const Icon(Icons.arrow_forward_rounded),
                                    label:
                                        const Text('Konversi ke Action Queue'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
