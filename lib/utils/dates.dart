String dayKey(DateTime day) {
  final y = day.year.toString().padLeft(4, '0');
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

String two(int value) => value.toString().padLeft(2, '0');

String clockOf(DateTime time) => '${two(time.hour)}:${two(time.minute)}';

/// 稳定哈希：同一个字符串每次运行结果相同，用来生成可复现的模拟数据。
int stableHash(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}
