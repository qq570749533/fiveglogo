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

// 归属垫层：class_getInstanceMethod 可能拿到父类的方法，直接改 IMP 会污染父类
// 与所有兄弟子类（两个状态栏类若共用父类实现还会叠两层）。先确认方法归属本类；
// 继承来的先在本类加一层同 IMP 的 override，再只替换本类这一层。
static BOOL TKMethodBelongsToClass(Class klass, SEL selector)
{
    unsigned int count = 0;
    Method *list = class_copyMethodList(klass, &count);
    BOOL found = NO;
    for (unsigned int i = 0; i < count; i++) {
        if (method_getName(list[i]) == selector) { found = YES; break; }
    }
    free(list);
    return found;
}

static void TKHookSelector(Class klass, SEL selector)
{
    Method method = class_getInstanceMethod(klass, selector);
    if (!method) return;

    IMP original = method_getImplementation(method);
    if (!original) return;
    if (!TKMethodBelongsToClass(klass, selector)) {
        if (!class_addMethod(klass, selector, original, method_getTypeEncoding(method))) return;
        method = class_getInstanceMethod(klass, selector);
        if (!method || !TKMethodBelongsToClass(klass, selector)) return;
    }
    IMP replacement = imp_implementationWithBlock(^(id self, id text) {
        ((void (*)(id, SEL, id))original)(self, selector, TKMapText(text));
    });
    if (!replacement) return;
    method_setImplementation(method, replacement);
}

static const char *const kClassNames[] = {
    "_UIStatusBarStringView",
    "STUIStatusBarStringView",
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
                TKHookSelector(klass, @selector(setText:));
            }
        } @catch (NSException *exception) {}
    }
}
