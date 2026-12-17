/*
Copyright 2022 Adobe. All rights reserved.
This file is licensed to you under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License. You may obtain a copy
of the License at http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software distributed under
the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR REPRESENTATIONS
OF ANY KIND, either express or implied. See the License for the specific language
governing permissions and limitations under the License.
*/

#import <React/RCTConvert.h>
#import "RCTAEPCore.h"
#import "RCTAEPCoreAdapter.h"

static NSString* const EXTENSION_NAME = @"RCTAEPCore";
static NSString* const FAILED_TO_CONVERT_EVENT_MESSAGE = @"Failed to convert dictionary to Event";

// Old-arch iOS (classic bridge): NativeModules only exposes methods registered via
// RCT_EXPORT_METHOD. Protocol/Turbo selectors alone are invisible to JavaScript.
#if USE_INTEROP_ROOT && !RCT_NEW_ARCH_ENABLED
#define AEP_CORE_METHOD(method) RCT_EXPORT_METHOD(method)
#else
#define AEP_CORE_METHOD(method) - (void)method
#endif

static NSString* const EVENT_LISTENER_EVENT_NAME = @"AEPCoreEvent";

@implementation RCTAEPCore {
    // MobileCore has no way to unregister a listener, so register each type/source pair only once.
    NSMutableSet<NSString *> *_registeredListeners;
}

@synthesize callableJSModules = _callableJSModules;

+ (BOOL)requiresMainQueueSetup {
  return NO;
}

- (dispatch_queue_t)methodQueue
{
    return dispatch_get_main_queue();
}

+ (void) initialize {
    [super initialize];
    [RCTAEPCoreAdapter setWrapperTypeReactNative];
}

RCT_EXPORT_MODULE(NativeAEPCore);

#if !USE_INTEROP_ROOT || RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativeAEPCoreSpecJSI>(params);
}
#endif

- (NSData *)dataFromHexString:(NSString *)string {
    NSMutableData *result = [[NSMutableData alloc] init];

    for (int i = 0; i + 2 <= string.length; i += 2) {
        NSRange range = NSMakeRange(i, 2);
        NSString* hexStr = [string substringWithRange:range];
        NSScanner* scanner = [NSScanner scannerWithString:hexStr];
        unsigned int intValue;
        [scanner scanHexInt:&intValue];
        unsigned char uc = (unsigned char) intValue;
        [result appendBytes:&uc length:1];
    }

    return [NSData dataWithData:result];
}

#pragma mark - NativeAEPCoreSpec protocol methods

AEP_CORE_METHOD(extensionVersion:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
    resolve([RCTAEPCoreAdapter extensionVersion]);
}

AEP_CORE_METHOD(configureWithAppId:(NSString *)appId) {
    [RCTAEPCoreAdapter configureWithAppId:appId];
}

AEP_CORE_METHOD(updateConfiguration:(NSDictionary *)configMap) {
    [RCTAEPCoreAdapter updateConfiguration:configMap];
}

AEP_CORE_METHOD(clearUpdatedConfiguration) {
     [RCTAEPCoreAdapter clearUpdatedConfiguration];
}

AEP_CORE_METHOD(setLogLevel:(NSString *)mode) {
    [RCTAEPCoreAdapter setLogLevel:mode];
}

AEP_CORE_METHOD(getLogLevel:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
    resolve([RCTAEPCoreAdapter logLevel]);
}

AEP_CORE_METHOD(getPrivacyStatus:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
    [RCTAEPCoreAdapter getPrivacyStatus:^(NSString *status) {
        resolve(status);
    }];
}

AEP_CORE_METHOD(setPrivacyStatus:(NSString *)privacyStatus) {
    [RCTAEPCoreAdapter setPrivacyStatus:privacyStatus];
}

AEP_CORE_METHOD(getSdkIdentities:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
    [RCTAEPCoreAdapter getSdkIdentities:^(NSString * _Nullable content, NSError * _Nullable error) {
        if (error) {
            [self handleError:error rejecter:reject errorLocation:@"getSdkIdentities"];
        } else {
            resolve(content);
        }
    }];
}

AEP_CORE_METHOD(setAppGroup:(NSString *)appGroup) {
    [RCTAEPCoreAdapter setAppGroup:appGroup];
}

#pragma mark - Generic methods

AEP_CORE_METHOD(collectPii:(NSDictionary *)data) {
    [RCTAEPCoreAdapter collectPii:data];
}

AEP_CORE_METHOD(setAdvertisingIdentifier:(NSString *)advertisingIdentifier) {
    [RCTAEPCoreAdapter setAdvertisingIdentifier:advertisingIdentifier];
}

AEP_CORE_METHOD(setPushIdentifier:(NSString *)pushIdentifier) {
    [RCTAEPCoreAdapter setPushIdentifier:[self dataFromHexString:pushIdentifier]];
}

AEP_CORE_METHOD(trackAction:(NSString *)action
                  contextData:(NSDictionary *)contextData) {
    [RCTAEPCoreAdapter trackAction:action data:contextData];
}

AEP_CORE_METHOD(trackState:(NSString *)state
                  contextData:(NSDictionary *)contextData) {
    [RCTAEPCoreAdapter trackState:state data:contextData];
}

AEP_CORE_METHOD(dispatchEvent:(NSDictionary *)event
                  resolve:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
     if (![RCTAEPCoreAdapter dispatchEvent:event]) {
         reject(EXTENSION_NAME, FAILED_TO_CONVERT_EVENT_MESSAGE, nil);
     }
}

AEP_CORE_METHOD(dispatchEventWithResponseCallback:(NSDictionary *)event
                  timeoutMS:(double)timeoutMS
                  resolve:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {

    double timeout = timeoutMS / 1000.0;

    BOOL dispatched = [RCTAEPCoreAdapter dispatchEvent:event timeoutSeconds:timeout response:^(NSDictionary * _Nullable responseEvent) {
         if (responseEvent == nil) {
             reject(EXTENSION_NAME, @"general.callback.timeout", nil);
         } else {
             resolve(responseEvent);
         }
    }];
    if (!dispatched) {
        reject(EXTENSION_NAME, FAILED_TO_CONVERT_EVENT_MESSAGE, nil);
    }
}

AEP_CORE_METHOD(setSmallIconResourceID:(double)resourceID) {
    [RCTAEPCoreAdapter traceWithLabel:EXTENSION_NAME message:@"setSmallIconResourceID is not supported on iOS"];
}

AEP_CORE_METHOD(setLargeIconResourceID:(double)resourceID) {
    [RCTAEPCoreAdapter traceWithLabel:EXTENSION_NAME message:@"setLargeIconResourceID is not supported on iOS"];
}

AEP_CORE_METHOD(resetIdentities) {
     [RCTAEPCoreAdapter resetIdentities];
}

AEP_CORE_METHOD(collectMessageInfo:(NSDictionary *)messageInfo) {
    [RCTAEPCoreAdapter collectMessageInfo:messageInfo];
}

AEP_CORE_METHOD(collectLaunchInfo:(NSDictionary *)userInfo) {
    [RCTAEPCoreAdapter collectLaunchInfo:userInfo];
}

AEP_CORE_METHOD(configureWithFileInPath:(NSString *)filePath) {
    [RCTAEPCoreAdapter configureWithFilePath:filePath];
}

AEP_CORE_METHOD(configureWithFileInAssets:(NSString *)fileName) {
    NSString *path = [[NSBundle mainBundle] pathForResource:fileName ofType:nil];
    if (!path) {
        [RCTAEPCoreAdapter warningWithLabel:EXTENSION_NAME message:[NSString stringWithFormat:@"configureWithFileInAssets: file %@ not found in the main bundle", fileName]];
        return;
    }
    [RCTAEPCoreAdapter configureWithFilePath:path];
}

AEP_CORE_METHOD(registerEventListener:(NSString *)eventType
                          eventSource:(NSString *)eventSource) {
    if (eventType == nil || eventSource == nil) {
        return;
    }
    NSString *key = [NSString stringWithFormat:@"%@|%@", eventType, eventSource];
    @synchronized (self) {
        if (_registeredListeners == nil) {
            _registeredListeners = [NSMutableSet set];
        }
        if ([_registeredListeners containsObject:key]) {
            return;
        }
        [_registeredListeners addObject:key];
    }
    __weak RCTAEPCore *weakSelf = self;
    [RCTAEPCoreAdapter registerEventListenerWithType:eventType source:eventSource listener:^(NSDictionary * _Nonnull event) {
        RCTAEPCore *strongSelf = weakSelf;
        if (strongSelf == nil || strongSelf->_callableJSModules == nil) {
            return;
        }
        [strongSelf->_callableJSModules invokeModule:@"RCTDeviceEventEmitter"
                                              method:@"emit"
                                            withArgs:@[EVENT_LISTENER_EVENT_NAME, event]];
    }];
}

AEP_CORE_METHOD(updateProfileAttributes:(NSDictionary *)attributes) {
    [RCTAEPCoreAdapter updateProfileAttributes:attributes label:EXTENSION_NAME];
}

/**
 * Initializes the AEP Mobile SDK with the provided initialization options.
 */
AEP_CORE_METHOD(initialize:(NSDictionary *)initOptions
                  resolve:(RCTPromiseResolveBlock)resolve
                  reject:(RCTPromiseRejectBlock)reject) {
    [RCTAEPCoreAdapter initializeWithOptions:initOptions
                                       label:EXTENSION_NAME
                                     resolve:^{ resolve(nil); }
                                      reject:^(NSString *message) { reject(EXTENSION_NAME, message, nil); }];
}

#pragma mark - Helper methods

- (void) handleError:(NSError *) error rejecter:(RCTPromiseRejectBlock) reject errorLocation:(NSString *) location {
    NSString *errorTimeOut = [NSString stringWithFormat:@"%@ call timed out", location];
    NSString *errorUnexpected = [NSString stringWithFormat:@"%@ call returned an unexpected error", location];

    if (!error || !reject) {
        return;
    }

    if (error && ![RCTAEPCoreAdapter isNoneError:error]) {
        if ([RCTAEPCoreAdapter isCallbackTimeoutError:error]) {
        reject(EXTENSION_NAME, errorTimeOut, error);
        }
    } else {
        reject(EXTENSION_NAME, errorUnexpected, error);
    }
}

@end
