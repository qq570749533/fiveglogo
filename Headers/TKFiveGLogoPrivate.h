#pragma once

#import <UIKit/UIKit.h>

// iOS 16 状态栏私有类，类名与方法参考开源状态栏定制插件在 16.x 上实测可用：
//   - _UIStatusBarCellularItem -networkTypeView  -> 蜂窝数据网络类型视图（_UIStatusBarStringView）
//   - _UIStatusBarStringView -setText:           -> 文案赋值入口
// 若真机 16.5 上类名/方法不符，需在设备上核对后调整。
