#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <dispatch/dispatch.h>

// Neutralizes App Attest so LiveContainer login fails fast instead of hanging.
// It cannot forge an attestation; if the server hard-requires one, login still fails.

static NSError *unsupportedError(void) {
    return [NSError errorWithDomain:@"com.apple.devicecheck.error" code:1 userInfo:nil];
}

static BOOL ret_no(id self, SEL _cmd) { return NO; }

static void gen_key(id self, SEL _cmd, void (^h)(NSString *, NSError *)) {
    if (!h) return;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{ h(nil, unsupportedError()); });
}

static void attest_key(id self, SEL _cmd, NSString *k, NSData *d, void (^h)(NSData *, NSError *)) {
    if (!h) return;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{ h(nil, unsupportedError()); });
}

static void swap(Class c, SEL s, IMP imp, const char *types) {
    Method m = class_getInstanceMethod(c, s);
    if (m) method_setImplementation(m, imp);
    else class_addMethod(c, s, imp, types);
}

__attribute__((constructor))
static void init(void) {
    Class c = objc_getClass("DCAppAttestService");
    if (!c) return;
    swap(c, @selector(isSupported), (IMP)ret_no, "c@:");
    swap(c, @selector(generateKeyWithCompletionHandler:), (IMP)gen_key, "v@:@?");
    swap(c, @selector(attestKey:clientDataHash:completionHandler:), (IMP)attest_key, "v@:@@@?");
    swap(c, @selector(generateAssertion:clientDataHash:completionHandler:), (IMP)attest_key, "v@:@@@?");
    NSLog(@"[ClaudeLCFix] App Attest neutralized");
}
