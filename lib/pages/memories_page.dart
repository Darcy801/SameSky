import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../l10n/partner_notes.dart';
import '../models/sky_entry.dart';
import '../state/settings_model.dart';
import '../state/sky_model.dart';
import '../theme/sky_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';

class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  late DateTime _month;
  late DateTime _selected;

  static const List<String> _weekZh = ['一', '二', '三', '四', '五', '六', '日'];
  static const List<String> _weekEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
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
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
    _selected = dateOnly(today);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  void _backToToday() {
    final today = DateTime.now();
    setState(() {
      _month = DateTime(today.year, today.month);
      _selected = dateOnly(today);
    });
  }

  String _monthLabel(bool english) {
    if (english) return '${_monthsEn[_month.month - 1]} ${_month.year}';
    return '${_month.year} 年 ${_month.month} 月';
  }

  String _dayLabel(DateTime day, bool english) {
    if (english) {
      return '${_monthsEn[day.month - 1].substring(0, 3)} ${day.day} · '
          '${_weekdaysEn[day.weekday - 1]}';
    }
    return '${day.month} 月 ${day.day} 日 · 周${_weekdaysZh[day.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final t = AppText(settings.english);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFBF9F6), Color(0xFFFDF2F7)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.memoryTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: SkyColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        t.memoryHint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SkyColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const GradientRule(),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _backToToday,
                  style: TextButton.styleFrom(
                    foregroundColor: SkyColors.inkSoft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 32),
                  ),
                  child: Text(
                    t.today,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SoftCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _shiftMonth(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: SkyColors.inkSoft,
                        splashRadius: 20,
                      ),
                      Expanded(
                        child: Text(
                          _monthLabel(settings.english),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: SkyColors.ink,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _shiftMonth(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: SkyColors.inkSoft,
                        splashRadius: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      for (final label
                          in (settings.english ? _weekEn : _weekZh))
                        Expanded(
                          child: Center(
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: SkyColors.inkFaint,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildGrid(sky),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legendDot(SkyColors.blueDeep, t.me),
                      const SizedBox(width: 14),
                      _legendDot(SkyColors.pinkDeep, t.partner),
                      const SizedBox(width: 14),
                      Text(
                        t.memoryLegend,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: SkyColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.memoryStats(
                      sky.sameMoodDays(_month),
                      sky.recordingStreak(),
                    ),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: SkyColors.inkFaint,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _detailCard(sky, settings.english, t),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: SkyColors.inkSoft),
        ),
      ],
    );
  }

  Widget _buildGrid(SkyModel sky) {
    final leading = _month.weekday - 1;
    final total = daysInMonth(_month.year, _month.month);
    final cells = <Widget>[];

    for (var i = 0; i < leading; i++) {
      cells.add(const SizedBox());
    }
    for (var day = 1; day <= total; day++) {
      cells.add(_dayCell(DateTime(_month.year, _month.month, day), sky));
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 44,
      ),
      itemBuilder: (context, index) => cells[index],
    );
  }

  Widget _dayCell(DateTime date, SkyModel sky) {
    final entry = sky.entryFor(date);
    final partnerMood = sky.partnerMoodFor(date);
    final selected = dateOnly(_selected) == date;
    final today = dateOnly(DateTime.now()) == date;
    // 两个人同一天心情相同时，两颗点外面套一层很淡的底色。
    final same = entry != null &&
        partnerMood != null &&
        entry.mood == partnerMood;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = date),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? SkyColors.ink : Colors.transparent,
              border: today && !selected
                  ? Border.all(
                      color: SkyColors.ink.withValues(alpha: 0.28),
                    )
                  : null,
            ),
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight:
                    selected || today ? FontWeight.w600 : FontWeight.w400,
                color: selected ? Colors.white : SkyColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 5,
            child: Center(
              child: Container(
                padding: same
                    ? const EdgeInsets.symmetric(horizontal: 2.5, vertical: 1)
                    : EdgeInsets.zero,
                decoration: same
                    ? BoxDecoration(
                        color: moodColor(entry.mood).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      )
                    : null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (entry != null)
                      _moodDot(moodColor(entry.mood)),
                    if (entry != null && partnerMood != null)
                      const SizedBox(width: 2.5),
                    if (partnerMood != null)
                      _moodDot(moodColor(partnerMood)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodDot(Color color) {
    return Container(
      width: 4.5,
      height: 4.5,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _detailCard(SkyModel sky, bool english, AppText t) {
    final entry = sky.entryFor(_selected);
    final partnerMood = sky.partnerMoodFor(_selected);
    final partnerIndex = sky.partnerNoteIndexFor(_selected);
    final both = entry != null && partnerMood != null;
    final same = both && entry.mood == partnerMood;
    final sync = t.syncLine(entry?.mood, partnerMood);

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _dayLabel(_selected, english),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SkyColors.ink,
                ),
              ),
              const Spacer(),
              if (both)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: same
                        ? SkyColors.pink.withValues(alpha: 0.5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: SkyColors.hairline),
                  ),
                  child: Text(
                    same ? t.sameDayTag : t.apartDayTag,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: same ? SkyColors.pinkDeep : SkyColors.inkFaint,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _personPanel(
            label: t.mineToday,
            mood: entry?.mood,
            note: entry?.note,
            placeholder: t.mineMissing,
            accent: SkyColors.blueDeep,
            t: t,
          ),
          _syncBridge(sync, same: same),
          _personPanel(
            label: t.theirWhisper,
            mood: partnerMood,
            note: partnerIndex == null
                ? null
                : partnerNoteText(partnerIndex, english),
            placeholder: t.partnerMissing,
            accent: SkyColors.pinkDeep,
            t: t,
          ),
          if (sky.paired) ...[
            const SizedBox(height: 10),
            Text(
              t.partnerNoteHint,
              style: const TextStyle(
                fontSize: 10,
                color: SkyColors.inkFaint,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _personPanel({
    required String label,
    required Mood? mood,
    required String? note,
    required String placeholder,
    required Color accent,
    required AppText t,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.11),
            Colors.white.withValues(alpha: 0.72),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (mood != null)
                MoodBadge(mood: mood, size: 32)
              else
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.7),
                    border: Border.all(color: SkyColors.hairline),
                  ),
                  child: const Text(
                    '—',
                    style: TextStyle(
                      fontSize: 12,
                      color: SkyColors.inkFaint,
                    ),
                  ),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mood == null ? '—' : t.mood(mood),
                      style: const TextStyle(
                        fontSize: 12,
                        color: SkyColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            note ?? placeholder,
            style: TextStyle(
              fontSize: 13,
              height: 1.65,
              color: note == null ? SkyColors.inkFaint : SkyColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _syncBridge(String text, {required bool same}) {
    if (text.isEmpty) return const SizedBox(height: 8);
    final color = same ? SkyColors.pinkDeep : SkyColors.inkSoft;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Expanded(child: _HairLine()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: color,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const Expanded(child: _HairLine()),
        ],
      ),
    );
  }
}

class _HairLine extends StatelessWidget {
  const _HairLine();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: SkyColors.line);
  }
}
