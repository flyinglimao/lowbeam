/// 去掉空白、連字號等（使用者從畫面抄下來時常帶著）。
String normalizeImsi(String raw) => raw.replaceAll(RegExp(r'[\s\-]'), '');

/// IMSI 是 14–15 位數字（MCC 3 碼 + MNC 2–3 碼 + 用戶識別碼）。
bool isPlausibleImsi(String imsi) => RegExp(r'^\d{14,15}$').hasMatch(imsi);

/// 畫面上顯示用的簡短標示，只露出最後 4 碼。
String imsiLabel(String imsi) =>
    'IMSI …${imsi.length >= 4 ? imsi.substring(imsi.length - 4) : imsi}';
