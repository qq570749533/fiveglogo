# 5Gᴀ标识（FiveGLogo）

状态栏蜂窝数据网络标识：把原生纯 `5G` 显示为 `5Gᴀ`。`5G+` / `5GUC` / `5GE` 等其它标识保持原样。

- 包名：`com.tk.fiveglogo`
- 注入进程：`com.apple.springboard`
- 架构：`arm64 arm64e`，SDK 16.5，最低 iOS 15.0（roothide）
- 无设置面板、无开关，注入即生效

## 实现

Hook iOS 16 状态栏私有链路：

- `_UIStatusBarCellularItem -networkTypeView`：取到数据网络类型视图并打关联对象标记。
- `_UIStatusBarStringView -setText:`：仅当视图带数据网络标记、且文案精确等于 `5G`（`isEqualToString`，不含子串匹配）时，替换为 `5Gᴀ`；其余文案透传，不影响运营商名。

类名/方法参考开源状态栏定制插件在 16.x 上的实测用法。

## 构建

本机不编译；由 GitHub Actions 在 macOS runner 出包（主线 theos，iPhoneOS 16.5 SDK）：

```sh
sh build.sh
```

CI 工作流：`.github/workflows/build.yml`，`macos-latest`，`make package FINALPACKAGE=1`，产物经 `ldid -S` 重签后以 xz -9 重打包。

## 真机待核对点

16.5 上若标识未变或被误伤，需在设备上核对：

- `_UIStatusBarCellularItem` / `_UIStatusBarStringView` 类名是否一致；
- `networkTypeView` 返回的视图是否与后续 `setText:` 的视图为同一实例；
- 数据网络文案是否为纯 `5G`（可能带空格或紧凑变体），必要时调整 `TKFiveGLogoOriginal` 匹配规则。
