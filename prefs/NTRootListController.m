#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

#define PREFS @"/var/jb/var/mobile/Library/Preferences/com.cursorus.nottoday.list.plist"

@interface LSApplicationProxy : NSObject
@property (readonly) NSString *applicationIdentifier;
@property (readonly) NSString *applicationType;
- (NSString *)localizedName;
@end

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (NSArray<LSApplicationProxy *> *)allInstalledApplications;
@end

@interface NTRootListController : PSListController
@end

@implementation NTRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *apps = [NSMutableArray array];
        for (LSApplicationProxy *app in [[LSApplicationWorkspace defaultWorkspace] allInstalledApplications]) {
            if ([app.applicationType isEqualToString:@"User"]) [apps addObject:app];
        }
        [apps sortUsingComparator:^NSComparisonResult(LSApplicationProxy *a, LSApplicationProxy *b) {
            return [[a localizedName] localizedCaseInsensitiveCompare:[b localizedName]];
        }];

        NSMutableArray *specs = [NSMutableArray array];
        PSSpecifier *group = [PSSpecifier groupSpecifierWithName:@"Блокировать окна в"];
        [group setProperty:@"После переключения перезапусти приложение." forKey:@"footerText"];
        [specs addObject:group];

        for (LSApplicationProxy *app in apps) {
            PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:[app localizedName]
                                                            target:self
                                                               set:@selector(setEnabled:specifier:)
                                                               get:@selector(enabled:)
                                                            detail:Nil
                                                              cell:PSSwitchCell
                                                              edit:Nil];
            [s setProperty:app.applicationIdentifier forKey:@"bid"];
            [specs addObject:s];
        }
        _specifiers = specs;
    }
    return _specifiers;
}

- (id)enabled:(PSSpecifier *)s {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:PREFS];
    return @([d[[s propertyForKey:@"bid"]] boolValue]);
}

- (void)setEnabled:(id)value specifier:(PSSpecifier *)s {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithContentsOfFile:PREFS] ?: [NSMutableDictionary dictionary];
    d[[s propertyForKey:@"bid"]] = value;
    [[NSFileManager defaultManager] createDirectoryAtPath:[PREFS stringByDeletingLastPathComponent]
                              withIntermediateDirectories:YES attributes:nil error:nil];
    [d writeToFile:PREFS atomically:YES];
}

@end
