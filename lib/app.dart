import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/context_mode_provider.dart';
import 'providers/note_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/preflight_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/task_provider.dart';

/// Root widget aplikasi Rencanakan.
class RencanakanApp extends StatefulWidget {
  const RencanakanApp({
    super.key,
    this.authProvider,
    this.taskProvider,
    this.scheduleProvider,
    this.preflightProvider,
    this.notificationProvider,
  });

  final AuthProvider? authProvider;
  final TaskProvider? taskProvider;
  final ScheduleProvider? scheduleProvider;
  final PreflightProvider? preflightProvider;
  final NotificationProvider? notificationProvider;

  @override
  State<RencanakanApp> createState() => _RencanakanAppState();
}

class _RencanakanAppState extends State<RencanakanApp> {
  late final AuthProvider _authProvider;
  late final ContextModeProvider _contextModeProvider;
  late final NoteProvider _noteProvider;
  late final TaskProvider _taskProvider;
  late final ScheduleProvider _scheduleProvider;
  late final PreflightProvider _preflightProvider;
  late final NotificationProvider _notificationProvider;
  late final bool _ownsAuthProvider;
  late final bool _ownsTaskProvider;
  late final bool _ownsScheduleProvider;
  late final bool _ownsPreflightProvider;
  late final bool _ownsNotificationProvider;

  @override
  void initState() {
    super.initState();
    _ownsAuthProvider = widget.authProvider == null;
    _ownsTaskProvider = widget.taskProvider == null;
    _ownsScheduleProvider = widget.scheduleProvider == null;
    _ownsPreflightProvider = widget.preflightProvider == null;
    _ownsNotificationProvider = widget.notificationProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _contextModeProvider = ContextModeProvider();
    _noteProvider = NoteProvider();
    _taskProvider = widget.taskProvider ?? TaskProvider();
    _scheduleProvider = widget.scheduleProvider ?? ScheduleProvider();
    _preflightProvider = widget.preflightProvider ?? PreflightProvider();
    _notificationProvider =
        widget.notificationProvider ?? NotificationProvider();
  }

  @override
  void dispose() {
    if (_ownsAuthProvider) _authProvider.dispose();
    if (_ownsTaskProvider) _taskProvider.dispose();
    if (_ownsScheduleProvider) _scheduleProvider.dispose();
    if (_ownsPreflightProvider) _preflightProvider.dispose();
    if (_ownsNotificationProvider) _notificationProvider.dispose();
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
          child: TaskScope(
            notifier: _taskProvider,
            child: ScheduleScope(
              notifier: _scheduleProvider,
              child: PreflightScope(
                notifier: _preflightProvider,
                child: NotificationScope(
                  notifier: _notificationProvider,
                  child: MaterialApp(
                    title: 'Rencanakan',
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.lightTheme,
                    initialRoute: AppRoutes.splash,
                    routes: AppRoutes.routes,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
