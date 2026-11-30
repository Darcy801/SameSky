class CityInfo {
  const CityInfo({
    required this.id,
    required this.zh,
    required this.en,
    required this.latitude,
    required this.longitude,
    required this.utcOffset,
  });

  final String id;
  final String zh;
  final String en;
  final double latitude;
  final double longitude;
  final int utcOffset;

  String name(bool english) => english ? en : zh;

  DateTime get localNow =>
      DateTime.now().toUtc().add(Duration(hours: utcOffset));

  /// 当地时间的 HH:mm，用来显示两个城市的时差。
  String get localClock {
    final now = localNow;
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  int get localHour => localNow.hour;

  bool get isNight => localHour < 6 || localHour >= 19;

  String get utcLabel => 'UTC${utcOffset >= 0 ? '+' : ''}$utcOffset';
}

const List<CityInfo> kCities = [
  CityInfo(
    id: 'shanghai',
    zh: '上海',
    en: 'Shanghai',
    latitude: 31.23,
    longitude: 121.47,
    utcOffset: 8,
  ),
  CityInfo(
    id: 'beijing',
    zh: '北京',
    en: 'Beijing',
    latitude: 39.90,
    longitude: 116.40,
    utcOffset: 8,
  ),
  CityInfo(
    id: 'tokyo',
    zh: '东京',
    en: 'Tokyo',
    latitude: 35.68,
    longitude: 139.69,
    utcOffset: 9,
  ),
  CityInfo(
    id: 'seoul',
    zh: '首尔',
    en: 'Seoul',
    latitude: 37.57,
    longitude: 126.98,
    utcOffset: 9,
  ),
  CityInfo(
    id: 'singapore',
    zh: '新加坡',
    en: 'Singapore',
    latitude: 1.35,
    longitude: 103.82,
    utcOffset: 8,
  ),
  CityInfo(
    id: 'sydney',
    zh: '悉尼',
    en: 'Sydney',
    latitude: -33.87,
    longitude: 151.21,
    utcOffset: 11,
  ),
  CityInfo(
    id: 'london',
    zh: '伦敦',
    en: 'London',
    latitude: 51.51,
    longitude: -0.13,
    utcOffset: 0,
  ),
  CityInfo(
    id: 'paris',
    zh: '巴黎',
    en: 'Paris',
    latitude: 48.86,
    longitude: 2.35,
    utcOffset: 1,
  ),
  CityInfo(
    id: 'newyork',
    zh: '纽约',
    en: 'New York',
    latitude: 40.71,
    longitude: -74.01,
    utcOffset: -5,
  ),
];

CityInfo cityById(String id) {
  for (final city in kCities) {
    if (city.id == id) return city;
  }
  return kCities.first;
}

/// 世界心情页固定的四个城市，覆盖四个时区。
const List<String> kWorldCityIds = ['shanghai', 'tokyo', 'london', 'newyork'];
