<p align="center">
  <img src="Resources/Seven.png" width="96" height="96" alt="Seven" />
</p>

<h1 align="center">Seven</h1>

<p align="center">
  <strong>AI 翻訳に特化した、ネイティブ macOS メニューバーアプリ。</strong>
</p>

<p align="center">
  <a href="https://github.com/jqtmviyu/Seven/releases/latest"><img src="https://img.shields.io/github/v/release/jqtmviyu/Seven?label=Latest%20Release" alt="Latest Release" /></a>
  <a href="https://github.com/jqtmviyu/Seven/releases"><img src="https://img.shields.io/github/downloads/jqtmviyu/Seven/total?label=Downloads" alt="Downloads" /></a>
  <img src="https://img.shields.io/badge/macOS_14%2B-Apple_Silicon_%26_Intel-000000?logo=apple&amp;logoColor=white" alt="macOS 14+ (Apple Silicon &amp; Intel)" />
  <a href="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml"><img src="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
</p>

<h3 align="center"><a href="https://github.com/jqtmviyu/Seven/releases/latest">最新リリースをダウンロード</a></h3>

<p align="center">ローカル署名ビルド · MIT オープンソース</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.zh-TW.md">繁體中文</a> · <strong>日本語</strong> · <a href="README.ko.md">한국어</a> · <a href="README.es.md">Español</a>
</p>

## 主な機能

### アプリを横断した翻訳・リライト

- **選択範囲・入力の翻訳** —— 任意のアプリでテキストを選択するか入力パネルを開くだけで翻訳。第1・第2言語から翻訳先を自動判定できます。
- **翻訳して置換** —— チャット欄やエディタで選択した文章をその場で訳文へ置き換え。母語で下書きしてそのまま外国語で送信できます。
- **マルチサービス・AI プロンプト・履歴** —— Apple 翻訳、Youdao、Google、ダウンロード可能なオフライン英中辞書に加え、OpenAI・Claude・Gemini・DeepSeek や互換エンドポイントに対応。カスタムプロンプト、Markdown 表示、読み上げ、履歴とお気に入りの JSON／Markdown 書き出しを備えます。

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-selection-translate.gif" width="400" alt="選択範囲翻訳のデモ" /><br />
      <sub><b>選択範囲を翻訳</b> —— どのアプリでもテキストを選ぶだけで即座に翻訳</sub>
    </td>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-settings.gif" width="400" alt="設定とカスタマイズのデモ" /><br />
      <sub><b>設定とテーマ</b> —— ショートカット、翻訳サービス、外観を自在にカスタマイズ</sub>
    </td>
  </tr>
</table>

### テーマと各種設定

- **テーマと各種設定** —— ショートカット、翻訳サービスの並び順、6つの UI 言語を自由に設定可能。ライト／ダークそれぞれに内蔵テーマを選べ、設定ウィンドウは macOS の外観を保ちつつアクセントカラーのみ反映します。

## ダウンロード

**macOS 14.0（Sonoma）以降**の Apple シリコンおよび Intel Mac に対応しています。

**直接ダウンロード：**

1. **Assets** から `.zip` をダウンロードして展開します。[GitHub 最新リリース](https://github.com/jqtmviyu/Seven/releases/latest)
2. **Seven** を **Applications（アプリケーション）** フォルダへドラッグし、そこから起動します。

これらのビルドはローカル開発用の署名で、Apple Developer ID の署名・公証はありません。初回起動は Gatekeeper に止められるため、Finder で **Seven** を右クリックして「開く」を選ぶか、`xattr -dr com.apple.quarantine /Applications/Seven.app` を実行してください。新しいバージョンは [GitHub Releases](https://github.com/jqtmviyu/Seven/releases) ページからダウンロードしてください。

アプリ横断の選択翻訳と「翻訳して置換」には**アクセシビリティ**権限が必要です。

## プライバシー

- **テレメトリゼロ** —— 利用統計やトラッキングデータは一切収集しません。
- **認証情報はローカル保存** —— API キーはサービスインスタンスごとにローカルファイル（ディレクトリ権限 `0700`、ファイル権限 `0600`）へ保存され、エクスポートやログには含まれません。
- **オンライン翻訳とオンデバイス言語判定** —— オンライン翻訳利用時のみ選択したプロバイダへテキストを送信します。ローカル言語判定が不確かな場合、選択中のオンライン判定サービス（デフォルトは Youdao）へ最大 500 文字を送信することがありますが、設定でオンデバイス判定のみに切り替えられます。音声読み上げのデフォルトは Youdao で、再生を開始したときだけ音声を取得します。
- **技術診断ログ** —— 正式リリースでは診断画面を非表示にしています。開発ビルドのログには処理時間やサイズなどの技術指標のみを記録し、原文・訳文・クリップボードの内容・画像・ウィンドウタイトル・認証情報は記録しません。

## ソースからビルド

<details>
<summary>Seven のビルド・テスト・パッケージング</summary>

ソースからのビルドとパッケージングには **Xcode 26 以降**を使用してください。パッケージの Swift ツールバージョン宣言は 5.9 ですが、固定された Markdown 依存パッケージが **Swift 6.2 以降**（Xcode 26 に同梱）を必要とします。

```sh
git clone https://github.com/jqtmviyu/Seven.git
cd Seven

swift build
swift test

# Developer ID Application 署名証明書がない場合は初回のみ実行
./setup-local-signing.sh

./build-app.sh release
open Seven.app
```

初回ビルド時に SwiftPM が固定された依存関係を取得します。パッケージスクリプトは `SEVEN_SIGN_IDENTITY` で指定された証明書名または SHA-1 フィンガープリントを優先し、未指定時はキーチェーンの Developer ID Application、次にローカル開発署名を使用します。`--local-signing` で Developer ID の自動検出をスキップでき、`--adhoc` なら証明書なしでパッケージできます。`--universal` で Apple シリコン／Intel 両対応ビルドを作成できます。分離された開発試用ビルドには `./build-app.sh release --variant dev` を使用してください。

詳しくは[開発ガイドライン（簡体字中国語）](AGENTS.md)および[メンテナー向けリリースガイド（簡体字中国語）](Docs/Release.md)を参照してください。

</details>

## 謝辞

Seven はネイティブ Markdown レンダリングに [swift-markdown](https://github.com/swiftlang/swift-markdown)、オプションのオフライン英中辞書データに [ECDICT](https://github.com/skywind3000/ECDICT) を使用しています。

また、Bob、Easydict といった優れた macOS ユーティリティからも多くの着想を得ています。

コミュニティリンク：[LINUX DO](https://linux.do/)

## ライセンスとフィードバック

Seven は [MIT ライセンス](LICENSE)のもとで公開されています。バグ報告や機能提案は [GitHub Issues](https://github.com/jqtmviyu/Seven/issues)、カスタム AI プロンプトの共有や質問は [Discussions](https://github.com/jqtmviyu/Seven/discussions) へどうぞ。セキュリティに関する非公開の報告手順は [SECURITY.md](SECURITY.md) をご覧ください。
