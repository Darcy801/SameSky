import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/sky_entry.dart';
import '../services/weather_api.dart';

/// 统一管理城市天气：先读缓存，再请求网络，失败时保留上一次的天空。
class WeatherModel extends ChangeNotifier {
  WeatherModel(this._api);

  static const String cacheKey = 'sky_weather_cache';

  final WeatherApi _api;
  final Map<String, CityWeather> _data = {};
  final Set<String> _loading = {};
  final Map<String, String> _errors = {};

  DateTime? _updatedAt;
  bool _fromCache = false;
  bool _fetching = false;
  bool _cacheLoaded = false;

  DateTime? get updatedAt => _updatedAt;
  bool get fromCache => _fromCache;
  bool get fetching => _fetching;
  bool get cacheLoaded => _cacheLoaded;

  CityWeather? weatherFor(String cityId) => _data[cityId];
  Mood? moodFor(String cityId) => _data[cityId]?.mood;
  bool isLoading(String cityId) => _loading.contains(cityId);
  String? errorFor(String cityId) => _errors[cityId];

  bool get hasAnyError => _errors.isNotEmpty;

  Future<void> loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _updatedAt = DateTime.tryParse(map['updatedAt'] as String? ?? '');
        final cities = map['cities'];
        if (cities is Map<String, dynamic>) {
          cities.forEach((id, value) {
            if (value is Map<String, dynamic>) {
              _data[id] = CityWeather.fromJson(id, value);
            }
          });
          _fromCache = _data.isNotEmpty;
        }
      }
    } catch (_) {
      // 缓存坏掉就当没有，等网络结果。
    }
    _cacheLoaded = true;
    notifyListeners();
  }

  Future<void> refreshAll(List<CityInfo> cities) async {
    if (_fetching || cities.isEmpty) return;
    _fetching = true;
    _errors.clear();
    notifyListeners();

    await Future.wait(cities.map(_fetchOne));

    _fetching = false;
    if (_errors.isEmpty) {
      _fromCache = false;
      _updatedAt = DateTime.now();
      await _saveCache();
    } else if (_data.isNotEmpty) {
      _fromCache = true;
    }
    notifyListeners();
  }

  Future<void> _fetchOne(CityInfo city) async {
    _loading.add(city.id);
    notifyListeners();
    try {
      final weather = await _api.fetchCity(city);
      _data[city.id] = weather;
      _errors.remove(city.id);
    } catch (error) {
      _errors[city.id] = error.toString();
    } finally {
      _loading.remove(city.id);
    }
  }

  Future<void> _saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      cacheKey,
      jsonEncode({
        'updatedAt': (_updatedAt ?? DateTime.now()).toIso8601String(),
        'cities': _data.map((key, value) => MapEntry(key, value.toJson())),
      }),
    );
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cacheKey);
    _data.clear();
    _errors.clear();
    _updatedAt = null;
    _fromCache = false;
    notifyListeners();
  }

  @visibleForTesting
  void seed(CityWeather weather) {
    _data[weather.cityId] = weather;
    notifyListeners();
  }
}
