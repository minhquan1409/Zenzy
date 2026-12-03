import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class LocalDatabaseService {
  static const String _cacheBoxName = 'zenzy_offline_cache';
  static const String _outboxBoxName = 'zenzy_outbox_queue';

  late Box<String> _cacheBox;
  late Box<String> _outboxBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _cacheBox = await Hive.openBox<String>(_cacheBoxName);
    _outboxBox = await Hive.openBox<String>(_outboxBoxName);
  }

  // Lưu dữ liệu JSON đã tải để đọc khi mất mạng (Map, Feed, Events...)
  Future<void> saveCache(String key, Map<String, dynamic> jsonData) async {
    await _cacheBox.put(key, jsonEncode(jsonData));
  }

  Map<String, dynamic>? getCache(String key) {
    final raw = _cacheBox.get(key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearCache() => _cacheBox.clear();

  // Quản lý hàng đợi hành động khi ngoại tuyến (Outbox - NFR-06)
  Box<String> get outboxBox => _outboxBox;
}