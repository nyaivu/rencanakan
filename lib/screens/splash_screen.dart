import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../providers/auth_provider.dart';

/// Layar pembuka yang memuat sesi lokal, konteks waktu, dan mengarahkan ke rute tujuan.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadSession());
    }
  }

  Future<void> _loadSession() async {
    final auth = AuthScope.of(context);
    await auth.initializeSession();
    if (!mounted || auth.errorMessage != null) return;

    final String targetRoute;
    if (!auth.hasSeenOnboarding) {
      targetRoute = AppRoutes.onboarding;
    } else if (!auth.hasActiveSession) {
      targetRoute = AppRoutes.loginSetup;
    } else {
      targetRoute = AppRoutes.briefingHome;
    }

    Navigator.of(context).pushReplacementNamed(targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event_note_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Rencanakan',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  auth.timeContextLabel.isNotEmpty
                      ? auth.timeContextLabel
                      : 'Memuat konteks waktu lokal...',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                if (auth.isLoading) const CircularProgressIndicator(),
                if (auth.errorMessage != null) ...[
                  Text(
                    auth.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _loadSession,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
