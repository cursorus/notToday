#import <UIKit/UIKit.h>

#define PREFS @"/var/jb/var/mobile/Library/Preferences/com.cursorus.nottoday.list.plist"

%group Block
%hook UIViewController
- (void)presentViewController:(UIViewController *)vc animated:(BOOL)animated completion:(void (^)(void))completion {
    if ([vc isKindOfClass:[UIAlertController class]] &&
        ((UIAlertController *)vc).preferredStyle == UIAlertControllerStyleAlert) {
        if (completion) completion();
        return;
    }
    %orig;
}
%end

%hook UIAlertView
- (void)show {}
%end
%end

%ctor {
    NSString *bid = [NSBundle mainBundle].bundleIdentifier;
    if (!bid) return;
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:PREFS];
    if ([d[bid] boolValue]) {
        %init(Block);
    }
}
