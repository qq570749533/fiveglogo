//
//  TKFiveGLogoMain.m
//  纯 Objective-C 运行时方法替换，不依赖 CydiaSubstrate / ElleKit / libhooker 导出符号。
//  目标：把状态栏纯 “5G” 文案显示为 “5Gᴀ”（U+1D00）。
//
//  思路（与已在本机生效的同类包一致）：
//   1. dylib 加载即由 constructor 入口执行；
//   2. objc_getClass 取状态栏文案视图类，method_setImplementation 替换 setText:；
//   3. 命中纯 “5G” 才替换，其余文案原样透传。
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// 5Gᴀ：ᴀ = U+1D00，UTF-8 为 E1 B4 80；用转义字节在运行时构造，避免编译期被剥离。
static NSString *TKReplacementText(void)
{
    static NSString *cached = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        cached = [NSString stringWithUTF8String:"5G\xE1\xB4\x80"];
    });
    return cached;
}

static NSString *TKMapStatusBarText(id text)
{
    if (![text isKindOfClass:[NSString class]]) return text;
    NSString *string = (NSString *)text;
    NSUInteger length = string.length;
    if (length == 0 || length > 12) return text;
    if (![string isEqualToString:@"5G"]) return text;
    return TKReplacementText();
}

static void TKHookStringView(Class klass)
{
    if (!klass) return;

    Method setText = class_getInstanceMethod(klass, @selector(setText:));
    if (!setText) return;

    IMP original = method_getImplementation(setText);
    method_setImplementation(setText, imp_implementationWithBlock(^(id self, id text) {
        ((void (*)(id, SEL, id))original)(self, @selector(setText:), TKMapStatusBarText(text));
    }));
}

__attribute__((constructor))
static void TKFiveGLogoInitialize(void)
{
    @autoreleasepool {
        @try {
            // SpringBoard 内部前缀
            TKHookStringView(objc_getClass("_UIStatusBarStringView"));
            // UIKit 宿主 / 控制中心前缀
            TKHookStringView(objc_getClass("STUIStatusBarStringView"));
        } @catch (NSException *exception) {
            // 静默兜底：任何类缺失或替换异常都不应导致宿主崩溃
        }
    }
}
