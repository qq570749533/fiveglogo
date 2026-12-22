# 5Gᴀ标识（FiveGLogo）

状态栏蜂窝数据网络标识：把原生纯 `5G` 显示为 `5Gᴀ`。`5G+` / `5GE` / `5GUC` / `5GUW` 等其它标识保持原样。

- 包名：`com.tk.fiveglogo`
- 注入进程：`com.apple.springboard`、`com.apple.UIKit`
- 架构：`arm64 arm64e`，SDK 16.5，最低 iOS 15.0（roothide）
- 无设置面板、无开关，注入即生效

## 实现

Hook 状态栏两套字符串视图的 `setText:`，按文案精确匹配：

- `_UIStatusBarStringView -setText:`（UI 体系）
- `STUIStatusBarStringView -setText:`（ST 体系；该类在 16.5 不存在时安全跳过）

仅当文案精确等于 `5G`（`isEqualToString`，长度 ≤12，不含子串匹配）时替换为 `5Gᴀ`；`5G+` / `5GE` / `5GUC` / `5G UW` 及运营商名、时间等一律透传。

## 构建

本机不编译；由 GitHub Actions 在 macOS runner 出包（主线 theos，iPhoneOS 16.5 SDK）：

```sh
sh build.sh
```

CI 工作流：`.github/workflows/build.yml`，`macos-latest`，`make package FINALPACKAGE=1`，产物经 `ldid -S` 重签后以 xz -9 重打包。

## 真机待核对点

16.5 上若标识未变或被误伤，需在设备上核对：

- UI / ST 两套 `StringView` 类名在 16.5 是否一致；
- 数据网络文案是否为纯 `5G`（可能带空格或紧凑变体），必要时调整匹配规则。
