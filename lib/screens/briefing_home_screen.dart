import 'package:flutter/material.dart';

/// Placeholder layar Today's Briefing (akan diimplementasikan pada task terkait).
class BriefingHomeScreen extends StatelessWidget {
  const BriefingHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today's Briefing')),
      body: const Center(
        child: Text('Today's Briefing'),
      ),
    );
  }
}
