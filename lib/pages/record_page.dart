import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../models/sky_entry.dart';
import '../state/settings_model.dart';
import '../state/sky_model.dart';
import '../state/weather_model.dart';
import '../theme/sky_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/sky_canvas.dart';

class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  final TextEditingController _note = TextEditingController();
  Mood? _mood;
  String? _error;

  static const List<String> _weekdaysZh = ['一', '二', '三', '四', '五', '六', '日'];
  static const List<String> _weekdaysEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();
    final entry = context.read<SkyModel>().entryFor(DateTime.now());
    if (entry != null) {
      _mood = entry.mood;
      _note.text = entry.note;
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _dateLabel(bool english) {
    final now = DateTime.now();
    if (english) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[now.month - 1]} ${now.day} · ${_weekdaysEn[now.weekday - 1]}';
    }
    return '${now.month} 月 ${now.day} 日 · 周${_weekdaysZh[now.weekday - 1]}';
  }

  Future<void> _submit(AppText t) async {
    final text = _note.text.trim();
    if (_mood == null) {
      setState(() => _error = t.needMood);
      return;
    }
    if (text.isEmpty) {
      setState(() => _error = t.needNote);
      return;
    }

    setState(() => _error = null);
    final now = DateTime.now();
    await context.read<SkyModel>().saveEntry(
          SkyEntry(date: dayKey(now), mood: _mood!, note: text),
        );

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.savedToSky)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final weather = context.watch<WeatherModel>();
    final t = AppText(settings.english);

    final today = DateTime.now();
    final recorded = sky.hasEntry(today);
    final existing = sky.entryFor(today);
    final city = settings.myCity;
    final night = city.isNight;
    final ink = inkFor(night);
    final inkSoft = inkFor(night, soft: true);

    final backgroundMood = _mood ??
        existing?.mood ??
        weather.moodFor(city.id) ??
        Mood.cloudy;

    return SkyCanvas(
      mood: backgroundMood,
      night: night,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.recordTitle,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _dateLabel(settings.english),
                        style: TextStyle(fontSize: 12.5, color: inkSoft),
                      ),
                    ],
                  ),
                ),
                if (recorded)
                  SoftPill(
                    icon: Icons.check_circle_outline_rounded,
                    color: Colors.white.withValues(alpha: 0.7),
                    foreground: ink,
                    child: Text(t.todayRecorded),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            SoftCard(
              color: Colors.white.withValues(alpha: 0.78),
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.recordMood,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SkyColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final mood in Mood.values) ...[
                        Expanded(child: _moodChip(mood, t)),
                        if (mood != Mood.values.last) const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              maxLines: 4,
              maxLength: 80,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: const TextStyle(
                fontSize: 14,
                height: 1.65,
                color: SkyColors.ink,
              ),
              decoration: InputDecoration(
                hintText: t.recordHint,
                hintStyle: const TextStyle(
                  fontSize: 13.5,
                  color: SkyColors.inkFaint,
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.8),
                counterStyle: const TextStyle(
                  fontSize: 11,
                  color: SkyColors.inkFaint,
                ),
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: SkyColors.blueDeep),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.place_outlined, size: 14, color: inkSoft),
                const SizedBox(width: 5),
                Text(
                  '${city.name(settings.english)} · ${city.localClock}',
                  style: TextStyle(fontSize: 12, color: inkSoft),
                ),
                const Spacer(),
                Text(
                  city.utcLabel,
                  style: TextStyle(fontSize: 11, color: inkFor(night, soft: true)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              recorded ? t.alreadyRecorded : t.recordTip,
              style: TextStyle(
                fontSize: 11.5,
                color: inkFor(night, soft: true).withValues(alpha: 0.85),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFD2687E),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 14),
            GradientButton(
              label: recorded ? t.update : t.submit,
              icon: Icons.cloud_upload_outlined,
              onPressed: () => _submit(t),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moodChip(Mood mood, AppText t) {
    final selected = _mood == mood;
    final accent = moodColor(mood);
    return GestureDetector(
      onTap: () => setState(() {
        _mood = mood;
        _error = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : Colors.transparent,
            width: 1.4,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: selected ? 0.2 : 0.08),
              ),
              child: Icon(
                moodIcon(mood),
                size: 19,
                color: selected ? accent : SkyColors.inkFaint,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.mood(mood),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? SkyColors.ink : SkyColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
