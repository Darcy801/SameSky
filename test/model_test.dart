import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:samesky/models/sky_entry.dart';
import 'package:samesky/services/weather_api.dart';
import 'package:samesky/state/settings_model.dart';
import 'package:samesky/state/sky_model.dart';
import 'package:samesky/utils/dates.dart';

void main() {
  group('天气代码映射', () {
    test('晴天只有 0', () {
      expect(WeatherApi.moodFromCode(0), Mood.sunny);
      expect(WeatherApi.moodFromCode(1), Mood.cloudy);
      expect(WeatherApi.moodFromCode(3), Mood.cloudy);
    });

    test('雨、雪、雷各自落在自己的区间', () {
      expect(WeatherApi.moodFromCode(61), Mood.rainy);
      expect(WeatherApi.moodFromCode(80), Mood.rainy);
      expect(WeatherApi.moodFromCode(71), Mood.snowy);
      expect(WeatherApi.moodFromCode(95), Mood.thunder);
      expect(WeatherApi.moodFromCode(99), Mood.thunder);
    });

    test('未知代码不报错，落在阴天', () {
      expect(WeatherApi.moodFromCode(30), Mood.cloudy);
    });
  });

  group('日期工具', () {
    test('dayKey 补零', () {
      expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
    });

    test('daysInMonth 处理闰年', () {
      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2026, 2), 28);
      expect(daysInMonth(2026, 11), 30);
    });
  });

  test('记录可以序列化再读回来', () {
    const entry = SkyEntry(date: '2026-11-28', mood: Mood.rainy, note: '今天下雨');
    final restored = SkyEntry.fromJson(entry.date, entry.toJson());
    expect(restored.mood, Mood.rainy);
    expect(restored.note, '今天下雨');
  });

  group('SkyModel', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('配对码只接受四位数字', () async {
      final sky = SkyModel();
      await sky.load();

      expect(sky.isValidCode('1234'), isTrue);
      expect(sky.pairError('12'), 'format');
      expect(sky.pairError('abcd'), 'format');
      expect(sky.pairError(sky.ownCode), 'self');
    });

    test('配对后从第 1 天算起，并且能生成 TA 的心情', () async {
      final sky = SkyModel();
      await sky.load();

      expect(await sky.pairWith('0000'), isTrue);
      expect(sky.paired, isTrue);
      expect(sky.pairedDays, 1);
      expect(sky.partnerMoodFor(DateTime.now()), isNotNull);
      expect(sky.partnerNoteIndexFor(DateTime.now()), inInclusiveRange(0, 11));
    });

    test('配对前的日期没有 TA 的记录', () async {
      final sky = SkyModel();
      await sky.load();
      await sky.pairWith('0000');

      final before = DateTime.now().subtract(const Duration(days: 3));
      expect(sky.partnerMoodFor(before), isNull);
    });

    test('心情记录写入后，重新加载仍然存在', () async {
      final sky = SkyModel();
      await sky.load();
      final today = DateTime.now();
      await sky.saveEntry(
        SkyEntry(date: dayKey(today), mood: Mood.snowy, note: '第一场雪'),
      );

      final reloaded = SkyModel();
      await reloaded.load();

      expect(reloaded.entryFor(today)?.note, '第一场雪');
      expect(reloaded.entryFor(today)?.mood, Mood.snowy);
      expect(reloaded.todayCount, 1);
    });

    test('解除配对会清掉 TA 的记录', () async {
      final sky = SkyModel();
      await sky.load();
      await sky.pairWith('0000');
      await sky.unpair();

      expect(sky.paired, isFalse);
      expect(sky.partnerMoodFor(DateTime.now()), isNull);
    });
  });

  test('界面设置会持久化', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsModel();
    await settings.load();

    expect(settings.english, isFalse);
    await settings.setEnglish(true);
    await settings.setMyCity('tokyo');
    await settings.setPartnerCity('paris');
    await settings.setWorldEnabled(false);

    final reloaded = SettingsModel();
    await reloaded.load();
    expect(reloaded.english, isTrue);
    expect(reloaded.myCityId, 'tokyo');
    expect(reloaded.partnerCityId, 'paris');
    expect(reloaded.worldEnabled, isFalse);
  });
}
