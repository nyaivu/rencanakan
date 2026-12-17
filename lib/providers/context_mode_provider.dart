import 'package:flutter/material.dart';

import '../core/rules/context_mode_rules.dart';

/// Provider untuk mengelola Mode Situasi aktif dan aturan prioritasnya.
class ContextModeProvider extends ChangeNotifier {
  ContextMode _activeMode = ContextMode.taskFocus;

  ContextMode get activeMode => _activeMode;

  /// Mengubah Mode Situasi aktif dan menyimpannya secara lokal.
  void setMode(ContextMode mode) {
    if (_activeMode == mode) return;
    _activeMode = mode;
    notifyListeners();
  }

  /// Mengembalikan batas tugas yang disarankan berdasarkan mode aktif.
  int get suggestedTaskLimit {
    return _activeMode == ContextMode.restAntiBurnout ? 2 : 10;
  }
}

/// InheritedNotifier untuk menyediakan [ContextModeProvider] ke widget tree.
class ContextModeScope extends InheritedNotifier<ContextModeProvider> {
  const ContextModeScope({
    super.key,
    required ContextModeProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ContextModeProvider of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ContextModeScope>();
    assert(scope != null, 'ContextModeScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
