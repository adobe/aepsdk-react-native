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

// Foundation-only facade over AEPIdentity; see RCTAEPCoreAdapter.h.

NS_ASSUME_NONNULL_BEGIN

@interface RCTAEPIdentityAdapter : NSObject

+ (NSString *)extensionVersion;
+ (void)appendVisitorInfoForURL:(NSString *)baseURL
                     completion:(void (^)(NSString *_Nullable url, NSError *_Nullable error))completion;
+ (void)getUrlVariables:(void (^)(NSString *_Nullable variables, NSError *_Nullable error))completion;
+ (void)getIdentifiers:(void (^)(NSArray<NSDictionary *> *_Nullable identifiers, NSError *_Nullable error))completion;
+ (void)getExperienceCloudId:(void (^)(NSString *_Nullable ecid, NSError *_Nullable error))completion;
+ (void)syncIdentifier:(NSString *)identifierType
            identifier:(NSString *)identifier
   authenticationState:(NSString *)authenticationState;
+ (void)syncIdentifiers:(nullable NSDictionary *)identifiers;
+ (void)syncIdentifiers:(nullable NSDictionary *)identifiers authenticationState:(NSString *)authenticationState;

@end

NS_ASSUME_NONNULL_END
