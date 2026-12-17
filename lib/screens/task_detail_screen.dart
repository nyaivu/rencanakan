import 'package:flutter/material.dart';

/// Placeholder layar Detail Tugas (akan diimplementasikan pada task terkait).
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tugas')),
      body: const Center(
        child: Text('Detail Tugas'),
      ),
    );
  }
}
