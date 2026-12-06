# Seven 发版

Seven 通过 GitHub Releases 分发支持 Apple 芯片与 Intel 的通用包；应用内不做在线更新，用户从 Release 页面手动下载新版本。构建和打包使用 Xcode 26 或更新版本。项目声明的 Swift 工具版本为 5.9，锁定的 Markdown 依赖要求 Swift 6.2 或更新版本。

## 默认流程：推送标签，由 GitHub Actions 构建

[发布工作流](../.github/workflows/release.yml) 在推送 `v*` 标签或手动触发时运行，使用 `macos-26` 运行器完成构建、测试与发布。

1. 在 [Info.plist](../Info.plist) 中设置新的 `CFBundleShortVersionString`，并递增 `CFBundleVersion`，提交到 `main`。
2. 推送同名标签，例如版本 0.19.0 对应 `v0.19.0`：

```sh
git tag v0.19.0
git push origin v0.19.0
```

工作流会校验标签与 `CFBundleShortVersionString` 一致，构建 Universal 应用，上传 `Seven-<version>.zip` 并创建对应的 GitHub Release。

运行器没有 Developer ID 证书，因此使用 ad-hoc 签名（`./build-app.sh release --universal --adhoc`）。产物未公证，用户首次打开需在 Finder 中右键选择「打开」，或执行 `xattr -dr com.apple.quarantine /Applications/Seven.app`。

## 可选：本地构建并签名公证

需要 Developer ID 证书时，可以改为在本机完成带签名与公证的构建：

1. 在钥匙串中安装 **Developer ID Application** 证书及私钥。机器上有多张证书时，可用 `SEVEN_SIGN_IDENTITY` 指定证书全名或 SHA-1 指纹。
2. 用 `notarytool` 保存公证凭据，以下以 `seven-notary` 为配置名：

```sh
xcrun notarytool store-credentials seven-notary
export SEVEN_NOTARY_PROFILE=seven-notary
```

3. 退出正在运行的 Seven，执行：

```sh
./Tools/release.sh
```

脚本会构建并签名 Universal 应用、提交 Apple 公证、粘贴并验证公证票据，产物位于 `dist/v<version>/`。将 `Seven-<version>.zip` 上传到 GitHub Release `v<version>`。参阅[发布脚本](../Tools/release.sh)。

## 预览 DMG 安装窗口

在 macOS 桌面会话下，使用已打包的 `Seven.app` 生成预览镜像：

```sh
./Tools/build-dmg.sh Seven.app dist/preview/Seven-preview.dmg
```

预览 DMG 未签名，无需公证凭据。打开镜像即可在 Finder 中检查安装窗口。参阅 [DMG 打包脚本](../Tools/build-dmg.sh)。
