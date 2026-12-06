<p align="center">
  <img src="Resources/Seven.png" width="96" height="96" alt="Seven" />
</p>

<h1 align="center">Seven</h1>

<p align="center">
  <strong>原生 macOS 選單列效率工具，專注 AI 翻譯。</strong>
</p>

<p align="center">
  <a href="https://github.com/jqtmviyu/Seven/releases/latest"><img src="https://img.shields.io/github/v/release/jqtmviyu/Seven?label=Latest%20Release" alt="Latest Release" /></a>
  <a href="https://github.com/jqtmviyu/Seven/releases"><img src="https://img.shields.io/github/downloads/jqtmviyu/Seven/total?label=Downloads" alt="Downloads" /></a>
  <img src="https://img.shields.io/badge/macOS_14%2B-Apple_Silicon_%26_Intel-000000?logo=apple&amp;logoColor=white" alt="macOS 14+ (Apple Silicon &amp; Intel)" />
  <a href="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml"><img src="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
</p>

<h3 align="center"><a href="https://github.com/jqtmviyu/Seven/releases/latest">下載最新版本</a></h3>

<p align="center">本機簽名建置 · MIT 開源</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <strong>繁體中文</strong> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.es.md">Español</a>
</p>

## 核心功能

### 跨 App 翻譯與改寫

- **劃詞與輸入翻譯** —— 在任意 App 選取文字或呼出輸入浮動視窗即可翻譯，自動依第一、第二語言切換目標語。
- **翻譯並替換** —— 在聊天欄或編輯器選取文字後原地替換為譯文，以母語起草、一鍵送出外語。
- **多服務、AI 提示詞與歷史收藏** —— 內建 Apple 翻譯、有道、Google 與可下載的離線英漢詞典，支援串接 OpenAI、Claude、Gemini、DeepSeek 等相容介面，支援自訂提示詞、Markdown 排版、朗讀及匯出歷史與收藏。

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-selection-translate.gif" width="400" alt="劃詞翻譯示範" /><br />
      <sub><b>劃詞翻譯</b> —— 在任意 App 選取文字，按下快捷鍵即時翻譯</sub>
    </td>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-settings.gif" width="400" alt="設定與自訂示範" /><br />
      <sub><b>設定與主題</b> —— 自由調整快捷鍵、翻譯服務及外觀主題</sub>
    </td>
  </tr>
</table>

### 外觀主題與自訂

- **外觀主題與自訂** —— 自由調整快捷鍵、翻譯服務順序與六種介面語言；淺色／深色可分別選用內建主題，設定視窗保留 macOS 原生外觀，僅帶主題強調色。

## 下載

支援 **macOS 14.0（Sonoma）以上版本**，相容 Apple 晶片與 Intel Mac。

**直接下載安裝檔：**

1. 在 **Assets** 下載並解壓縮 `.zip`。[GitHub 最新版本](https://github.com/jqtmviyu/Seven/releases/latest)
2. 將 **Seven** 拖曳至 **Applications（應用程式）**，再從應用程式資料夾開啟。

這些建置使用本機開發簽名，沒有 Apple Developer ID 簽名與公證，首次開啟會被 Gatekeeper 攔截。請在 Finder 中右鍵點擊 **Seven** 並選擇「打開」，或執行 `xattr -dr com.apple.quarantine /Applications/Seven.app`。請前往 [GitHub Releases](https://github.com/jqtmviyu/Seven/releases) 頁面下載新版本。

跨 App 劃詞與「翻譯並替換」需要**輔助使用**權限。

## 隱私

- **零遙測** —— Seven 不蒐集任何使用統計資料。
- **憑證留在本機** —— API Key 依服務實例儲存在本機檔案（目錄權限 `0700`，檔案權限 `0600`），匯出內容與記錄檔均不包含金鑰。
- **線上翻譯與本機語種偵測** —— 使用線上翻譯時，文本會傳送至你所選的服務。若本機語種判斷不確定，所選的線上偵測服務（預設為有道）最多可能收到 500 字元的翻譯輸入，亦可在設定中改為僅使用本機辨識。語音合成預設使用有道，僅在你主動點擊朗讀時發出請求。
- **技術診斷** —— 正式發行版隱藏診斷介面。開發版記錄檔僅保存技術事件、耗時、像素尺寸等指標，不記錄原文、譯文、剪貼簿內容、影像、視窗標題與憑證。

## 從原始碼建置

<details>
<summary>建置、測試與封裝 Seven</summary>

從原始碼建置與封裝需使用 **Xcode 26 或更新版本**。套件宣告的 Swift 工具版本為 5.9，鎖定的 Markdown 相依套件實際需要 **Swift 6.2 或更新版本**（已內含於 Xcode 26）。

```sh
git clone https://github.com/jqtmviyu/Seven.git
cd Seven

swift build
swift test

# 若沒有 Developer ID Application 簽名身分，先執行一次
./setup-local-signing.sh

./build-app.sh release
open Seven.app
```

SwiftPM 會在首次建置時抓取鎖定的相依套件。封裝腳本優先使用 `SEVEN_SIGN_IDENTITY` 指定的憑證名稱或 SHA-1 指紋，其次搜尋鑰匙圈中的 Developer ID Application，最後回退至本機開發簽名。可加上 `--local-signing` 略過 Developer ID 自動偵測、`--adhoc` 免憑證封裝，或使用 `--universal` 同時封裝 Apple 晶片與 Intel 通用版；若需獨立的開發試用包，請執行 `./build-app.sh release --variant dev`。

詳見[工程規範](AGENTS.md)與[維護者發版指南（簡體中文）](Docs/Release.md)。

</details>

## 致謝

Seven 的原生 Markdown 排版採用 [swift-markdown](https://github.com/swiftlang/swift-markdown)，可選的離線英漢詞典資料來自 [ECDICT](https://github.com/skywind3000/ECDICT)。

產品工作流程亦受到 Bob、Easydict 等優秀 macOS 工具的啟發。

社群連結：[LINUX DO](https://linux.do/)。

## 授權與回饋

Seven 採用 [MIT 授權](LICENSE)開源。歡迎在 [GitHub Issues](https://github.com/jqtmviyu/Seven/issues) 回報問題或提出建議，在 [Discussions](https://github.com/jqtmviyu/Seven/discussions) 分享自訂 AI 提示詞與交流用法；安全或隱私弱點請依 [SECURITY.md](SECURITY.md) 私密回報。
