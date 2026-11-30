import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:samesky/pages/record_page.dart';
import 'package:samesky/services/weather_api.dart';
import 'package:samesky/state/settings_model.dart';
import 'package:samesky/state/sky_model.dart';
import 'package:samesky/state/weather_model.dart';
import 'package:samesky/theme/sky_theme.dart';

Future<SkyModel> _pumpRecordPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final settings = SettingsModel();
  await settings.load();
  final sky = SkyModel();
  await sky.load();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: sky),
        ChangeNotifierProvider.value(value: WeatherModel(WeatherApi())),
      ],
      child: MaterialApp(
        theme: SkyTheme.build(),
        home: const Scaffold(body: RecordPage()),
      ),
    ),
  );
  await tester.pump();
  return sky;
}

void main() {
  testWidgets('没选心情时提交给出提示', (tester) async {
    await _pumpRecordPage(tester);

    await tester.tap(find.text('放进天空'));
    await tester.pump();

    expect(find.text('先选一个今天的心情'), findsOneWidget);
  });

  testWidgets('选中心情但没写字时提示补一句话，且不写入记录', (tester) async {
    final sky = await _pumpRecordPage(tester);

    await tester.tap(find.byIcon(Icons.wb_sunny_rounded));
    await tester.pump();
    await tester.tap(find.text('放进天空'));
    await tester.pump();

    expect(find.text('写一句话再放进天空'), findsOneWidget);
    expect(sky.entryFor(DateTime.now()), isNull);
  });
}
