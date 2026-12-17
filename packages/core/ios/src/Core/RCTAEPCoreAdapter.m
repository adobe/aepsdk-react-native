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

#import "RCTAEPCoreAdapter.h"
@import AEPCore;
@import AEPServices;
#import "RCTAEPCoreDataBridge.h"

static NSString* const APP_ID_KEY = @"appId";
static NSString* const LIFECYCLE_AUTOMATIC_TRACKING_ENABLED_KEY = @"lifecycleAutomaticTrackingEnabled";
static NSString* const LIFECYCLE_ADDITIONAL_CONTEXT_DATA_KEY = @"lifecycleAdditionalContextData";
static NSString* const APP_GROUP_IOS_KEY = @"appGroupIOS";

@implementation RCTAEPCoreAdapter

+ (void)setWrapperTypeReactNative {
    [AEPMobileCore setWrapperType:AEPWrapperTypeReactNative];
}

+ (NSString *)extensionVersion {
    return [AEPMobileCore extensionVersion];
}

+ (void)configureWithAppId:(NSString *)appId {
    [AEPMobileCore configureWithAppId:appId];
}

+ (void)configureWithFilePath:(NSString *)filePath {
    [AEPMobileCore configureWithFilePath:filePath];
}

+ (void)updateConfiguration:(NSDictionary *)configMap {
    [AEPMobileCore updateConfiguration:configMap];
}

+ (void)clearUpdatedConfiguration {
    [AEPMobileCore clearUpdatedConfiguration];
}

+ (void)setLogLevel:(NSString *)mode {
    [AEPMobileCore setLogLevel:[RCTAEPCoreDataBridge logLevelFromString:mode]];
}

+ (NSString *)logLevel {
    return [RCTAEPCoreDataBridge stringFromLogLevel:[AEPLog logFilter]];
}

+ (void)getPrivacyStatus:(void (^)(NSString *status))completion {
    [AEPMobileCore getPrivacyStatus:^(enum AEPPrivacyStatus status) {
        completion([RCTAEPCoreDataBridge stringFromPrivacyStatus:status]);
    }];
}

+ (void)setPrivacyStatus:(NSString *)privacyStatus {
    [AEPMobileCore setPrivacyStatus:[RCTAEPCoreDataBridge privacyStatusFromString:privacyStatus]];
}

+ (void)getSdkIdentities:(void (^)(NSString *_Nullable content, NSError *_Nullable error))completion {
    [AEPMobileCore getSdkIdentities:completion];
}

+ (void)setAppGroup:(NSString *)appGroup {
    [AEPMobileCore setAppGroup:appGroup];
}

+ (void)collectPii:(NSDictionary *)data {
    [AEPMobileCore collectPii:[RCTAEPCoreDataBridge sanitizeDictionaryToContainClass:[NSString class] WithDictionary:data]];
}

+ (void)setAdvertisingIdentifier:(nullable NSString *)advertisingIdentifier {
    [AEPMobileCore setAdvertisingIdentifier:advertisingIdentifier];
}

+ (void)setPushIdentifier:(nullable NSData *)pushIdentifier {
    [AEPMobileCore setPushIdentifier:pushIdentifier];
}

+ (void)trackAction:(nullable NSString *)action data:(nullable NSDictionary *)data {
    [AEPMobileCore trackAction:action data:data];
}

+ (void)trackState:(nullable NSString *)state data:(nullable NSDictionary *)data {
    [AEPMobileCore trackState:state data:data];
}

+ (void)resetIdentities {
    [AEPMobileCore resetIdentities];
}

+ (void)collectMessageInfo:(NSDictionary *)messageInfo {
    [AEPMobileCore collectMessageInfo:messageInfo];
}

+ (void)collectLaunchInfo:(NSDictionary *)userInfo {
    [AEPMobileCore collectLaunchInfo:userInfo];
}

+ (BOOL)dispatchEvent:(NSDictionary *)event {
    AEPEvent *aepEvent = [RCTAEPCoreDataBridge eventFromDictionary:event];
    if (!aepEvent) {
        return NO;
    }
    [AEPMobileCore dispatch:aepEvent];
    return YES;
}

+ (BOOL)dispatchEvent:(NSDictionary *)event
       timeoutSeconds:(double)timeoutSeconds
             response:(void (^)(NSDictionary *_Nullable responseEvent))response {
    AEPEvent *requestEvent = [RCTAEPCoreDataBridge eventFromDictionary:event];
    if (!requestEvent) {
        return NO;
    }
    [AEPMobileCore dispatch:requestEvent timeout:timeoutSeconds responseCallback:^(AEPEvent * _Nullable responseEvent) {
        response(responseEvent ? [RCTAEPCoreDataBridge dictionaryFromEvent:responseEvent] : nil);
    }];
    return YES;
}

+ (void)registerEventListenerWithType:(NSString *)type
                               source:(NSString *)source
                             listener:(void (^)(NSDictionary *event))listener {
    [AEPMobileCore registerEventListenerWithType:type source:source listener:^(AEPEvent * _Nonnull event) {
        listener([RCTAEPCoreDataBridge dictionaryFromEvent:event]);
    }];
}

+ (void)updateProfileAttributes:(NSDictionary *)attributes label:(NSString *)label {
    // ProfileAttributes is Swift-only, so dispatch the same event core builds for it.
    NSMutableDictionary *eventData = [NSMutableDictionary dictionary];
    id timeZone = attributes[@"timeZone"];
    if ([timeZone isKindOfClass:[NSString class]]) {
        if ([NSTimeZone timeZoneWithName:timeZone] == nil) {
            [AEPLog warningWithLabel:label message:[NSString stringWithFormat:@"updateProfileAttributes: unrecognized timeZone %@", timeZone]];
            return;
        }
        eventData[@"timeZone"] = timeZone;
    }
    if (eventData.count == 0) {
        [AEPLog debugWithLabel:label message:@"updateProfileAttributes: no attributes set, skipping dispatch"];
        return;
    }
    AEPEvent *event = [[AEPEvent alloc] initWithName:@"Update Profile Attributes"
                                                type:@"com.adobe.eventType.generic.profileAttributes"
                                              source:@"com.adobe.eventSource.requestContent"
                                                data:eventData];
    [AEPMobileCore dispatch:event];
}

+ (void)initializeWithOptions:(NSDictionary *)initOptions
                        label:(NSString *)label
                      resolve:(void (^)(void))resolve
                       reject:(void (^)(NSString *message))reject {
    if (!initOptions || ![initOptions isKindOfClass:[NSDictionary class]]) {
        reject(@"InitOptions must be a valid dictionary.");
        return;
    }

    @try {
        NSString *appId = initOptions[APP_ID_KEY];
        AEPInitOptions *options;

        if (!appId || ![appId isKindOfClass:[NSString class]]) {
            [AEPLog traceWithLabel:label message:@"No appId provided, initializing with default options."];
            options = [[AEPInitOptions alloc] init];
        } else {
            options = [[AEPInitOptions alloc] initWithAppId:appId];
            [AEPLog traceWithLabel:label message:[NSString stringWithFormat:@"Initializing with appId: %@", appId]];
        }

        NSNumber *lifecycleTrackingEnabled = initOptions[LIFECYCLE_AUTOMATIC_TRACKING_ENABLED_KEY];
        if (!lifecycleTrackingEnabled || ![lifecycleTrackingEnabled isKindOfClass:[NSNumber class]]) {
            [AEPLog traceWithLabel:label message:@"Lifecycle tracking not specified, using default value."];
        } else {
            options.lifecycleAutomaticTrackingEnabled = [lifecycleTrackingEnabled boolValue];
            [AEPLog traceWithLabel:label message:[NSString stringWithFormat:@"Setting lifecycle tracking to: %@", lifecycleTrackingEnabled.boolValue ? @"enabled" : @"disabled"]];
        }

        NSDictionary *lifecycleAdditionalContextData = initOptions[LIFECYCLE_ADDITIONAL_CONTEXT_DATA_KEY];
        if ([lifecycleAdditionalContextData isKindOfClass:[NSDictionary class]]) {
            [AEPLog traceWithLabel:label message:[NSString stringWithFormat:@"Lifecycle Additional Context Data: %@", lifecycleAdditionalContextData]];
            [options setLifecycleAdditionalContextData:lifecycleAdditionalContextData];
        }

        NSString *appGroupIOS = initOptions[APP_GROUP_IOS_KEY];
        if ([appGroupIOS isKindOfClass:[NSString class]]) {
            [AEPLog traceWithLabel:label message:[NSString stringWithFormat:@"Setting app group: %@", appGroupIOS]];
            options.appGroup = appGroupIOS;
        }

        [AEPMobileCore initializeWithOptions:options completion:^{
            [AEPLog traceWithLabel:label message:@"AEP Mobile SDK initialized successfully."];
            resolve();
        }];
    } @catch (NSException *exception) {
        [AEPLog errorWithLabel:label message:[NSString stringWithFormat:@"Error initializing AEP SDK: %@", exception.reason]];
        reject(@"Exception occurred while initializing AEP SDK.");
    }
}

+ (void)traceWithLabel:(NSString *)label message:(NSString *)message {
    [AEPLog traceWithLabel:label message:message];
}

+ (void)debugWithLabel:(NSString *)label message:(NSString *)message {
    [AEPLog debugWithLabel:label message:message];
}

+ (void)warningWithLabel:(NSString *)label message:(NSString *)message {
    [AEPLog warningWithLabel:label message:message];
}

+ (void)errorWithLabel:(NSString *)label message:(NSString *)message {
    [AEPLog errorWithLabel:label message:message];
}

+ (BOOL)isNoneError:(NSError *)error {
    return error.code == AEPErrorNone;
}

+ (BOOL)isCallbackTimeoutError:(NSError *)error {
    return error.code == AEPErrorCallbackTimeout;
}

@end
