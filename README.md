# 5Gᴀ标识

5Gᴀ标识：状态栏蜂窝网络标识 5G 显示为 5Gᴀ，其它标识保持原样（thin arm64e / RootHide）

## 基本信息

- 包名：`com.tk.fiveglogo`
- 当前版本：`1.0.1`
- 架构：`iphoneos-arm64e`
- 依赖：`mobilesubstrate`
- 构建：GitHub Actions，Intel 免 brew（macos-15-intel）

## 功能

- 状态栏蜂窝网络标识 5G 显示为 5Gᴀ，其它标识保持原样。

## 详细说明

状态栏蜂窝数据网络标识：把原生纯 `5G` 显示为 `5Gᴀ`。`5G+` / `5GE` / `5GUC` / `5GUW` 等其它标识保持原样。

- 包名：`com.tk.fiveglogo`
- 注入进程：`com.apple.springboard`
- 架构：`arm64e` 单切片，SDK 16.5，最低 iOS 15.0（roothide）
- 无设置面板、无开关、无日志探针，注入即生效

## 实现

Hook 状态栏两套字符串视图的 `setText:`，按文案精确匹配：

- `_UIStatusBarStringView`（UI 体系）
- `STUIStatusBarStringView`（ST 体系；该类在 16.5 不存在时安全跳过）

仅当文案精确等于 `5G`（长度 2 + `isEqualToString`，不含子串匹配）时替换为 `5Gᴀ`；`5G+` / `5GE` / `5GUC` / `5G UW` 及运营商名、时间等一律透传。

## 构建

本机不编译；由 GitHub Actions 在 macOS runner 出包（主线 theos，iPhoneOS 16.5 SDK）：

```sh
sh build.sh
```

CI 工作流：`.github/workflows/build.yml`，`macos-latest`，`make package FINALPACKAGE=1`，产物经 `ldid -S` 重签后以 xz -9 重打包。
