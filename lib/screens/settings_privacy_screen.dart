import 'package:flutter/material.dart';

/// Layar Pengaturan Aplikasi, Privasi, Pembersihan Cache, dan About Tim.
class SettingsPrivacyScreen extends StatefulWidget {
  const SettingsPrivacyScreen({super.key});

  @override
  State<SettingsPrivacyScreen> createState() => _SettingsPrivacyScreenState();
}

class _SettingsPrivacyScreenState extends State<SettingsPrivacyScreen> {
  bool _autoSyncEnabled = true;
  bool _cameraPermissionGranted = true;
  bool _notificationPermissionGranted = true;
  String _cacheSizeLabel = '12.4 MB';

  Future<void> _clearCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan Cache?'),
        content: const Text(
          'Cache lokal dan lampiran sementara akan dihapus tanpa menghapus data tugas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Bersihkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _cacheSizeLabel = '0 MB');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cache lokal berhasil dibersihkan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan & Privasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Sinkronisasi & Data', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sinkronisasi Cloud Otomatis'),
                  subtitle: const Text(
                    'Sinkronkan catatan dan tugas saat koneksi tersedia',
                  ),
                  value: _autoSyncEnabled,
                  onChanged: (v) => setState(() => _autoSyncEnabled = v),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Bersihkan Cache Lokal'),
                  subtitle: Text('Ukuran cache saat ini: $_cacheSizeLabel'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _clearCache,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Izin Akses Perangkat', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Kamera & Galeri'),
                  subtitle: const Text(
                    'Untuk melampirkan foto papan tulis di Quick Capture',
                  ),
                  value: _cameraPermissionGranted,
                  onChanged: (v) =>
                      setState(() => _cameraPermissionGranted = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Notifikasi Lokal'),
                  subtitle: const Text(
                    'Untuk pengingat jadwal kelas dan Pre-Flight',
                  ),
                  value: _notificationPermissionGranted,
                  onChanged: (v) =>
                      setState(() => _notificationPermissionGranted = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('About Tim Pengembang', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Ripa'),
                  subtitle: Text('NIM: 2455011011 • Anggota A (T01–T08)'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Marvello'),
                  subtitle: Text('NIM: 2455011013 • Anggota B (T09–T15)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
