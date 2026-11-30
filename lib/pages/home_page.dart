import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../models/city.dart';
import '../models/sky_entry.dart';
import '../routes.dart';
import '../state/settings_model.dart';
import '../state/sky_model.dart';
import '../state/weather_model.dart';
import '../theme/sky_theme.dart';
import '../widgets/common.dart';
import '../widgets/sky_canvas.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenRecord});

  final VoidCallback onOpenRecord;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final weather = context.watch<WeatherModel>();
    final t = AppText(settings.english);

    final myCity = settings.myCity;
    final partnerCity = settings.partnerCity;
    final now = DateTime.now();

    final myWeather = weather.weatherFor(myCity.id);
    final partnerWeather = weather.weatherFor(partnerCity.id);
    final myMood = myWeather?.mood;
    final partnerMood = sky.paired
        ? (partnerWeather?.mood ?? sky.partnerMoodFor(now))
        : null;

    final night = myCity.isNight;
    final ink = inkFor(night);
    final inkSoft = inkFor(night, soft: true);

    return SkyCanvas(
      mood: myMood ?? partnerMood,
      night: night,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: SkyColors.ink,
          onRefresh: () => weather.refreshAll([myCity, partnerCity]),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              t.appName,
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t.appNameZh,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: inkSoft,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.appSubtitle,
                          style: TextStyle(fontSize: 12.5, color: inkSoft),
                        ),
                      ],
                    ),
                  ),
                  _RoundAction(
                    icon: Icons.public_rounded,
                    tooltip: t.worldMood,
                    ink: ink,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.world),
                  ),
                  const SizedBox(width: 6),
                  _RoundAction(
                    icon: Icons.favorite_border_rounded,
                    tooltip: t.pairTitle,
                    ink: ink,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.pair),
                  ),
                  const SizedBox(width: 6),
                  _RoundAction(
                    icon: Icons.tune_rounded,
                    tooltip: t.settingsTitle,
                    ink: ink,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _PersonCard(
                        label: t.me,
                        mood: myMood,
                        temperature: myWeather?.temperature,
                        city: myCity,
                        caption: t.skyCaption(myMood, mine: true),
                        english: settings.english,
                        t: t,
                        accent: SkyColors.blueDeep,
                        gradient: const [Color(0xFFEAF5FD), Color(0xFFD8EBFB)],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PersonCard(
                        label: t.partner,
                        mood: partnerMood,
                        temperature: sky.paired ? partnerWeather?.temperature : null,
                        city: partnerCity,
                        caption: sky.paired
                            ? t.skyCaption(partnerMood, mine: false)
                            : t.noPartner,
                        english: settings.english,
                        t: t,
                        accent: SkyColors.pinkDeep,
                        gradient: const [Color(0xFFFDEFF4), Color(0xFFFADFE9)],
                        onTap: sky.paired
                            ? null
                            : () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.pair,
                                ),
                        footer: sky.paired ? null : t.tapToPair,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: sky.paired
                    ? SoftPill(
                        icon: Icons.all_inclusive_rounded,
                        color: Colors.white.withValues(alpha: 0.68),
                        foreground: ink,
                        child: Text(t.togetherDay(sky.pairedDays)),
                      )
                    : GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.pair),
                        child: SoftPill(
                          icon: Icons.link_off_rounded,
                          color: Colors.white.withValues(alpha: 0.68),
                          foreground: ink,
                          child: Text(t.notPaired),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlineAction(
                      icon: Icons.edit_note_rounded,
                      label: t.recordedToday(sky.todayCount),
                      onTap: onOpenRecord,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlineAction(
                      icon: Icons.public_rounded,
                      label: t.worldMood,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.world),
                      trailing: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: SkyColors.inkFaint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                t.homeFooter,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: inkSoft,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.worldNote,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.5,
                  color: inkFor(night, soft: true).withValues(alpha: 0.75),
                ),
              ),
              if (weather.fromCache) ...[
                const SizedBox(height: 12),
                Center(
                  child: SoftPill(
                    icon: Icons.cloud_off_rounded,
                    color: Colors.white.withValues(alpha: 0.55),
                    foreground: inkSoft,
                    child: Text(t.partialCache),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.ink,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.6),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, size: 19, color: ink),
          ),
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.label,
    required this.mood,
    required this.temperature,
    required this.city,
    required this.caption,
    required this.english,
    required this.t,
    required this.accent,
    required this.gradient,
    this.onTap,
    this.footer,
  });

  final String label;
  final Mood? mood;
  final double? temperature;
  final CityInfo city;
  final String caption;
  final bool english;
  final AppText t;
  final Color accent;
  final List<Color> gradient;
  final VoidCallback? onTap;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradient,
      ),
      border: Border.all(color: accent.withValues(alpha: 0.18)),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (mood == null)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.55),
                border: Border.all(
                  color: accent.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                Icons.more_horiz_rounded,
                color: accent.withValues(alpha: 0.6),
              ),
            )
          else
            Floating(child: MoodBadge(mood: mood!, size: 52)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                mood == null ? '--' : t.mood(mood!),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: SkyColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                t.temp(temperature),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: SkyColors.inkSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${city.name(english)} · ${city.localClock}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: SkyColors.inkSoft),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              height: 1.35,
              color: SkyColors.inkFaint,
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                footer!,
                style: TextStyle(
                  fontSize: 10,
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
