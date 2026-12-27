#import "FinderAlias.h"
#import <CoreServices/CoreServices.h>

// Finder still writes Carbon alias records inside its toolbar preference.
// Keep this legacy format isolated from the actual modern bookmark file.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
NSData *THAliasRecord(NSURL *url) {
    FSRef ref;
    AliasHandle handle = NULL;
    if (!CFURLGetFSRef((__bridge CFURLRef)url, &ref) ||
        FSNewAlias(NULL, &ref, &handle) != noErr || !handle) return nil;
    NSData *data = [NSData dataWithBytes:*handle length:GetHandleSize((Handle)handle)];
    DisposeHandle((Handle)handle);
    return data;
}

NSString *THAliasPath(NSData *data) {
    CFDataRef bookmark = CFURLCreateBookmarkDataFromAliasRecord(NULL, (__bridge CFDataRef)data);
    if (!bookmark) return nil;
    NSDictionary *values = [NSURL resourceValuesForKeys:@[NSURLPathKey]
                                      fromBookmarkData:(__bridge NSData *)bookmark];
    CFRelease(bookmark);
    return values[NSURLPathKey];
}
#pragma clang diagnostic pop

// Bridging the reference URL to Swift URL turns it back into a path URL.
NSString *THFileReference(NSURL *url) {
    return url.fileReferenceURL.absoluteString;
}
