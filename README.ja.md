# Lowbeam

[正體中文](README.md) · [English](README.en.md) · **日本語**

[![License: GPL v3](https://img.shields.io/badge/license-GPL--3.0--only-blue.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors)](https://github.com/sponsors/flyinglimao)

**どれだけ通信量を使った？ 自分の数え方で確認できます。**

Lowbeam は Android の通信量確認アプリです。知りたい期間と条件を設定すれば、アプリやホーム画面のウィジェットで使用量を確認できます。
インターネット権限、広告、分析ツールはありません。確認のために通信量が増えることもありません。

**ウェブサイト：** [lowbeam.limaois.me](https://lowbeam.limaois.me/ja/)

<p align="center">
  <img src="docs/play-assets/screenshots/ja-JP-1.png" width="270" alt="ホーム画面">
  <img src="docs/play-assets/screenshots/ja-JP-2.png" width="270" alt="編集画面">
</p>

## できること

- **請求サイクルに合わせる**：毎月のリセット日時を設定できます。直近の数日や固定期間も選べます。
- **旅行プランにも対応**：1日 1 GB のように、N 日ごとにリセットできます。
- **残量がわかる**：データ容量を入力すると、残りや超過分を表示します。
- **使い切る前に通知**：使用量が容量の指定した割合（例：80%）に達すると通知します。消えない通知にもできます。
- **プランを使う・共有する**：テンプレートから作成したり、設定をリンクで共有したりできます。
- **モバイルデータか Wi-Fi を見る**：Wi-Fi はすべてのネットワークの合計です。
- **必要な分だけ数える**：ローミング、テザリング、選んだアプリのみ。
- **SIM を分ける**：1枚の SIM だけを集計できます。[Shizuku](https://shizuku.rikka.app/) か、IMSI の一度だけの手動入力が必要です。
- **海外でもタイムゾーンを合わせる**：観察設定ごとに指定できます。
- **ホーム画面に置く**：ウィジェットで使用量を確認できます。
- **さかのぼる**：インストール前の使用量も表示します。Android の保持期間は約90日です。

観察設定は複数作れます。表示言語は正體中文・English・日本語です。

## インストール

Android 8.0 以降が必要です。

1. [最新版](https://github.com/flyinglimao/lowbeam/releases/latest)から APK をダウンロードしてインストールします。確認が表示されたら、その提供元からのインストールを許可してください。
2. Lowbeam を開き、画面の案内に従って「使用状況へのアクセス」と「電話」の権限を許可します。
3. 最初の観察設定を作ります。

## Google Play テストに参加する

Google Play 版のテスターを募集しています。Android スマートフォンと Google アカウントが必要です。14日以上続けて参加していただけると助かります。

**[テストグループに参加する](https://groups.google.com/g/lowbeam-testing/about)**：スマートフォンの Google Play で使っているアカウントで参加してください。テスト参加用リンクは、公開後ここに掲載します。

## 数値の正確さ

数値は Android の統計に基づくため、通信事業者の請求と異なる場合があります。プランの残量は事業者の表示を基準にしてください。
Android は約2時間単位で記録します。期間の開始や過去の終了が区切りの途中の場合、その区切りは推定値です。
システム設定の表示と差がある場合は、メニューの「通信量の単位」で 1 GB = 1024 MB と 1000 MB を切り替えてみてください。

## プライバシー

使用量の記録と設定は端末内で処理します。[プライバシーポリシー](PRIVACY.md#日本語)をご覧ください。

## ご意見と支援

不具合、ほしい機能、不自然な翻訳は [Issue](https://github.com/flyinglimao/lowbeam/issues) でお知らせください。
Lowbeam は無料です。役に立ったら [GitHub Sponsors](https://github.com/sponsors/flyinglimao) から支援できます。

## オープンソース

[GPL-3.0-only](LICENSE) で公開しています。[第三者ライセンス](THIRD_PARTY_NOTICES.md)もご覧ください。ビルドや開発への参加は[開発ノート](docs/development.md)（中国語）へ。
