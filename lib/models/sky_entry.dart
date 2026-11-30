/// 心情类型。天气接口的 weather_code 会被映射到这里的五种心情。
enum Mood { sunny, cloudy, rainy, thunder, snowy }

Mood moodFromName(String? name) {
  for (final mood in Mood.values) {
    if (mood.name == name) return mood;
  }
  return Mood.sunny;
}

class SkyEntry {
  const SkyEntry({
    required this.date,
    required this.mood,
    required this.note,
  });

  /// yyyy-MM-dd
  final String date;
  final Mood mood;
  final String note;

  Map<String, dynamic> toJson() => {'mood': mood.name, 'note': note};

  factory SkyEntry.fromJson(String date, Map<String, dynamic> json) {
    return SkyEntry(
      date: date,
      mood: moodFromName(json['mood'] as String?),
      note: (json['note'] as String?) ?? '',
    );
  }
}

class CityWeather {
  const CityWeather({
    required this.cityId,
    required this.mood,
    required this.temperature,
    required this.fetchedAt,
  });

  final String cityId;
  final Mood mood;
  final double? temperature;
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => {
        'mood': mood.name,
        'temp': temperature,
        'at': fetchedAt.toIso8601String(),
      };

  factory CityWeather.fromJson(String cityId, Map<String, dynamic> json) {
    return CityWeather(
      cityId: cityId,
      mood: moodFromName(json['mood'] as String?),
      temperature: (json['temp'] as num?)?.toDouble(),
      fetchedAt:
          DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class WeatherException implements Exception {
  WeatherException(this.message);
  final String message;

  @override
  String toString() => message;
}
