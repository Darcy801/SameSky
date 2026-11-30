import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_shell.dart';
import 'pages/pair_page.dart';
import 'pages/settings_page.dart';
import 'pages/world_page.dart';
import 'routes.dart';
import 'services/weather_api.dart';
import 'state/settings_model.dart';
import 'state/sky_model.dart';
import 'state/weather_model.dart';
import 'theme/sky_theme.dart';
import 'widgets/sky_canvas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SameSkyApp());
}

class SameSkyApp extends StatelessWidget {
  const SameSkyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsModel>(
          create: (_) => SettingsModel()..load(),
        ),
        ChangeNotifierProvider<SkyModel>(
          create: (_) => SkyModel()..load(),
        ),
        ChangeNotifierProvider<WeatherModel>(
          create: (_) => WeatherModel(WeatherApi())..loadCache(),
        ),
      ],
      child: MaterialApp(
        title: 'SameSky',
        debugShowCheckedModeBanner: false,
        theme: SkyTheme.build(),
        home: const _Bootstrap(),
        routes: {
          AppRoutes.world: (_) => const WorldPage(),
          AppRoutes.pair: (_) => const PairPage(),
          AppRoutes.settings: (_) => const SettingsPage(),
        },
      ),
    );
  }
}

/// 等三个本地模型读完再进入首页，避免页面先闪一下空数据。
class _Bootstrap extends StatelessWidget {
  const _Bootstrap();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final weather = context.watch<WeatherModel>();

    final ready = settings.loaded && sky.loaded && weather.cacheLoaded;
    if (ready) return const AppShell();

    return SkyCanvas(
      mood: null,
      night: DateTime.now().hour < 6 || DateTime.now().hour >= 19,
      child: const _Splash(),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SameSky',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: SkyColors.ink,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '同一天空',
            style: TextStyle(
              fontSize: 14,
              letterSpacing: 4,
              color: SkyColors.inkSoft,
            ),
          ),
          SizedBox(height: 26),
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: SkyColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
