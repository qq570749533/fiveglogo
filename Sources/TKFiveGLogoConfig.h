#pragma once

#import <Foundation/Foundation.h>

@interface TKFiveGLogoConfig : NSObject
+ (instancetype)tk_fiveglogo_shared;
- (BOOL)tk_fiveglogo_isEnabled;
- (id)tk_fiveglogo_valueForKey:(NSString *)key defaultValue:(id)defaultValue;
- (void)tk_fiveglogo_reload;
@end
