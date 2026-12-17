import 'package:flutter/material.dart';

/// Placeholder layar Riwayat Aktivitas (akan diimplementasikan pada task terkait).
class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: const Center(
        child: Text('Riwayat Aktivitas'),
      ),
    );
  }
}
