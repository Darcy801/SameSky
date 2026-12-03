import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

/// 界面语言、双方城市、世界心情开关，全部落在 shared_preferences。
class SettingsModel extends ChangeNotifier {
  static const String storageKey = 'sky_settings';

  String _lang = 'zh';
  String _myCityId = 'shanghai';
  String _partnerCityId = 'london';
  bool _worldEnabled = true;
  bool _loaded = false;
  Future<void>? _loading;

  /// 界面语言：'zh' 中文、'en' 英文、'ru' 俄语。
  String get lang => _lang;
  bool get english => _lang != 'zh';
  String get myCityId => _myCityId;
  String get partnerCityId => _partnerCityId;
  bool get worldEnabled => _worldEnabled;
  bool get loaded => _loaded;

  CityInfo get myCity => cityById(_myCityId);
  CityInfo get partnerCity => cityById(_partnerCityId);

  Future<void> ensureLoaded() => _loading ??= load();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _lang = map['lang'] as String? ??
            ((map['english'] as bool? ?? false) ? 'en' : 'zh');
        _myCityId = map['myCity'] as String? ?? 'shanghai';
        _partnerCityId = map['partnerCity'] as String? ?? 'london';
        _worldEnabled = map['world'] as bool? ?? true;
      }
    } catch (_) {
      // 存档损坏就回到默认值，不阻塞启动。
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLang(String value) async {
    if (_lang == value) return;
    _lang = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setEnglish(bool value) => setLang(value ? 'en' : 'zh');

  Future<void> setMyCity(String id) async {
    if (_myCityId == id) return;
    _myCityId = id;
    notifyListeners();
    await _persist();
  }

  Future<void> setPartnerCity(String id) async {
    if (_partnerCityId == id) return;
    _partnerCityId = id;
    notifyListeners();
    await _persist();
  }

  Future<void> setWorldEnabled(bool value) async {
    if (_worldEnabled == value) return;
    _worldEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode({
        'lang': _lang,
        'english': _lang == 'en',
        'myCity': _myCityId,
        'partnerCity': _partnerCityId,
        'world': _worldEnabled,
      }),
    );
  }
}
