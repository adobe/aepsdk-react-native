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

#import "RCTAEPIdentityAdapter.h"
@import AEPIdentity;
@import AEPCore;
@import AEPServices;

// Visitor ID Auth State
static NSString* const AEP_VISITOR_AUTH_STATE_AUTHENTICATED = @"VISITOR_AUTH_STATE_AUTHENTICATED";
static NSString* const AEP_VISITOR_AUTH_STATE_LOGGED_OUT = @"VISITOR_AUTH_STATE_LOGGED_OUT";
static NSString* const AEP_VISITOR_AUTH_STATE_UNKNOWN = @"VISITOR_AUTH_STATE_UNKNOWN";

// Visitor ID
static NSString* const VISITOR_ID_ID_ORIGIN_KEY = @"idOrigin";
static NSString* const VISITOR_ID_ID_TYPE_KEY = @"idType";
static NSString* const VISITOR_ID_ID_KEY = @"identifier";
static NSString* const VISITOR_ID_AUTH_STATE_KEY = @"authenticationState";

static AEPMobileVisitorAuthState authStateFromString(NSString* authStateString) {
    if ([authStateString isEqualToString:AEP_VISITOR_AUTH_STATE_AUTHENTICATED]) {
        return AEPMobileVisitorAuthStateAuthenticated;
    } else if ([authStateString isEqualToString:AEP_VISITOR_AUTH_STATE_LOGGED_OUT]) {
        return AEPMobileVisitorAuthStateLoggedOut;
    }

    return AEPMobileVisitorAuthStateUnknown;
}

static NSString* stringFromAuthState(AEPMobileVisitorAuthState authState) {
    switch (authState) {
        case AEPMobileVisitorAuthStateAuthenticated:
            return AEP_VISITOR_AUTH_STATE_AUTHENTICATED;
        case AEPMobileVisitorAuthStateLoggedOut:
            return AEP_VISITOR_AUTH_STATE_LOGGED_OUT;
        default:
            return AEP_VISITOR_AUTH_STATE_UNKNOWN;
    }
}

@implementation RCTAEPIdentityAdapter

+ (NSString *)extensionVersion {
    return [AEPMobileIdentity extensionVersion];
}

+ (void)appendVisitorInfoForURL:(NSString *)baseURL
                     completion:(void (^)(NSString *_Nullable url, NSError *_Nullable error))completion {
    [AEPMobileIdentity appendToUrl:[NSURL URLWithString:baseURL] completion:^(NSURL * _Nullable url, NSError * _Nullable error) {
        completion(url.absoluteString, error);
    }];
}

+ (void)getUrlVariables:(void (^)(NSString *_Nullable variables, NSError *_Nullable error))completion {
    [AEPMobileIdentity getUrlVariables:completion];
}

+ (void)getIdentifiers:(void (^)(NSArray<NSDictionary *> *_Nullable identifiers, NSError *_Nullable error))completion {
    [AEPMobileIdentity getIdentifiers:^(NSArray<id<AEPIdentifiable>> * _Nullable visitorIDs, NSError * _Nullable error) {
        if (error) {
            completion(nil, error);
            return;
        }
        NSMutableArray *visitorIDArr = [NSMutableArray array];
        for (id<AEPIdentifiable> visitorId in visitorIDs) {
            NSMutableDictionary *visitorIdDict = [NSMutableDictionary dictionary];
            visitorIdDict[VISITOR_ID_ID_ORIGIN_KEY] = visitorId.origin;
            visitorIdDict[VISITOR_ID_ID_TYPE_KEY] = visitorId.type;
            visitorIdDict[VISITOR_ID_ID_KEY] = visitorId.identifier;
            visitorIdDict[VISITOR_ID_AUTH_STATE_KEY] = stringFromAuthState(visitorId.authenticationState);
            [visitorIDArr addObject:visitorIdDict];
        }
        completion(visitorIDArr, nil);
    }];
}

+ (void)getExperienceCloudId:(void (^)(NSString *_Nullable ecid, NSError *_Nullable error))completion {
    [AEPMobileIdentity getExperienceCloudId:completion];
}

+ (void)syncIdentifier:(NSString *)identifierType
            identifier:(NSString *)identifier
   authenticationState:(NSString *)authenticationState {
    [AEPMobileIdentity syncIdentifierWithType:identifierType identifier:identifier authenticationState:authStateFromString(authenticationState)];
}

+ (void)syncIdentifiers:(nullable NSDictionary *)identifiers {
    [AEPMobileIdentity syncIdentifiers:identifiers];
}

+ (void)syncIdentifiers:(nullable NSDictionary *)identifiers authenticationState:(NSString *)authenticationState {
    [AEPMobileIdentity syncIdentifiers:identifiers authenticationState:authStateFromString(authenticationState)];
}

@end
