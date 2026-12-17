import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/context_mode_provider.dart';
import 'providers/note_provider.dart';

/// Root widget aplikasi Rencanakan.
class RencanakanApp extends StatefulWidget {
  const RencanakanApp({super.key, this.authProvider});

  final AuthProvider? authProvider;

  @override
  State<RencanakanApp> createState() => _RencanakanAppState();
}

class _RencanakanAppState extends State<RencanakanApp> {
  late final AuthProvider _authProvider;
  late final ContextModeProvider _contextModeProvider;
  late final NoteProvider _noteProvider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.authProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _contextModeProvider = ContextModeProvider();
    _noteProvider = NoteProvider();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _authProvider.dispose();
    }
    _contextModeProvider.dispose();
    _noteProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      notifier: _authProvider,
      child: ContextModeScope(
        notifier: _contextModeProvider,
        child: NoteScope(
          notifier: _noteProvider,
          child: MaterialApp(
            title: 'Rencanakan',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
          ),
        ),
      ),
    );
  }
}
