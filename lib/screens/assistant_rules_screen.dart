import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../providers/auth_provider.dart';

/// Layar Profil & Aturan Asisten (jam aktif/istirahat dan batas tugas harian).
class AssistantRulesScreen extends StatefulWidget {
  const AssistantRulesScreen({super.key});

  @override
  State<AssistantRulesScreen> createState() => _AssistantRulesScreenState();
}

class _AssistantRulesScreenState extends State<AssistantRulesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  int _startHour = 7;
  int _endHour = 21;
  int _maxDailyTasks = 5;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final profile = AuthScope.of(context).currentProfile;
      if (profile != null) {
        _nameController.text = profile.name;
        _startHour = profile.activeStartHour;
        _endHour = profile.activeEndHour;
        _maxDailyTasks = profile.maxDailyTasks;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endHour <= _startHour) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jam mulai istirahat harus lebih besar dari jam mulai aktif.'),
        ),
      );
      return;
    }

    final auth = AuthScope.of(context);
    final ok = await auth.updateProfileAndRules(
      name: _nameController.text,
      activeStartHour: _startHour,
      activeEndHour: _endHour,
      maxDailyTasks: _maxDailyTasks,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil & aturan asisten tersimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final theme = Theme.of(context);
    final previewProfile = UserProfile(
      id: 'preview',
      name: _nameController.text,
      email: auth.currentProfile?.email ?? '',
      activeStartHour: _startHour,
      activeEndHour: _endHour,
      maxDailyTasks: _maxDailyTasks,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Aturan Asisten')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mahasiswa',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? 'Nama mahasiswa wajib diisi'
                      : null,
                ),
                const SizedBox(height: 20),
                Text(
                  'Jam Aktif & Istirahat',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _startHour,
                        decoration: const InputDecoration(labelText: 'Mulai Aktif'),
                        items: List.generate(
                          24,
                          (h) => DropdownMenuItem(
                            value: h,
                            child: Text('${h.toString().padLeft(2, '0')}:00'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => _startHour = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _endHour,
                        decoration: const InputDecoration(labelText: 'Mulai Istirahat'),
                        items: List.generate(
                          24,
                          (h) => DropdownMenuItem(
                            value: h,
                            child: Text('${h.toString().padLeft(2, '0')}:00'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) setState(() => _endHour = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Batas Maksimal Tugas Harian: $_maxDailyTasks tugas',
                  style: theme.textTheme.titleMedium,
                ),
                Slider(
                  value: _maxDailyTasks.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '$_maxDailyTasks',
                  onChanged: (v) => setState(() => _maxDailyTasks = v.round()),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.speed_rounded),
                    title: const Text('Simulasi Indikator Beban Kerja (3 tugas)'),
                    subtitle: Text(previewProfile.workloadIndicator(3)),
                  ),
                ),
                const SizedBox(height: 20),
                if (auth.errorMessage != null) ...[
                  Text(
                    auth.errorMessage!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: auth.isLoading ? null : _save,
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Aturan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
