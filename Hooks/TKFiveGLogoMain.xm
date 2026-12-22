#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "TKFiveGLogoPrivate.h"

// 关联对象键：标记该字符串视图是蜂窝数据网络类型视图（区别于运营商名视图）
static void *TKFiveGLogoIsDataKey = &TKFiveGLogoIsDataKey;

// 仅把原生纯 5G 替换为 5Gᴀ；5G+ / 5GUC / 5GE 等保持原样
static NSString *const TKFiveGLogoOriginal = @"5G";
static NSString *const TKFiveGLogoReplacement = @"5Gᴀ";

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
        %orig(TKFiveGLogoReplacement);
        return;
    }
    %orig;
}

%end
