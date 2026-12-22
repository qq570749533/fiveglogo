//
//  TKFiveGLogoMain.m
//  纯 Objective-C 运行时方法替换，不依赖 CydiaSubstrate / ElleKit / libhooker 导出符号。
//  目标：把 SpringBoard 状态栏纯 “5G” 显示为 “5Gᴀ”（U+1D00）。
//

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static NSString *const kTargetText = @"5G";
static NSString *gReplacementText = nil;

static NSString *TKMapText(id text)
{
    if (![text isKindOfClass:[NSString class]]) return text;
    NSString *string = text;
    if (string.length != 2 || ![string isEqualToString:kTargetText]) return text;
    return gReplacementText ?: string;
}

static void TKHookSelector(Class klass, SEL selector)
{
    Method method = class_getInstanceMethod(klass, selector);
    if (!method) return;

    IMP original = method_getImplementation(method);
    method_setImplementation(method, imp_implementationWithBlock(^(id self, id text) {
        ((void (*)(id, SEL, id))original)(self, selector, TKMapText(text));
    }));
}

static const char *const kClassNames[] = {
    "_UIStatusBarStringView",
    "STUIStatusBarStringView",
};

static const SEL kSelectors[] = {
    @selector(setText:),
    @selector(setOriginalText:),
};

__attribute__((constructor))
static void TKFiveGLogoInitialize(void)
{
    @autoreleasepool {
        @try {
            // ᴀ = U+1D00，UTF-8 为 E1 B4 80；转义字节运行时构造并缓存。
            gReplacementText = [NSString stringWithUTF8String:"5G\xE1\xB4\x80"];
            for (size_t i = 0; i < sizeof(kClassNames) / sizeof(kClassNames[0]); ++i) {
                Class klass = objc_getClass(kClassNames[i]);
                if (!klass) continue;
                for (size_t j = 0; j < sizeof(kSelectors) / sizeof(kSelectors[0]); ++j) {
                    TKHookSelector(klass, kSelectors[j]);
                }
            }
        } @catch (NSException *exception) {}
    }
}
