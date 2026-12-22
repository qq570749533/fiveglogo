#import "TKFiveGLogoConfig.h"
#import "TKFiveGLogoPreferences.h"

@interface TKFiveGLogoConfig ()
@property (atomic, copy) NSDictionary *snapshot;
@property (nonatomic, strong) dispatch_queue_t reloadQueue;
@end

static void tk_fiveglogo_preferencesDidChange(CFNotificationCenterRef center, void *observer,
                                          CFStringRef name, const void *object, CFDictionaryRef info) {
    TKFiveGLogoConfig *config = (__bridge TKFiveGLogoConfig *)observer;
    dispatch_async(config.reloadQueue, ^{
        [config tk_fiveglogo_reload];
    });
}

@implementation TKFiveGLogoConfig

+ (instancetype)tk_fiveglogo_shared {
    static TKFiveGLogoConfig *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _reloadQueue = dispatch_queue_create("com.tk.fiveglogo.preferences", DISPATCH_QUEUE_SERIAL);
        [self tk_fiveglogo_reload];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
            (__bridge const void *)self, tk_fiveglogo_preferencesDidChange,
            (__bridge CFStringRef)TKFiveGLogoPreferencesChanged, NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);
        // Close the window between the first read and observer registration.
        dispatch_async(_reloadQueue, ^{ [self tk_fiveglogo_reload]; });
    }
    return self;
}

- (void)tk_fiveglogo_reload {
    self.snapshot = tk_fiveglogo_readPreferences();
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:TKFiveGLogoPreferencesChanged object:self];
    });
}

- (id)tk_fiveglogo_valueForKey:(NSString *)key defaultValue:(id)defaultValue {
    return self.snapshot[key] ?: defaultValue;
}

- (BOOL)tk_fiveglogo_isEnabled {
    id value = [self tk_fiveglogo_valueForKey:@"enabled" defaultValue:@(YES)];
    return [value isKindOfClass:[NSNumber class]] ? [value boolValue] : YES;
}

- (void)dealloc {
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                            (__bridge const void *)self);
}

@end
