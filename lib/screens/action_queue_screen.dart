import 'package:flutter/material.dart';

/// Placeholder layar Action Queue (akan diimplementasikan pada task terkait).
class ActionQueueScreen extends StatelessWidget {
  const ActionQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Action Queue')),
      body: const Center(
        child: Text('Action Queue'),
      ),
    );
  }
}
