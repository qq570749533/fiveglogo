//
//  TKFiveGLogoMain.m
//  纯 Objective-C 运行时方法替换，不依赖 CydiaSubstrate / ElleKit / libhooker 导出符号。
//  目标：把 SpringBoard 状态栏纯 “5G” 显示为 “5Gᴀ”（U+1D00）。
//

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static NSString *const kTargetText = @"5G";
static NSString *gReplacementText = nil;

static NSString *TKMapStatusBarText(id text)
{
    if (![text isKindOfClass:[NSString class]]) return text;
    NSString *string = (NSString *)text;
    if (string.length != 2) return text;
    if (![string isEqualToString:kTargetText]) return text;
    return gReplacementText ?: string;
}

static void TKHookSelector(Class klass, SEL selector)
{
    Method method = class_getInstanceMethod(klass, selector);
    if (!method) return;

    IMP original = method_getImplementation(method);
    method_setImplementation(method, imp_implementationWithBlock(^(id self, id text) {
        ((void (*)(id, SEL, id))original)(self, selector, TKMapStatusBarText(text));
    }));
}

static void TKHookStringView(const char *className)
{
    Class klass = objc_getClass(className);
    if (!klass) return;

    // 两条文案赋值入口并行覆盖：直接文案与原始文案，任一命中即替换。
    TKHookSelector(klass, @selector(setText:));
    TKHookSelector(klass, @selector(setOriginalText:));
}

__attribute__((constructor))
static void TKFiveGLogoInitialize(void)
{
    @autoreleasepool {
        @try {
            // ᴀ = U+1D00，UTF-8 为 E1 B4 80；转义字节运行时构造并缓存。
            gReplacementText = [NSString stringWithUTF8String:"5G\xE1\xB4\x80"];
            TKHookStringView("_UIStatusBarStringView");
            TKHookStringView("STUIStatusBarStringView");
        } @catch (NSException *exception) {
            // 类缺失或替换异常时静默兜底，不拖垮宿主
        }
    }
}
