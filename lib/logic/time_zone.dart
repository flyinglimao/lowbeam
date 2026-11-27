import '../l10n/l10n.dart';

/// 時區選項：用固定的 UTC 偏移（分鐘）。`null` 代表「裝置時區」。
///
/// 只支援固定偏移，不含夏令時間：日本、台灣、韓國、中國等沒有夏令時間的地區完全沒問題；
/// 實施夏令時間的地區，請依目前的偏移選擇。
const int kDeviceZoneChoice = 1000000;

/// 可選的偏移（分鐘）。
const List<int> kOffsetChoicesMinutes = [
  -720,
  -660,
  -600,
  -540,
  -480,
  -420,
  -360,
  -300,
  -240,
  -210,
  -180,
  -120,
  -60,
  0,
  60,
  120,
  180,
  210,
  240,
  270,
  300,
  330,
  345,
  360,
  390,
  420,
  480,
  525,
  540,
  570,
  600,
  660,
  720,
  780,
  840,
];

/// 選單上附註的代表地區。
String? _zoneExample(int minutes, AppLocalizations l10n) => switch (minutes) {
  0 => 'UTC',
  330 => l10n.zoneExampleIndia,
  420 => l10n.zoneExampleThaiVietnam,
  480 => l10n.zoneExampleEastAsia,
  540 => l10n.zoneExampleJapanKorea,
  _ => null,
};

/// `UTC+09:00`。
String offsetLabel(int minutes) {
  final sign = minutes < 0 ? '-' : '+';
  final abs = minutes.abs();
  final h = (abs ~/ 60).toString().padLeft(2, '0');
  final m = (abs % 60).toString().padLeft(2, '0');
  return 'UTC$sign$h:$m';
}

/// 選單上的文字，例如「UTC+09:00（日本、韓國）」。
String zoneChoiceLabel(int minutes, AppLocalizations l10n) {
  final example = _zoneExample(minutes, l10n);
  return example == null
      ? offsetLabel(minutes)
      : l10n.zoneChoice(example, offsetLabel(minutes));
}

/// 裝置目前的 UTC 偏移（分鐘）。
int deviceOffsetMinutes(DateTime now) => now.toLocal().timeZoneOffset.inMinutes;

/// 把真正的時間點換成指定時區的「牆上時間」（回傳的 DateTime 欄位就是該時區的年月日時分）。
/// [offset] 為 null 時用裝置時區。
DateTime toZoneWall(DateTime instant, Duration? offset) =>
    offset == null ? instant.toLocal() : instant.toUtc().add(offset);

/// [toZoneWall] 的反向：把某時區的牆上時間換成真正的時間點。
DateTime fromZoneWall(DateTime wall, Duration? offset) {
  if (offset == null) {
    return DateTime(wall.year, wall.month, wall.day, wall.hour, wall.minute);
  }
  final asUtc = DateTime.utc(
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
  );
  return DateTime.fromMillisecondsSinceEpoch(
    asUtc.millisecondsSinceEpoch - offset.inMilliseconds,
  );
}
