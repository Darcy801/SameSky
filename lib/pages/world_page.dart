import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../models/city.dart';
import '../models/sky_entry.dart';
import '../state/settings_model.dart';
import '../state/weather_model.dart';
import '../theme/sky_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/sky_canvas.dart';

class WorldPage extends StatefulWidget {
  const WorldPage({super.key});

  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final settings = context.read<SettingsModel>();
    if (!settings.worldEnabled) return;
    await context
        .read<WeatherModel>()
        .refreshAll(kWorldCityIds.map(cityById).toList());
  }

  Mood? _dominantMood(WeatherModel weather) {
    final counts = <Mood, int>{};
    for (final id in kWorldCityIds) {
      final mood = weather.moodFor(id);
      if (mood != null) counts[mood] = (counts[mood] ?? 0) + 1;
    }
    if (counts.isEmpty) return Mood.cloudy;
    return counts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final weather = context.watch<WeatherModel>();
    final t = AppText(settings.english);

    final cities = kWorldCityIds.map(cityById).toList();
    final hasData = cities.any((c) => weather.weatherFor(c.id) != null);
    final loading = !hasData && weather.fetching;
    final failed = !hasData && !weather.fetching && weather.hasAnyError;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(t.worldTitle),
        titleSpacing: 0,
      ),
      body: SkyCanvas(
        mood: _dominantMood(weather),
        night: false,
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: SkyColors.ink,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 36),
              children: [
                Text(
                  t.worldIntro,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: SkyColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 18),
                if (!settings.worldEnabled)
                  _OffCard(text: t)
                else if (loading)
                  _LoadingCard(text: t)
                else if (failed)
                  _ErrorCard(text: t, onRetry: _refresh)
                else ...[
                  if (weather.fromCache) ...[
                    Center(
                      child: SoftPill(
                        icon: Icons.cloud_off_rounded,
                        color: Colors.white.withValues(alpha: 0.6),
                        foreground: SkyColors.inkSoft,
                        child: Text(
                          '${t.fromCache} · ${t.updatedAt} '
                          '${clockOf(weather.updatedAt ?? DateTime.now())}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _aggregateCard(weather, t),
                  const SizedBox(height: 14),
                  _cityCard(weather, cities, t),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: SkyColors.inkFaint,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${t.updatedAt} '
                        '${clockOf(weather.updatedAt ?? DateTime.now())}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: SkyColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  t.worldNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.5,
                    color: SkyColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _aggregateCard(WeatherModel weather, AppText t) {
    var clear = 0;
    var overcast = 0;
    var rain = 0;
    for (final id in kWorldCityIds) {
      final mood = weather.moodFor(id);
      if (mood == null) continue;
      switch (mood) {
        case Mood.sunny:
          clear++;
        case Mood.cloudy:
        case Mood.snowy:
          overcast++;
        case Mood.rainy:
        case Mood.thunder:
          rain++;
      }
    }
    final total = clear + overcast + rain;
    double share(int value) => total == 0 ? 0 : value / total;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.worldMood,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SkyColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          _bar(t.clear, share(clear), const Color(0xFFF2B04A), t),
          const SizedBox(height: 10),
          _bar(t.overcast, share(overcast), const Color(0xFF9FB2C3), t),
          const SizedBox(height: 10),
          _bar(t.rainGroup, share(rain), const Color(0xFF6C9BC4), t),
        ],
      ),
    );
  }

  Widget _bar(String label, double fraction, Color color, AppText t) {
    final percent = (fraction * 100).round();
    return Row(
      children: [
        SizedBox(
          width: 50,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: SkyColors.inkSoft),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 8,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.max(3.0, constraints.maxWidth * fraction);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDF3F8),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: width,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 36,
          child: Text(
            '$percent%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11.5,
              color: SkyColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }

  Widget _cityCard(WeatherModel weather, List<CityInfo> cities, AppText t) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < cities.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _cityRow(cities[i], weather, t),
          ],
        ],
      ),
    );
  }

  Widget _cityRow(CityInfo city, WeatherModel weather, AppText t) {
    final data = weather.weatherFor(city.id);
    final mood = data?.mood;
    final loading = weather.isLoading(city.id);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: mood == null
                  ? const Color(0xFFF1F5F9)
                  : moodColor(mood).withValues(alpha: 0.16),
            ),
            child: Icon(
              mood == null ? Icons.cloud_queue_rounded : moodIcon(mood),
              size: 18,
              color: mood == null ? SkyColors.inkFaint : moodColor(mood),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.name(t.english),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: SkyColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${city.localClock} · ${city.utcLabel}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: SkyColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),
          if (loading)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 1.6),
            )
          else ...[
            Text(
              mood == null ? '--' : t.mood(mood),
              style: const TextStyle(
                fontSize: 12.5,
                color: SkyColors.inkSoft,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 34,
              child: Text(
                t.temp(data?.temperature),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SkyColors.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.text});

  final AppText text;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(height: 14),
          Text(
            text.loadingSky,
            style: const TextStyle(fontSize: 12.5, color: SkyColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.text, required this.onRetry});

  final AppText text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 34,
            color: SkyColors.inkFaint,
          ),
          const SizedBox(height: 12),
          Text(
            text.loadFailed,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SkyColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text.pullToRefresh,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: SkyColors.inkFaint),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: SkyColors.ink),
            child: Text(text.retry),
          ),
        ],
      ),
    );
  }
}

class _OffCard extends StatelessWidget {
  const _OffCard({required this.text});

  final AppText text;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        children: [
          const Icon(
            Icons.public_off_rounded,
            size: 34,
            color: SkyColors.inkFaint,
          ),
          const SizedBox(height: 12),
          Text(
            text.worldOff,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.6,
              color: SkyColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
