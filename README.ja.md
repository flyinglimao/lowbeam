# Lowbeam

[正體中文](README.md) · [English](README.en.md) · **日本語**

[![License: GPL v3+](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors)](https://github.com/sponsors/flyinglimao)

個人向けの Android 用 **通信量ウォッチャー**（Flutter + Kotlin）。主な用途はモバイルデータです。

「期間 + 条件」を組み合わせた「観察設定」をいくつでも作成でき、ホーム画面に設定ごとのカードで、その条件での**モバイルデータ**または **Wi-Fi** の通信量を表示します。Wi-Fi はすべてのネットワークの合計です（特定の Wi-Fi だけを選ぶ機能は、システムがアプリに公開していません）。
リアルタイムの速度表示や通知はありません。簡易版のホーム画面ウィジェットがあります。

- Android 専用。`minSdk 26`、`targetSdk 37`。Material 3。
- 表示言語：正體中文・English・日本語（システムの言語に従います。Android 13 以降は、システム設定の「アプリの言語」でアプリごとに指定することもできます）。
- **`INTERNET` 権限を要求しません**（リリース APK は CI で確認）。ネットワークに接続せず、データを外部へ送信しません。
- 個人でのサイドロード用（Google Play には公開しません）。インストール済みアプリの一覧表示のため `QUERY_ALL_PACKAGES` を宣言しています。

## 機能

- **観察設定**（追加・編集・複製・削除）
  - 名前
  - 期間（3種から選択）：固定期間 ・ 請求サイクル（毎月 N 日 HH:mm にリセット。N がその月の日数を超える場合は月末）・ 直近 N 日
  - 設定ごとのタイムゾーン（固定の UTC オフセット）。海外で日本などの SIM を使う場合に便利です
  - ローミング：すべて / ローミングのみ / ローミング以外のみ
  - 通信の発生元：すべて / テザリングを除く / テザリングのみ / 指定したアプリ（パッケージ名で保存）
  - SIM：すべての SIM / 特定の SIM（Shizuku で読み取るか、IMSI を一度だけ手動入力）
- **ホーム画面**：設定ごとに1枚のカード。起動時・復帰時・プルダウン・更新ボタンで再取得し、画面を表示している間は30秒ごとに自動更新します（端末内の統計を読むだけで、通信は発生しません）。取得できない場合（SIM がない、Shizuku が未起動、権限不足など）は、カードに理由を表示します。
- **アプリ選択**：検索、特別項目（テザリング、削除済みアプリ）、設定の期間におけるアプリごとの使用量。
- **権限ガイド**：初回起動時や、必須の権限が足りないときに表示されます。

### 特定の SIM：Shizuku または IMSI の手動入力

Android 10 以降、一般のアプリは SIM の加入者識別子を読み取れません。SIM ごとの照会にはこれが必要です。

- **Shizuku**（任意）：Shizuku 経由で shell 権限で識別子を読み取ります。
- **IMSI の手動入力**（Shizuku 不要）：「SIM を追加」で IMSI を一度だけ入力すると、アプリ内に保存され、すべての観察設定から選べます。「確認」ボタンで直近90日を照会して動作を確かめられます。IMSI の値は端末内にのみ保存され、バックアップの対象外です。
- 「すべての SIM」ではどちらも不要です。

## 既知の制限

- システムは約2時間ブロックで通信量を記録します。期間に一部だけ含まれるブロックは時間の割合で按分されるため、期間の最初と最後の数値は推定値で、実際より多いことも少ないこともあります。
- システムが保持する統計は約90日分です。それより前から始まる観察設定には「データが不完全な可能性があります」と表示されます。
- ローミングかどうかはシステムのフラグに従います。Lowbeam は推測しません。
- 通信量の単位は切り替えできます（メニュー →「通信量の単位」）。既定は 1 GB = 1024 MB で、Android のシステム設定と同じ 1000 MB も選べます。事業者によって計算方法が異なるため、請求額の数値とは完全には一致しません。
- メインユーザー（user 0）のみ対象です。

## 開発

Flutter（stable）、JDK 17+、Android SDK（platform 37）が必要です。

```bash
flutter pub get
flutter gen-l10n                                      # lib/l10n/*.arb を編集したあと
flutter analyze
flutter test
(cd android && ./gradlew :app:testDebugUnitTest)      # Kotlin のユニットテスト
flutter run
```

リリースは、`vX.Y.Z` タグを push すると `.github/workflows/release.yml` がビルドします（署名用の secrets が必要です。署名とリリースの詳細は[中国語版 README](README.md)を参照）。

### 翻訳

文字列は `lib/l10n/app_zh.arb`（テンプレート、繁体字中国語）・`app_en.arb`・`app_ja.arb` にあります。3つとも編集してから `flutter gen-l10n` を実行してください。言語を追加するには、ARB ファイルを追加し、`resolveAppLocale`（`lib/l10n/l10n.dart`）と `android/app/src/main/res/xml/locales_config.xml` に登録します。翻訳の修正は大歓迎です。PR または Issue でお知らせください。

## ライセンス

Lowbeam は **GNU General Public License v3.0 以降（GPL-3.0-or-later）** で公開しています。全文は [LICENSE](LICENSE) をご覧ください。第三者コンポーネントとそのライセンスは [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) と、アプリ内の「Lowbeam について → オープンソースライセンス」に記載しています。

`SubscriberIdService.kt` の binder transaction code の取得方法は [leekleak/traffic-light](https://github.com/leekleak/traffic-light)（GPL-3.0）と非常に近いため、同プロジェクトからの改変として扱っています。

## 支援

Lowbeam は個人開発の無料アプリです。役に立ったと感じたら、[GitHub Sponsors](https://github.com/sponsors/flyinglimao) から支援していただけると嬉しいです（完全に任意です）。
不具合の報告やご要望は [Issues](https://github.com/flyinglimao/lowbeam/issues) へお願いします。
