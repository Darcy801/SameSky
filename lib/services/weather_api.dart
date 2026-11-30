import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/sky_entry.dart';

/// Open-Meteo 不需要 key，课程演示可以直接请求真实天气。
class WeatherApi {
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();

  static const Duration timeout = Duration(seconds: 8);

  final http.Client _client;

  Future<CityWeather> fetchCity(CityInfo city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toStringAsFixed(2),
      'longitude': city.longitude.toStringAsFixed(2),
      'current': 'temperature_2m,weather_code',
      'timezone': 'auto',
    });

    final response = await _client.get(uri).timeout(timeout);

    if (response.statusCode != 200) {
      throw WeatherException('HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw WeatherException('返回格式不是对象');
    }
    final current = decoded['current'];
    if (current is! Map<String, dynamic>) {
      throw WeatherException('缺少 current 字段');
    }

    final code = (current['weather_code'] as num?)?.toInt();
    if (code == null) {
      throw WeatherException('缺少 weather_code');
    }

    return CityWeather(
      cityId: city.id,
      mood: moodFromCode(code),
      temperature: (current['temperature_2m'] as num?)?.toDouble(),
      fetchedAt: DateTime.now(),
    );
  }

  /// WMO weather code 到心情的映射。
  static Mood moodFromCode(int code) {
    if (code == 0) return Mood.sunny;
    if (code >= 1 && code <= 3) return Mood.cloudy;
    if (code == 45 || code == 48) return Mood.cloudy;
    if (code >= 51 && code <= 67) return Mood.rainy;
    if (code >= 71 && code <= 77) return Mood.snowy;
    if (code >= 80 && code <= 82) return Mood.rainy;
    if (code == 85 || code == 86) return Mood.snowy;
    if (code >= 95) return Mood.thunder;
    return Mood.cloudy;
  }
}
