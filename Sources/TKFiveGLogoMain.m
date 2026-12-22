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

static NSString *const kTargetText = @"5G";
static NSString *gReplacementText = nil;

static NSString *TKMapStatusBarText(id text)
{
    if (![text isKindOfClass:[NSString class]]) return text;
    NSString *string = (NSString *)text;
    // 前置长度快速失败：目标串只有两个字符，非 2 长度直接透传，省去 isEqualToString。
    if (string.length != 2) return text;
    if (![string isEqualToString:kTargetText]) return text;
    return gReplacementText ?: string;
}

static void TKHookStringView(const char *className)
{
    Class klass = objc_getClass(className);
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
            // ᴀ = U+1D00，UTF-8 为 E1 B4 80；转义字节运行时构造并缓存，避免编译期剥离非 ASCII。
            gReplacementText = [NSString stringWithUTF8String:"5G\xE1\xB4\x80"];

            // UI 体系（SpringBoard 内部前缀）/ ST 体系（UIKit 宿主、控制中心前缀）
            TKHookStringView("_UIStatusBarStringView");
            TKHookStringView("STUIStatusBarStringView");
        } @catch (NSException *exception) {
            // 静默兜底：类缺失或替换异常都不应导致宿主崩溃
        }
    }
}
