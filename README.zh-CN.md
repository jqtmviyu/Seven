<p align="center">
  <img src="Resources/Seven.png" width="96" height="96" alt="Seven" />
</p>

<h1 align="center">Seven</h1>

<p align="center">
  <strong>原生 macOS 菜单栏效率工具，专注 AI 翻译。</strong>
</p>

<p align="center">
  <a href="https://github.com/jqtmviyu/Seven/releases/latest"><img src="https://img.shields.io/github/v/release/jqtmviyu/Seven?label=Latest%20Release" alt="Latest Release" /></a>
  <a href="https://github.com/jqtmviyu/Seven/releases"><img src="https://img.shields.io/github/downloads/jqtmviyu/Seven/total?label=Downloads" alt="Downloads" /></a>
  <img src="https://img.shields.io/badge/macOS_14%2B-Apple_Silicon_%26_Intel-000000?logo=apple&amp;logoColor=white" alt="macOS 14+ (Apple Silicon &amp; Intel)" />
  <a href="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml"><img src="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
</p>

<h3 align="center"><a href="https://github.com/jqtmviyu/Seven/releases/latest">下载最新版本</a></h3>

<p align="center">本机签名构建 · MIT 开源</p>

<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong> · <a href="README.zh-TW.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.es.md">Español</a>
</p>

## 核心功能

### 跨应用翻译与改写

- **划词与输入翻译** —— 在任意应用选中文字或呼出输入浮窗即可翻译，自动按第一、第二语言切换目标语。
- **翻译并替换** —— 在聊天框或编辑器选中文字后原地替换为译文，用母语起草、一键发出外语。
- **多服务、AI 提示词与历史收藏** —— 内置 Apple 翻译、有道、Google 与可下载的离线英汉词典，支持接入 OpenAI、Claude、Gemini、DeepSeek 等兼容接口，支持自定义提示词、Markdown 排版、朗读及导出历史与收藏。

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-selection-translate.gif" width="400" alt="划词翻译演示" /><br />
      <sub><b>划词翻译</b> —— 在任意应用选中文本，快捷键即时翻译</sub>
    </td>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-settings.gif" width="400" alt="设置与主题演示" /><br />
      <sub><b>设置与主题</b> —— 自由配置快捷键、翻译服务及主题外观</sub>
    </td>
  </tr>
</table>

### 主题外观与自定义

- **主题外观与自定义** —— 自由调整快捷键、翻译服务顺序与六种界面语言；浅色 / 深色可分别选用内置主题，设置窗口保留 macOS 原生外观，仅带主题强调色。

## 下载

支持 **macOS 14.0（Sonoma）及以上版本**，兼容 Apple 芯片和 Intel Mac。

**直接下载安装包：**

1. 在 **Assets** 中下载并解压 `.zip`。 [GitHub 最新版本](https://github.com/jqtmviyu/Seven/releases/latest)
2. 将 **Seven** 拖入 **Applications（应用程序）**，再从应用程序文件夹打开。

这些构建使用本机开发签名，没有 Apple Developer ID 签名与公证，首次打开会被 Gatekeeper 拦截。请在 Finder 中右键点击 **Seven** 选择「打开」，或执行 `xattr -dr com.apple.quarantine /Applications/Seven.app`。请前往 [GitHub Releases](https://github.com/jqtmviyu/Seven/releases) 页面下载新版本。

跨应用划词与「翻译并替换」需要**辅助功能**权限。

## 隐私

- **零遥测** —— Seven 不收集使用统计。
- **凭据留在本机** —— API Key 按服务实例存入本地文件，目录权限为 `0700`，文件权限为 `0600`。导出和日志均不包含密钥。
- **在线翻译与本机语种检测** —— 使用在线翻译时，文本会发给所选服务。若本机语种识别不确定，所选联网检测服务（默认有道）最多可收到 500 个字符的翻译输入，也可在设置中选择仅本机识别。语音合成默认使用有道，主动朗读时才请求在线语音。
- **技术诊断** —— 正式版隐藏诊断入口。开发版日志只记录技术事件、耗时、尺寸等指标，不记录原文、译文、剪贴板内容、图像、窗口标题和凭据。

## 从源码构建

<details>
<summary>构建、测试与打包 Seven</summary>

从源码构建和打包使用 **Xcode 26 或更新版本**。项目声明的 Swift 工具版本为 5.9，锁定的 Markdown 依赖实际要求 **Swift 6.2 或更新版本**，Xcode 26 已包含该工具链。

```sh
git clone https://github.com/jqtmviyu/Seven.git
cd Seven

swift build
swift test

# 没有 Developer ID Application 签名身份时执行一次
./setup-local-signing.sh

./build-app.sh release
open Seven.app
```

SwiftPM 首次构建时下载锁定的依赖。打包脚本优先使用 `SEVEN_SIGN_IDENTITY` 指定的证书全名或 SHA-1 指纹，其次查找钥匙串搜索列表中的 Developer ID Application，最后使用本机开发签名。可用 `--local-signing` 跳过 Developer ID 自动查找，`--adhoc` 免证书打包，或用 `--universal` 同时打包 Apple 芯片与 Intel 版本。需要独立的开发试用包时，运行 `./build-app.sh release --variant dev`。

参阅[工程规范](AGENTS.md)和[维护者发版指南](Docs/Release.md)。

</details>

## 致谢

Seven 的原生 Markdown 排版使用 [swift-markdown](https://github.com/swiftlang/swift-markdown)，可选离线英汉词典数据来自 [ECDICT](https://github.com/skywind3000/ECDICT)。

产品体验也受到 Bob、Easydict 等优秀 macOS 工具的启发。

社区友链：[LINUX DO](https://linux.do/)。

## 开源协议与反馈

Seven 采用 [MIT 协议](LICENSE)开源。欢迎在 [GitHub Issues](https://github.com/jqtmviyu/Seven/issues) 反馈问题或建议，在 [Discussions](https://github.com/jqtmviyu/Seven/discussions) 交流用法与自定义 AI 提示词；安全或隐私漏洞请按 [SECURITY.md](SECURITY.md) 私密提交。
