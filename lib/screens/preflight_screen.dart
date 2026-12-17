import 'package:flutter/material.dart';

import '../providers/preflight_provider.dart';

/// Layar Asisten Persiapan (Pre-Flight / Readiness) untuk checklist perlengkapan
/// per jenis kegiatan (`kelas`, `praktikum`, `ujian`) dan estimasi keberangkatan.
class PreflightScreen extends StatefulWidget {
  const PreflightScreen({super.key});

  @override
  State<PreflightScreen> createState() => _PreflightScreenState();
}

class _PreflightScreenState extends State<PreflightScreen> {
  final _itemController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          PreflightScope.of(context).loadItems();
        }
      });
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  Future<void> _addItem(PreflightProvider provider) async {
    final text = _itemController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama perlengkapan terlebih dahulu.')),
      );
      return;
    }

    final ok = await provider.addItem(text);
    if (!mounted) return;
    if (ok) {
      _itemController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = PreflightScope.of(context);
    final items = provider.filteredItems;
    final checkedCount = items.where((i) => i.isChecked).length;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-Flight Readiness'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadItems(),
          ),
        ],
      ),
      body: provider.isLoading && provider.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null && provider.items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48),
                        const SizedBox(height: 12),
                        Text(provider.errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => provider.loadItems(),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'kelas', label: Text('Kelas')),
                        ButtonSegment(
                          value: 'praktikum',
                          label: Text('Praktikum'),
                        ),
                        ButtonSegment(value: 'ujian', label: Text('Ujian')),
                      ],
                      selected: {provider.selectedCategory},
                      onSelectionChanged: (selection) {
                        provider.setCategory(selection.first);
                      },
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Kesiapan ${provider.selectedCategory.toUpperCase()}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const Spacer(),
                                Text('$checkedCount/${items.length} siap'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: provider.readinessProgress,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: SwitchListTile(
                        secondary: const Icon(Icons.location_on_outlined),
                        title: const Text('Estimasi Lokasi & Waktu Berangkat'),
                        subtitle: Text(provider.departureAdvice),
                        value: provider.locationEnabled,
                        onChanged: provider.setLocationEnabled,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _itemController,
                            decoration: const InputDecoration(
                              hintText: 'Tambah perlengkapan...',
                            ),
                            onSubmitted: (_) => _addItem(provider),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _addItem(provider),
                          child: const Text('Tambah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Checklist untuk kategori ini masih kosong. Tambahkan perlengkapan di atas.',
                          ),
                        ),
                      )
                    else
                      ...items.map(
                        (item) => Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: item.isChecked,
                              onChanged: (_) => provider.toggleItem(item.id),
                            ),
                            title: Text(
                              item.itemName,
                              style: TextStyle(
                                decoration: item.isChecked
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => provider.deleteItem(item.id),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
