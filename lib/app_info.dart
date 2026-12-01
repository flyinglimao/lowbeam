/// 專案資訊與連結。授權或網址改動時只需要改這裡（與 repo 根目錄的 LICENSE、FUNDING.yml）。
const String kRepoUrl = 'https://github.com/flyinglimao/lowbeam';
const String kIssuesUrl = '$kRepoUrl/issues';
const String kSponsorUrl = 'https://github.com/sponsors/flyinglimao';
const String kPrivacyUrl = 'https://lowbeam.limaois.me/privacy/';

/// Play 版（`--dart-define=PLAY_STORE=true`）。Play 的付款政策不允許在 App 內
/// 引導到 Play 以外的付款方式，所以這個版本不顯示贊助連結。
const bool kPlayBuild = bool.fromEnvironment('PLAY_STORE');
const String kLicenseSpdx = 'GPL-3.0-only';
