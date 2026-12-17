/*
 * Copyright 2026 Adobe. All rights reserved.
 * This file is licensed to you under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 *
 * Turbo Native Module implementation per https://reactnative.dev/docs/turbo-native-modules-introduction
 * Extends the spec base (NativeAEPOptimizeSpec); does not extend or reference RCTAEPOptimizeModule.
 */

package com.adobe.marketing.mobile.reactnative.optimize;

import android.util.Log;

import androidx.annotation.Nullable;

import com.adobe.marketing.mobile.AdobeCallback;
import com.adobe.marketing.mobile.AdobeCallbackWithError;
import com.adobe.marketing.mobile.AdobeError;
import com.adobe.marketing.mobile.optimize.AdobeCallbackWithOptimizeError;
import com.adobe.marketing.mobile.optimize.AEPOptimizeError;
import com.adobe.marketing.mobile.optimize.DecisionScope;
import com.adobe.marketing.mobile.optimize.Optimize;
import com.adobe.marketing.mobile.optimize.OptimizeProposition;

import com.facebook.react.bridge.Arguments;
import com.facebook.react.bridge.Callback;
import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.ReadableMap;
import com.facebook.react.bridge.WritableMap;

import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Turbo Native Module implementation. Extends the Codegen spec base;
 * used when USE_INTEROP_ROOT is false.
 */
public class NativeAEPOptimizeModule extends NativeAEPOptimizeSpec {

    public static final String NAME = "NativeAEPOptimize";
    private static final String TAG = "NativeAEPOptimizeModule";

    private final Map<String, OptimizeProposition> propositionCache = new ConcurrentHashMap<>();
    private boolean propositionsUpdateListenerRegistered = false;

    public NativeAEPOptimizeModule(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    @Override
    public String getName() {
        return NAME;
    }

    @Override
    public void invalidate() {
        propositionCache.clear();
    }

    @Override
    public void extensionVersion(Promise promise) {
        promise.resolve(Optimize.extensionVersion());
    }

    @Override
    public void clearCachedPropositions() {
        propositionCache.clear();
        Optimize.clearCachedPropositions();
    }

    @Override
    public void getPropositionsWithTimeout(ReadableArray decisionScopesArray, double timeoutSeconds, Promise promise) {
        List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);
        Optimize.getPropositions(decisionScopeList, timeoutSeconds, new AdobeCallbackWithError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(AdobeError adobeError) {
                promise.reject(String.valueOf(adobeError.getErrorCode()), adobeError.getErrorName());
            }

            @Override
            public void call(Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                RCTAEPOptimizeUtil.cachePropositionOffers(decisionScopePropositionMap, propositionCache);
                promise.resolve(RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
            }
        });
    }

    @Override
    public void updatePropositionsWithTimeout(
            ReadableArray decisionScopesArray,
            @Nullable ReadableMap xdm,
            @Nullable ReadableMap data,
            double timeoutSeconds,
            @Nullable Callback successCallback,
            @Nullable Callback errorCallback) {
        List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);
        Map<String, Object> mapXdm = xdm != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(xdm) : Collections.<String, Object>emptyMap();
        Map<String, Object> mapData = data != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(data) : Collections.<String, Object>emptyMap();

        Optimize.updatePropositions(decisionScopeList, mapXdm, mapData, timeoutSeconds, new AdobeCallbackWithOptimizeError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(AEPOptimizeError adobeError) {
                if (errorCallback != null) {
                    errorCallback.invoke(RCTAEPOptimizeUtil.convertAEPOptimizeErrorToWritableMap(adobeError));
                }
            }

            @Override
            public void call(Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                RCTAEPOptimizeUtil.cachePropositionOffers(decisionScopePropositionMap, propositionCache);
                if (successCallback != null) {
                    successCallback.invoke(RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
                }
            }
        });
    }

    @Override
    public void getPropositions(ReadableArray decisionScopesArray, Promise promise) {
        List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);
        Optimize.getPropositions(decisionScopeList, new AdobeCallbackWithError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(AdobeError adobeError) {
                promise.reject(String.valueOf(adobeError.getErrorCode()), adobeError.getErrorName());
            }

            @Override
            public void call(Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                RCTAEPOptimizeUtil.cachePropositionOffers(decisionScopePropositionMap, propositionCache);
                promise.resolve(RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
            }
        });
    }

    @Override
    public void updatePropositions(
            ReadableArray decisionScopesArray,
            @Nullable ReadableMap xdm,
            @Nullable ReadableMap data,
            @Nullable Callback successCallback,
            @Nullable Callback errorCallback) {
        Log.d(TAG, "updatePropositions called");
        List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);
        Map<String, Object> mapXdm = xdm != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(xdm) : Collections.<String, Object>emptyMap();
        Map<String, Object> mapData = data != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(data) : Collections.<String, Object>emptyMap();

        Optimize.updatePropositions(decisionScopeList, mapXdm, mapData, new AdobeCallbackWithOptimizeError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(AEPOptimizeError adobeError) {
                Log.e(TAG, "updatePropositions callback failed");
                if (errorCallback != null) {
                    WritableMap response = RCTAEPOptimizeUtil.convertAEPOptimizeErrorToWritableMap(adobeError);
                    errorCallback.invoke(response);
                }
            }

            @Override
            public void call(Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                RCTAEPOptimizeUtil.cachePropositionOffers(decisionScopePropositionMap, propositionCache);
                Log.d(TAG, "updatePropositions callback success.");
                if (successCallback != null) {
                    successCallback.invoke(RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
                }
            }
        });
    }

    @Override
    public void onPropositionsUpdate() {
        // AEP SDK stacks listeners on each call — register once per module instance.
        if (propositionsUpdateListenerRegistered) {
            Log.d(TAG, "onPropositionsUpdate: AEP listener already registered, skipping duplicate registration.");
            return;
        }
        propositionsUpdateListenerRegistered = true;
        Optimize.onPropositionsUpdate(new AdobeCallback<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void call(Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                RCTAEPOptimizeUtil.cachePropositionOffers(decisionScopePropositionMap, propositionCache);
                // Wrap in { propositions: ... } to match PropositionsPayload spec type.
                // Delivered via JSI EventEmitterCallback (CodegenTypes.EventEmitter), not RCTDeviceEventEmitter.
                WritableMap payload = Arguments.createMap();
                payload.putMap("propositions", RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
                emitOnPropositionsUpdated(payload);
                // Android JS subscribes via DeviceEventEmitter (flat map). Do not gate on hasActiveReactInstance —
                // SDK callbacks can fire before the instance flag is set on RN 0.85 new arch.
                RCTAEPOptimizeUtil.emitOnPropositionsUpdate(
                        getReactApplicationContext(), decisionScopePropositionMap, false);
            }
        });
    }

    @Override
    public void multipleOffersDisplayed(ReadableArray offersArray) {
        RCTAEPOptimizeUtil.multipleOffersDisplayed(offersArray, propositionCache);
    }

    @Override
    public void multipleOffersGenerateDisplayInteractionXdm(ReadableArray offersArray, Promise promise) {
        RCTAEPOptimizeUtil.multipleOffersGenerateDisplayInteractionXdm(offersArray, propositionCache, promise);
    }

    @Override
    public void offerDisplayed(String offerId, ReadableMap propositionMap) {
        RCTAEPOptimizeUtil.offerDisplayed(offerId, propositionMap);
    }

    @Override
    public void offerTapped(String offerId, ReadableMap propositionMap) {
        RCTAEPOptimizeUtil.offerTapped(offerId, propositionMap);
    }

    @Override
    public void generateDisplayInteractionXdm(String offerId, ReadableMap propositionMap, Promise promise) {
        RCTAEPOptimizeUtil.generateDisplayInteractionXdm(offerId, propositionMap, promise);
    }

    @Override
    public void generateTapInteractionXdm(String offerId, ReadableMap propositionMap, Promise promise) {
        RCTAEPOptimizeUtil.generateTapInteractionXdm(offerId, propositionMap, promise);
    }

    @Override
    public void generateReferenceXdm(ReadableMap propositionMap, Promise promise) {
        RCTAEPOptimizeUtil.generateReferenceXdm(propositionMap, promise);
    }

    // addListener/removeListeners kept for NativeEventEmitter compatibility (interop path).
    @Override
    public void addListener(String eventName) {
    }

    @Override
    public void removeListeners(double count) {
    }
}
