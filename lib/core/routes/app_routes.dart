import 'package:flutter/material.dart';

import '../../screens/action_queue_screen.dart';
import '../../screens/activity_history_screen.dart';
import '../../screens/assistant_rules_screen.dart';
import '../../screens/briefing_home_screen.dart';
import '../../screens/calendar_density_screen.dart';
import '../../screens/context_mode_screen.dart';
import '../../screens/inbox_screen.dart';
import '../../screens/login_setup_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/preflight_screen.dart';
import '../../screens/quick_capture_screen.dart';
import '../../screens/settings_privacy_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/task_detail_screen.dart';

/// Konstanta rute dan generator navigasi untuk 15 layar fungsional Rencanakan.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String loginSetup = '/login-setup';
  static const String briefingHome = '/briefing-home';
  static const String contextMode = '/context-mode';
  static const String actionQueue = '/action-queue';
  static const String taskDetail = '/task-detail';
  static const String preflight = '/preflight';
  static const String quickCapture = '/quick-capture';
  static const String inbox = '/inbox';
  static const String calendarDensity = '/calendar-density';
  static const String activityHistory = '/activity-history';
  static const String notifications = '/notifications';
  static const String assistantRules = '/assistant-rules';
  static const String settingsPrivacy = '/settings-privacy';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        onboarding: (_) => const OnboardingScreen(),
        loginSetup: (_) => const LoginSetupScreen(),
        briefingHome: (_) => const BriefingHomeScreen(),
        contextMode: (_) => const ContextModeScreen(),
        actionQueue: (_) => const ActionQueueScreen(),
        taskDetail: (_) => const TaskDetailScreen(),
        preflight: (_) => const PreflightScreen(),
        quickCapture: (_) => const QuickCaptureScreen(),
        inbox: (_) => const InboxScreen(),
        calendarDensity: (_) => const CalendarDensityScreen(),
        activityHistory: (_) => const ActivityHistoryScreen(),
        notifications: (_) => const NotificationsScreen(),
        assistantRules: (_) => const AssistantRulesScreen(),
        settingsPrivacy: (_) => const SettingsPrivacyScreen(),
      };
}
