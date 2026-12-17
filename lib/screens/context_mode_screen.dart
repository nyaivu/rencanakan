import 'package:flutter/material.dart';

import '../core/rules/context_mode_rules.dart';
import '../providers/context_mode_provider.dart';

/// Layar pemilihan Mode Situasi aktif yang memengaruhi aturan prioritas asisten.
class ContextModeScreen extends StatelessWidget {
  const ContextModeScreen({super.key});

  IconData _iconForMode(ContextMode mode) {
    switch (mode) {
      case ContextMode.classMode:
        return Icons.school_outlined;
      case ContextMode.taskFocus:
        return Icons.task_alt_rounded;
      case ContextMode.examWeek:
        return Icons.menu_book_rounded;
      case ContextMode.restAntiBurnout:
        return Icons.self_improvement_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = ContextModeScope.of(context);
    final activeMode = modeProvider.activeMode;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mode Situasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pilih situasi saat ini agar asisten menyesuaikan urutan dan batas tugas.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...ContextMode.values.map((mode) {
            final isSelected = mode == activeMode;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: isSelected
                    ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
                    : null,
                child: ListTile(
                  leading: Icon(
                    _iconForMode(mode),
                    color: isSelected ? theme.colorScheme.primary : null,
                  ),
                  title: Text(
                    mode.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(mode.description),
                      const SizedBox(height: 4),
                      Text(
                        'Aturan: ${mode.priorityRule}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                  onTap: () => modeProvider.setMode(mode),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
