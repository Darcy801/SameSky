import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sky_entry.dart';
import '../utils/dates.dart';

/// 本地的心情记录和配对关系。TA 的记录由课程版模拟生成，接上服务端后只需替换
/// [partnerMoodFor] 与 [partnerNoteIndexFor] 两个方法的数据来源。
class SkyModel extends ChangeNotifier {
  static const String entriesKey = 'sky_entries';
  static const String pairKey = 'sky_pair';

  final Map<String, SkyEntry> _entries = {};
  final Random _random = Random();

  String _ownCode = '';
  String? _partnerCode;
  DateTime? _pairedAt;
  bool _loaded = false;

  bool get loaded => _loaded;
  String get ownCode => _ownCode;
  String? get partnerCode => _partnerCode;
  bool get paired => _partnerCode != null && _partnerCode!.isNotEmpty;

  int get pairedDays {
    final start = _pairedAt;
    if (start == null) return 0;
    final days = dateOnly(DateTime.now()).difference(dateOnly(start)).inDays;
    return days < 0 ? 0 : days + 1;
  }

  SkyEntry? entryFor(DateTime day) => _entries[dayKey(day)];

  bool hasEntry(DateTime day) => _entries.containsKey(dayKey(day));

  int get todayCount => hasEntry(DateTime.now()) ? 1 : 0;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rawEntries = prefs.getString(entriesKey);
      if (rawEntries != null) {
        final map = jsonDecode(rawEntries) as Map<String, dynamic>;
        map.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            _entries[key] = SkyEntry.fromJson(key, value);
          }
        });
      }

      final rawPair = prefs.getString(pairKey);
      if (rawPair != null) {
        final map = jsonDecode(rawPair) as Map<String, dynamic>;
        _ownCode = map['ownCode'] as String? ?? '';
        _partnerCode = map['partnerCode'] as String?;
        _pairedAt = DateTime.tryParse(map['pairedAt'] as String? ?? '');
      }
    } catch (_) {
      // 存档损坏时退回空记录，配对码重新生成。
      _entries.clear();
      _partnerCode = null;
      _pairedAt = null;
    }

    if (_ownCode.isEmpty) {
      _ownCode = _generateCode();
      await _persistPair();
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> saveEntry(SkyEntry entry) async {
    _entries[entry.date] = entry;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      entriesKey,
      jsonEncode(_entries.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }

  bool isValidCode(String input) {
    return RegExp(r'^\d{4}$').hasMatch(input.trim());
  }

  /// 返回错误码：null 表示成功，'format' 格式不对，'self' 是自己的码。
  String? pairError(String input) {
    final code = input.trim();
    if (!isValidCode(code)) return 'format';
    if (code == _ownCode) return 'self';
    return null;
  }

  Future<bool> pairWith(String input) async {
    final code = input.trim();
    if (pairError(code) != null) return false;
    _partnerCode = code;
    _pairedAt = DateTime.now();
    notifyListeners();
    await _persistPair();
    return true;
  }

  Future<void> unpair() async {
    _partnerCode = null;
    _pairedAt = null;
    notifyListeners();
    await _persistPair();
  }

  Future<String> regenerateCode() async {
    _ownCode = _generateCode();
    notifyListeners();
    await _persistPair();
    return _ownCode;
  }

  Future<void> clearAll() async {
    _entries.clear();
    _partnerCode = null;
    _pairedAt = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(entriesKey);
    await prefs.remove(pairKey);
    _ownCode = _generateCode();
    await _persistPair();
  }

  /// 配对之后 TA 每天的心情。用稳定哈希生成，刷新页面不会变。
  Mood? partnerMoodFor(DateTime day) {
    if (!paired || _pairedAt == null) return null;
    final target = dateOnly(day);
    final start = dateOnly(_pairedAt!);
    if (target.isBefore(start) || target.isAfter(dateOnly(DateTime.now()))) {
      return null;
    }
    final seed = stableHash('$_partnerCode|${dayKey(target)}');
    return Mood.values[seed % Mood.values.length];
  }

  /// TA 那天写的话在词库里的下标。页面按当前语言取句子。
  int? partnerNoteIndexFor(DateTime day) {
    if (partnerMoodFor(day) == null) return null;
    return stableHash('note|$_partnerCode|${dayKey(day)}') % 12;
  }

  /// 某个月里两个人心情相同的天数，只统计双方都有记录的日子。
  int sameMoodDays(DateTime month) {
    if (!paired) return 0;
    final total = daysInMonth(month.year, month.month);
    var count = 0;
    for (var day = 1; day <= total; day++) {
      final date = DateTime(month.year, month.month, day);
      final mine = _entries[dayKey(date)];
      final partner = partnerMoodFor(date);
      if (mine != null && partner != null && mine.mood == partner) {
        count++;
      }
    }
    return count;
  }

  /// 从今天往回数，连续记录了多少天。
  int recordingStreak() {
    var day = dateOnly(DateTime.now());
    var count = 0;
    while (hasEntry(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  String _generateCode() {
    final value = 1000 + _random.nextInt(9000);
    return value.toString();
  }

  Future<void> _persistPair() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      pairKey,
      jsonEncode({
        'ownCode': _ownCode,
        'partnerCode': _partnerCode,
        'pairedAt': _pairedAt?.toIso8601String(),
      }),
    );
  }
}
