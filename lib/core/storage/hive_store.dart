import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../errors/failures.dart';
import '../utils/json_utils.dart';

/// Names of every Hive box used by the app.
class HiveBoxes {
  HiveBoxes._();

  /// Editable working copy of each event's map, keyed by eventId.
  static const String draftMaps = 'draft_maps';

  /// Immutable published snapshots, keyed by versionId.
  static const String mapVersions = 'map_versions';

  /// Active published version per event, keyed by eventId.
  static const String publishedPointer = 'published_pointer';

  static const String session = 'session';
  static const String events = 'events';
  static const String settings = 'settings';

  static const List<String> all = [
    draftMaps,
    mapVersions,
    publishedPointer,
    session,
    events,
    settings,
  ];
}

/// Thin JSON document store over Hive. Values are stored as JSON-encoded
/// strings so that reads always produce clean `Map<String, dynamic>` trees
/// (Hive's native maps come back as `Map<dynamic, dynamic>`).
class HiveStore {
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Opens all boxes. Pass [path] in tests to use a temp directory instead of
  /// the platform app-documents directory.
  Future<void> init({String? path}) async {
    if (_initialized) return;
    if (path != null) {
      Hive.init(path);
    } else {
      await Hive.initFlutter();
    }
    for (final name in HiveBoxes.all) {
      await Hive.openBox<String>(name);
    }
    _initialized = true;
  }

  Box<String> box(String name) {
    if (!Hive.isBoxOpen(name)) {
      throw StorageFailure('Hive box "$name" is not open; call init() first.');
    }
    return Hive.box<String>(name);
  }

  Map<String, dynamic>? readJson(String boxName, String key) {
    final raw = box(boxName).get(key);
    if (raw == null) return null;
    try {
      return asJsonMap(jsonDecode(raw));
    } catch (e) {
      throw StorageFailure('Corrupt JSON in $boxName/$key', cause: e);
    }
  }

  List<Map<String, dynamic>> readAllJson(String boxName) {
    final b = box(boxName);
    return [
      for (final key in b.keys)
        if (readJson(boxName, key.toString()) case final json?) json,
    ];
  }

  Future<void> writeJson(
    String boxName,
    String key,
    Map<String, dynamic> json,
  ) async {
    try {
      await box(boxName).put(key, jsonEncode(json));
    } catch (e) {
      throw StorageFailure('Failed to write $boxName/$key', cause: e);
    }
  }

  String? readString(String boxName, String key) => box(boxName).get(key);

  Future<void> writeString(String boxName, String key, String value) =>
      box(boxName).put(key, value);

  bool containsKey(String boxName, String key) => box(boxName).containsKey(key);

  Iterable<String> keys(String boxName) =>
      box(boxName).keys.map((k) => k.toString());

  Future<void> delete(String boxName, String key) => box(boxName).delete(key);

  Future<void> clear(String boxName) => box(boxName).clear();

  Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }
}
