import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheManager {
  final SharedPreferences _prefs;

  CacheManager(this._prefs);

  /// Saves data to cache with a timestamp
  Future<void> saveCache(String key, dynamic data) async {
    final cacheData = {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    };
    await _prefs.setString(key, jsonEncode(cacheData));
  }

  /// Retrieves data from cache if it is within the [maxAge] duration.
  /// Returns null if expired or not found.
  dynamic getCache(String key, Duration maxAge) {
    final cacheString = _prefs.getString(key);
    if (cacheString == null) return null;

    try {
      final cacheMap = jsonDecode(cacheString) as Map<String, dynamic>;
      final timestamp = cacheMap['timestamp'] as int;
      final data = cacheMap['data'];

      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();

      if (now.difference(cacheTime) <= maxAge) {
        return data;
      } else {
        // Cache expired
        _prefs.remove(key);
        return null;
      }
    } catch (e) {
      // In case of parsing error
      _prefs.remove(key);
      return null;
    }
  }

  /// Clears specific cache key
  Future<void> clearCache(String key) async {
    await _prefs.remove(key);
  }
}
