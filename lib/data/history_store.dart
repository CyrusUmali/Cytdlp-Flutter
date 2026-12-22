import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/history_item.dart';

/// Persists the download list in SharedPreferences.
class HistoryStore {
  HistoryStore._();

  static const _key = 'history_v1';
  static const maxItems = 50;

  static Future<List<HistoryItem>> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload(); // another engine (the popup) may have written to it
      final raw = p.getString(_key);
      if (raw == null) return [];
      return (jsonDecode(raw) as List)
          .map((e) => HistoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<HistoryItem> items) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _key,
      jsonEncode(items.take(maxItems).map((e) => e.toJson()).toList()),
    );
  }
}
