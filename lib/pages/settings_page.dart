import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../models/city.dart';
import '../state/settings_model.dart';
import '../state/sky_model.dart';
import '../state/weather_model.dart';
import '../theme/sky_theme.dart';
import '../widgets/common.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<CityInfo?> _showCitySheet(AppText t, CityInfo current) {
    return showModalBottomSheet<CityInfo>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Row(
                  children: [
                    Text(
                      t.pickCity,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: SkyColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final city in kCities)
                      ListTile(
                        title: Text(
                          city.name(t.english),
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          city.utcLabel,
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: city.id == current.id
                            ? const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: SkyColors.blueDeep,
                              )
                            : null,
                        onTap: () => Navigator.pop(context, city),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeCity(
    AppText t, {
    required bool mine,
  }) async {
    final settings = context.read<SettingsModel>();
    final current = mine ? settings.myCity : settings.partnerCity;
    final picked = await _showCitySheet(t, current);
    if (picked == null || !mounted) return;

    if (mine) {
      await settings.setMyCity(picked.id);
    } else {
      await settings.setPartnerCity(picked.id);
    }
    if (!mounted) return;
    await context
        .read<WeatherModel>()
        .refreshAll([settings.myCity, settings.partnerCity]);
  }

  Future<void> _clearData(AppText t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.clearData),
        content: Text(t.clearDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.confirm,
              style: const TextStyle(color: Color(0xFFD2687E)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await context.read<SkyModel>().clearAll();
    if (!mounted) return;
    await context.read<WeatherModel>().clearCache();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.cleared)));
  }

  Future<void> _unpair(AppText t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.unpair),
        content: Text(t.unpairConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.confirm,
              style: const TextStyle(color: Color(0xFFD2687E)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<SkyModel>().unpair();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final t = AppText(settings.lang);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFD),
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7FAFD), Color(0xFFFDF4F8)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.translate_rounded,
                          size: 18,
                          color: SkyColors.inkSoft,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          t.language,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: SkyColors.ink,
                          ),
                        ),
                        const Spacer(),
                        _LanguageChip(
                          label: '中文',
                          selected: settings.lang == 'zh',
                          onTap: () => settings.setLang('zh'),
                        ),
                        const SizedBox(width: 6),
                        _LanguageChip(
                          label: 'EN',
                          selected: settings.lang == 'en',
                          onTap: () => settings.setLang('en'),
                        ),
                        const SizedBox(width: 6),
                        _LanguageChip(
                          label: 'РУ',
                          selected: settings.lang == 'ru',
                          onTap: () => settings.setLang('ru'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  _NavRow(
                    icon: Icons.place_outlined,
                    label: t.myCity,
                    value: settings.myCity.name(settings.english),
                    onTap: () => _changeCity(t, mine: true),
                  ),
                  const Divider(),
                  _NavRow(
                    icon: Icons.favorite_border_rounded,
                    label: t.partnerCity,
                    value: settings.partnerCity.name(settings.english),
                    onTap: () => _changeCity(t, mine: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: SwitchListTile.adaptive(
                value: settings.worldEnabled,
                onChanged: settings.setWorldEnabled,
                activeThumbColor: SkyColors.blueDeep,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t.worldSwitch,
                  style: const TextStyle(fontSize: 13.5, color: SkyColors.ink),
                ),
                subtitle: Text(
                  t.worldSwitchHint,
                  style: const TextStyle(
                    fontSize: 11,
                    color: SkyColors.inkFaint,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _NavRow(
                    icon: Icons.delete_outline_rounded,
                    label: t.clearData,
                    value: '',
                    danger: true,
                    onTap: () => _clearData(t),
                  ),
                  if (sky.paired) ...[
                    const Divider(),
                    _NavRow(
                      icon: Icons.link_off_rounded,
                      label: t.unpair,
                      value: '',
                      danger: true,
                      onTap: () => _unpair(t),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              t.storageNote,
              style: const TextStyle(
                fontSize: 11,
                height: 1.7,
                color: SkyColors.inkFaint,
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'SameSky · v1.0.0\n${t.settingsAbout}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.7,
                  color: SkyColors.inkFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? SkyColors.ink : const Color(0xFFF2F6F9),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : SkyColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFC86A7C) : SkyColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: danger ? color : SkyColors.inkSoft,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(fontSize: 13.5, color: color),
            ),
            const Spacer(),
            if (value.isNotEmpty)
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: SkyColors.inkSoft,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: SkyColors.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
