import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_text.dart';
import 'pages/home_page.dart';
import 'pages/memories_page.dart';
import 'pages/record_page.dart';
import 'state/settings_model.dart';
import 'state/weather_model.dart';
import 'theme/sky_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsModel>();
      context
          .read<WeatherModel>()
          .refreshAll([settings.myCity, settings.partnerCity]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final t = AppText(settings.english);

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomePage(onOpenRecord: () => setState(() => _index = 1)),
          const RecordPage(),
          const MemoriesPage(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: SkyColors.line)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: SkyColors.pink,
            height: 66,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? SkyColors.ink : SkyColors.inkFaint,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 22,
                color: selected ? SkyColors.ink : SkyColors.inkFaint,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.cloud_outlined),
                selectedIcon: const Icon(Icons.cloud_rounded),
                label: t.tabSky,
              ),
              NavigationDestination(
                icon: const Icon(Icons.edit_outlined),
                selectedIcon: const Icon(Icons.edit_rounded),
                label: t.tabRecord,
              ),
              NavigationDestination(
                icon: const Icon(Icons.auto_stories_outlined),
                selectedIcon: const Icon(Icons.auto_stories_rounded),
                label: t.tabMemory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
