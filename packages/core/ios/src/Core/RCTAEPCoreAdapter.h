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

#import <Foundation/Foundation.h>

// Foundation-only facade over AEPCore/AEPServices so the Objective-C++ TurboModules
// never import the AEP modules (that would need -fcxx-modules, which breaks on prebuilt React).

NS_ASSUME_NONNULL_BEGIN

@interface RCTAEPCoreAdapter : NSObject

+ (void)setWrapperTypeReactNative;
+ (NSString *)extensionVersion;

+ (void)configureWithAppId:(NSString *)appId;
+ (void)configureWithFilePath:(NSString *)filePath;
+ (void)updateConfiguration:(NSDictionary *)configMap;
+ (void)clearUpdatedConfiguration;

+ (void)setLogLevel:(NSString *)mode;
+ (NSString *)logLevel;

+ (void)getPrivacyStatus:(void (^)(NSString *status))completion;
+ (void)setPrivacyStatus:(NSString *)privacyStatus;
+ (void)getSdkIdentities:(void (^)(NSString *_Nullable content, NSError *_Nullable error))completion;
+ (void)setAppGroup:(NSString *)appGroup;

+ (void)collectPii:(NSDictionary *)data;
+ (void)setAdvertisingIdentifier:(nullable NSString *)advertisingIdentifier;
+ (void)setPushIdentifier:(nullable NSData *)pushIdentifier;
+ (void)trackAction:(nullable NSString *)action data:(nullable NSDictionary *)data;
+ (void)trackState:(nullable NSString *)state data:(nullable NSDictionary *)data;
+ (void)resetIdentities;
+ (void)collectMessageInfo:(NSDictionary *)messageInfo;
+ (void)collectLaunchInfo:(NSDictionary *)userInfo;

// Returns NO when the dictionary cannot be converted to an Event.
+ (BOOL)dispatchEvent:(NSDictionary *)event;
+ (BOOL)dispatchEvent:(NSDictionary *)event
       timeoutSeconds:(double)timeoutSeconds
             response:(void (^)(NSDictionary *_Nullable responseEvent))response;

+ (void)registerEventListenerWithType:(NSString *)type
                               source:(NSString *)source
                             listener:(void (^)(NSDictionary *event))listener;
+ (void)updateProfileAttributes:(NSDictionary *)attributes label:(NSString *)label;

+ (void)initializeWithOptions:(NSDictionary *)initOptions
                        label:(NSString *)label
                      resolve:(void (^)(void))resolve
                       reject:(void (^)(NSString *message))reject;

+ (void)traceWithLabel:(NSString *)label message:(NSString *)message;
+ (void)debugWithLabel:(NSString *)label message:(NSString *)message;
+ (void)warningWithLabel:(NSString *)label message:(NSString *)message;
+ (void)errorWithLabel:(NSString *)label message:(NSString *)message;

+ (BOOL)isNoneError:(NSError *)error;
+ (BOOL)isCallbackTimeoutError:(NSError *)error;

@end

NS_ASSUME_NONNULL_END
