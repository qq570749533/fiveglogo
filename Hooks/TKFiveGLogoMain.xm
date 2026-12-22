#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "TKFiveGLogoPrivate.h"

// 关联对象键：标记该字符串视图是蜂窝数据网络类型视图（区别于运营商名视图）
static void *TKFiveGLogoIsDataKey = &TKFiveGLogoIsDataKey;

// 仅把原生纯 5G 替换为 5Gᴀ；5G+ / 5GUC / 5GE 等保持原样
static NSString *const TKFiveGLogoOriginal = @"5G";

// ᴀ 为 U+1D00，UTF-8 编码 E1 B4 80。用纯 ASCII 转义字节在运行时构造，
// 避免源文件多字节字符在编译期被剥离（实测直接写字面量时非 ASCII 字节会丢失）。
static const char *TKFiveGLogoReplacementUTF8 = "5G\xE1\xB4\x80";

static NSString *TKFiveGLogoReplacement(void) {
    static NSString *cached;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cached = [NSString stringWithUTF8String:TKFiveGLogoReplacementUTF8];
    });
    return cached;
}

%hook _UIStatusBarCellularItem

- (id)networkTypeView {
    id view = %orig;
    if (view) {
        objc_setAssociatedObject(view, TKFiveGLogoIsDataKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return view;
}

%end

%hook _UIStatusBarStringView

- (void)setText:(id)text {
    NSNumber *flag = objc_getAssociatedObject(self, TKFiveGLogoIsDataKey);
    if ([flag boolValue] && [text isKindOfClass:[NSString class]] &&
        [(NSString *)text isEqualToString:TKFiveGLogoOriginal]) {
        %orig(TKFiveGLogoReplacement());
        return;
    }
    %orig;
}

%end
