import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

abstract class CacheStore {
  const CacheStore();

  static CacheStore? _instance;

  static CacheStore get instance {
    final i = _instance;
    if (i == null) {
      throw StateError(
        'CacheStore not initialized. Call CacheStore.initHive() before runApp().',
      );
    }
    return i;
  }

  static Future<CacheStore> initHive() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>('cache');
    _instance = HiveCacheStore._(box);
    return _instance!;
  }

  static CacheStore initMemory() {
    _instance = MemoryCacheStore();
    return _instance!;
  }

  List<Map<String, dynamic>>? readJsonList(String key);
  Future<void> writeJsonList(String key, List<Map<String, dynamic>> value);
  Map<String, dynamic>? readJsonObject(String key);
  Future<void> writeJsonObject(String key, Map<String, dynamic> value);
  String? readString(String key);
}

class HiveCacheStore extends CacheStore {
  HiveCacheStore._(this._box);

  final Box<dynamic> _box;

  @override
  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = _box.get(key);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList(growable: false);
      }
    }
    return null;
  }

  @override
  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    await _box.put(key, jsonEncode(value));
    await _box.put('${key}__ts', DateTime.now().toIso8601String());
  }

  @override
  Map<String, dynamic>? readJsonObject(String key) {
    final raw = _box.get(key);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
    }
    return null;
  }

  @override
  Future<void> writeJsonObject(String key, Map<String, dynamic> value) async {
    await _box.put(key, jsonEncode(value));
    await _box.put('${key}__ts', DateTime.now().toIso8601String());
  }

  @override
  String? readString(String key) {
    final raw = _box.get(key);
    return raw is String ? raw : null;
  }
}

class MemoryCacheStore extends CacheStore {
  final Map<String, Object?> _map = <String, Object?>{};

  @override
  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = _map[key];
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList(growable: false);
      }
    }
    return null;
  }

  @override
  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    _map[key] = jsonEncode(value);
    _map['${key}__ts'] = DateTime.now().toIso8601String();
  }

  @override
  Map<String, dynamic>? readJsonObject(String key) {
    final raw = _map[key];
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
    }
    return null;
  }

  @override
  Future<void> writeJsonObject(String key, Map<String, dynamic> value) async {
    _map[key] = jsonEncode(value);
    _map['${key}__ts'] = DateTime.now().toIso8601String();
  }

  @override
  String? readString(String key) {
    final raw = _map[key];
    return raw is String ? raw : null;
  }
}
