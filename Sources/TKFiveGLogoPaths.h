#pragma once

#import <Foundation/Foundation.h>

// 本插件无设置面板、不随包安装只读资源，也不写系统偏好目录。
// 移动用户偏好固定位于 /var/mobile/Library/Preferences，不套越狱安装前缀，
// 因此不依赖 roothide.h / rootless.h 工具链头。

static inline NSString *tk_fiveglogo_resourcePath(NSString *rootfsPath) {
    return rootfsPath;
}

static inline NSString *tk_fiveglogo_preferencesPath(void) {
    return @"/var/mobile/Library/Preferences/com.tk.fiveglogo.plist";
}
