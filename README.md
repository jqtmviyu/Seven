<p align="center">
  <img src="Resources/Seven.png" width="96" height="96" alt="Seven" />
</p>

<h1 align="center">Seven</h1>

<p align="center">
  <strong>A native macOS menu bar utility for AI translation.</strong>
</p>

<p align="center">
  <a href="https://github.com/jqtmviyu/Seven/releases/latest"><img src="https://img.shields.io/github/v/release/jqtmviyu/Seven?label=Latest%20Release" alt="Latest Release" /></a>
  <a href="https://github.com/jqtmviyu/Seven/releases"><img src="https://img.shields.io/github/downloads/jqtmviyu/Seven/total?label=Downloads" alt="Downloads" /></a>
  <img src="https://img.shields.io/badge/macOS_14%2B-Apple_Silicon_%26_Intel-000000?logo=apple&amp;logoColor=white" alt="macOS 14+ (Apple Silicon &amp; Intel)" />
  <a href="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml"><img src="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
</p>

<h3 align="center"><a href="https://github.com/jqtmviyu/Seven/releases/latest">Download Latest Release</a></h3>

<p align="center">Locally signed build · Open source (MIT)</p>

<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.zh-TW.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.es.md">Español</a>
</p>

## Features

### Translate and rewrite across apps

- **Selection and input translation** — Highlight text in any app or open the input panel, with automatic switching between your two preferred languages.
- **Translate & Replace** — Select text in a chat or editor field and replace it in place, so you can draft in your native language and send in another.
- **Multiple services, AI prompts, and history** — Built-in Apple Translation, Youdao, Google, and a downloadable offline English–Chinese dictionary, plus OpenAI, Claude, Gemini, DeepSeek, or compatible endpoints with custom prompts, Markdown rendering, read-aloud, and JSON/Markdown export.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-selection-translate.gif" width="400" alt="Selection translation demo" /><br />
      <sub><b>Selection translation</b> — highlight text in any app and translate instantly</sub>
    </td>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-settings.gif" width="400" alt="Settings and customization demo" /><br />
      <sub><b>Settings &amp; themes</b> — configure shortcuts, services, and appearance</sub>
    </td>
  </tr>
</table>

### Themes and preferences

- **Themes and preferences** — Configure global shortcuts, translation service order, and six interface languages; pick separate built-in themes for light and dark while Settings keeps the native macOS look with your theme's accent color.

## Download

Seven runs on **macOS 14.0 (Sonoma) or later** on Apple Silicon and Intel.

**Download directly:**

1. Under **Assets**, download and unzip the `.zip`. [Latest GitHub Release](https://github.com/jqtmviyu/Seven/releases/latest)
2. Drag **Seven** into **Applications**, then open it from there.

These builds are signed with a local development identity, not a Developer ID, so Gatekeeper blocks the first launch. Right-click **Seven** in Finder and choose **Open**, or run `xattr -dr com.apple.quarantine /Applications/Seven.app`. Download new versions from the [GitHub Releases](https://github.com/jqtmviyu/Seven/releases) page.

Grant **Accessibility** for cross-app selection and Translate & Replace.

## Privacy

- **Zero telemetry** — Seven collects no usage analytics.
- **Credentials stay on your Mac** — API keys are stored per service instance in a local file with `0700` directory and `0600` file permissions. Keys are excluded from exports and logs.
- **Online translation & on-device language detection** — Online translation sends text to the chosen provider. If local language detection is uncertain, the selected online detector (Youdao by default) can receive up to 500 characters of translation input. You can choose on-device detection in Settings. Speech synthesis defaults to Youdao and requests audio only when you start playback.
- **Technical diagnostics** — The diagnostics pane is hidden in official releases. Development logs record technical events and metrics such as timings and dimensions. They exclude user text, clipboard content, images, window titles, and credentials.

## Build from source

<details>
<summary>Build, test, and package Seven</summary>

Use **Xcode 26 or later** to build and package Seven. The package declares Swift tools 5.9, and the pinned Markdown dependency requires **Swift 6.2 or later**, which Xcode 26 includes.

```sh
git clone https://github.com/jqtmviyu/Seven.git
cd Seven

swift build
swift test

# Run once if you don't have a Developer ID Application signing identity
./setup-local-signing.sh

./build-app.sh release
open Seven.app
```

SwiftPM fetches the pinned dependencies on the first build. The packaging script uses the certificate name or SHA-1 fingerprint in `SEVEN_SIGN_IDENTITY` when set. Otherwise, it looks for Developer ID Application in the keychain search list, then falls back to the local signing identity. Use `--local-signing` to skip Developer ID auto-detection, `--adhoc` to package without any certificate, or `--universal` to package for both Apple Silicon and Intel. For an isolated development build, run `./build-app.sh release --variant dev`.

See [engineering guidelines](AGENTS.md) and the [maintainer release guide (Simplified Chinese)](Docs/Release.md).

</details>

## Acknowledgments

Seven is built with [swift-markdown](https://github.com/swiftlang/swift-markdown) for native Markdown rendering and [ECDICT](https://github.com/skywind3000/ECDICT) for the optional offline English–Chinese dictionary.

Its workflow is inspired by great macOS utilities such as Bob and Easydict.

Community link: [LINUX DO](https://linux.do/).

## License & Feedback

Seven is open source under the [MIT License](LICENSE). Report bugs or request features on [GitHub Issues](https://github.com/jqtmviyu/Seven/issues), share custom AI prompts and questions in [Discussions](https://github.com/jqtmviyu/Seven/discussions), or see [SECURITY.md](SECURITY.md) for private security reporting.
