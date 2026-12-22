#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// 5Gᴀ：ᴀ 为 U+1D00，UTF-8 编码 E1 B4 80。用纯 ASCII 转义字节在运行时构造，
// 避免源文件多字节字符在编译期被剥离。
static NSString *TKFiveGLogoReplacement(void) {
    static NSString *cached;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cached = [NSString stringWithUTF8String:"5G\xE1\xB4\x80"];
    });
    return cached;
}

// 仅精确命中纯 5G；5G+ / 5GE / 5GUC / 5GUW / 5G UC / 5G UW / 运营商名 / 时间等一律透传。
static NSString *TKFiveGLogoMapText(id text) {
    if (![text isKindOfClass:[NSString class]]) return text;
    NSString *s = (NSString *)text;
    if (s.length == 0 || s.length > 12) return text;
    if (![s isEqualToString:@"5G"]) return text;
    return TKFiveGLogoReplacement();
}

// UI 体系
%hook _UIStatusBarStringView

- (void)setText:(id)text {
    %orig(TKFiveGLogoMapText(text));
}

%end

// ST 体系（新状态栏框架；16.5 上若该类不存在则安全跳过，不影响 UI 体系）
%hook STUIStatusBarStringView

- (void)setText:(id)text {
    %orig(TKFiveGLogoMapText(text));
}

%end
