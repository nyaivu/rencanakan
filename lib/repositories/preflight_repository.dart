import '../models/preflight_item.dart';
import 'local_cache_store.dart';
import 'supabase_rest_client.dart';

/// Repository untuk mengelola checklist kesiapan (`preflight_items`)
/// dengan cache lokal (offline-first) dan sinkronisasi Supabase.
class PreflightRepository {
  PreflightRepository({
    LocalCacheStore? cacheStore,
    SupabaseRestClient? remoteClient,
    bool seedInitialData = true,
  })  : _cacheStore = cacheStore ?? LocalCacheStore(),
        _remoteClient = remoteClient ?? SupabaseRestClient(),
        _seedInitialData = seedInitialData;

  final LocalCacheStore _cacheStore;
  final SupabaseRestClient _remoteClient;
  final bool _seedInitialData;

  static const String _cacheKey = 'preflight_items_cache';

  Future<List<PreflightItem>> getItems({bool preferRemote = true}) async {
    final cachedRaw = await _cacheStore.readList(_cacheKey);
    var items = cachedRaw.map(PreflightItem.fromJson).toList();

    if (items.isEmpty && _seedInitialData) {
      items = _buildDefaultItems();
      await _saveCache(items);
    }

    if (preferRemote && _remoteClient.isConfigured) {
      try {
        final remoteRaw = await _remoteClient.fetchTable(
          'preflight_items',
          orderBy: 'created_at.asc',
        );
        final remoteItems = remoteRaw.map(PreflightItem.fromJson).toList();
        if (remoteItems.isNotEmpty) {
          items = remoteItems;
          await _saveCache(items);
        }
      } catch (_) {
        // Tetap gunakan cache lokal saat offline.
      }
    }

    return items;
  }

  Future<PreflightItem> addItem(PreflightItem item) async {
    final items = await getItems(preferRemote: false);
    final next = [...items, item];
    await _saveCache(next);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow('preflight_items', item.toJson());
      } catch (_) {}
    }
    return item;
  }

  Future<void> toggleItem(String id) async {
    final items = await getItems(preferRemote: false);
    PreflightItem? updatedTarget;
    final next = items.map((item) {
      if (item.id == id) {
        updatedTarget = item.copyWith(
          isChecked: !item.isChecked,
          updatedAt: DateTime.now(),
        );
        return updatedTarget!;
      }
      return item;
    }).toList();

    await _saveCache(next);
    if (updatedTarget != null && _remoteClient.isConfigured) {
      try {
        await _remoteClient.upsertRow(
          'preflight_items',
          updatedTarget!.toJson(),
        );
      } catch (_) {}
    }
  }

  Future<void> deleteItem(String id) async {
    final items = await getItems(preferRemote: false);
    final next = items.where((item) => item.id != id).toList();
    await _saveCache(next);

    if (_remoteClient.isConfigured) {
      try {
        await _remoteClient.deleteRow('preflight_items', id);
      } catch (_) {}
    }
  }

  Future<void> _saveCache(List<PreflightItem> items) async {
    await _cacheStore.writeList(
      _cacheKey,
      items.map((e) => e.toJson()).toList(),
    );
  }

  List<PreflightItem> _buildDefaultItems() {
    final now = DateTime.now();
    return [
      PreflightItem(
        id: 'pf-1',
        userId: 'local-user',
        category: 'kelas',
        itemName: 'Laptop & charger',
        isChecked: true,
        createdAt: now,
        updatedAt: now,
      ),
      PreflightItem(
        id: 'pf-2',
        userId: 'local-user',
        category: 'kelas',
        itemName: 'Buku catatan & alat tulis',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      PreflightItem(
        id: 'pf-3',
        userId: 'local-user',
        category: 'praktikum',
        itemName: 'Modul praktikum / flashdisk',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      PreflightItem(
        id: 'pf-4',
        userId: 'local-user',
        category: 'praktikum',
        itemName: 'Jas lab / kartu praktikum',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      PreflightItem(
        id: 'pf-5',
        userId: 'local-user',
        category: 'ujian',
        itemName: 'Kartu Tanda Mahasiswa (KTM) & Kartu Ujian',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      PreflightItem(
        id: 'pf-6',
        userId: 'local-user',
        category: 'ujian',
        itemName: 'Kalkulator / alat tulis cadangan',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
