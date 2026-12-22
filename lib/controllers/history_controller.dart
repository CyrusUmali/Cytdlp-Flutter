import 'package:flutter/foundation.dart';

import '../data/history_store.dart';
import '../data/models/history_item.dart';
import '../data/ytdlp_service.dart';

/// The list of finished downloads shown on the Downloads screen.
class HistoryController extends ChangeNotifier {
  List<HistoryItem> _items = [];
  bool _loaded = false;

  List<HistoryItem> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  /// Reads from disk and drops entries whose file is gone.
  Future<void> load() async {
    final all = await HistoryStore.load();
    final valid = <HistoryItem>[];
    for (final h in all) {
      try {
        if (await YtDlp.exists(h.uri)) valid.add(h);
      } catch (_) {
        valid.add(h);
      }
    }
    if (valid.length != all.length) await HistoryStore.save(valid);
    _items = valid;
    _loaded = true;
    notifyListeners();
  }

  /// Re-reads first so entries added by the popup engine aren't overwritten.
  Future<void> add(HistoryItem item) async {
    final all = await HistoryStore.load();
    _items = [item, ...all.where((h) => h.name != item.name)]
        .take(HistoryStore.maxItems)
        .toList();
    await HistoryStore.save(_items);
    notifyListeners();
  }

  Future<void> remove(HistoryItem item, {bool deleteFile = false}) async {
    if (deleteFile) {
      try {
        await YtDlp.deleteFile(item.uri);
      } catch (_) {}
    }
    _items = _items.where((h) => h.id != item.id).toList();
    await HistoryStore.save(_items);
    notifyListeners();
  }

  Future<void> clear() async {
    _items = [];
    await HistoryStore.save(const []);
    notifyListeners();
  }
}
