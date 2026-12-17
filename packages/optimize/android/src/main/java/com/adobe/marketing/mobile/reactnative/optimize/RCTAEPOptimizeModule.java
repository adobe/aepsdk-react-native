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
package com.adobe.marketing.mobile.reactnative.optimize;

import android.util.Log;
import com.adobe.marketing.mobile.AdobeCallback;
import com.adobe.marketing.mobile.AdobeCallbackWithError;
import com.adobe.marketing.mobile.optimize.AdobeCallbackWithOptimizeError;
import com.adobe.marketing.mobile.optimize.AEPOptimizeError;
import com.adobe.marketing.mobile.AdobeError;
import com.adobe.marketing.mobile.LoggingMode;
import com.adobe.marketing.mobile.MobileCore;
import com.adobe.marketing.mobile.optimize.DecisionScope;
import com.adobe.marketing.mobile.optimize.Offer;
import com.adobe.marketing.mobile.optimize.OfferType;
import com.adobe.marketing.mobile.optimize.OfferUtils;
import com.adobe.marketing.mobile.optimize.Optimize;
import com.adobe.marketing.mobile.optimize.OptimizeProposition;
import com.adobe.marketing.mobile.util.DataReader;
import com.adobe.marketing.mobile.util.DataReaderException;
import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.ReadableMap;
import com.facebook.react.bridge.WritableMap;
import com.facebook.react.bridge.WritableNativeMap;
import com.facebook.react.bridge.Callback;
import android.util.Log;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import androidx.annotation.Nullable;

public class RCTAEPOptimizeModule extends ReactContextBaseJavaModule {

    private static final String TAG = "RCTAEPOptimizeModule";
    private final ReactApplicationContext reactContext;
    // Cache of <Proposition ID, Proposition>
    private final Map<String, OptimizeProposition> propositionCache = new ConcurrentHashMap<>();
    private boolean propositionsUpdateListenerRegistered = false;

    public RCTAEPOptimizeModule(ReactApplicationContext reactContext) {
        super(reactContext);
        this.reactContext = reactContext;
    }

    @Override
    public String getName() {
        return "NativeAEPOptimize";
    }

    @ReactMethod
    public void offerDisplayed(final String offerId, final ReadableMap propositionMap) {
        final Map<String, Object> eventData = RCTAEPOptimizeUtil.convertReadableMapToMap(propositionMap);
        final OptimizeProposition proposition = OptimizeProposition.fromEventData(eventData);
        for (Offer offer : proposition.getOffers()) {
            if (offer.getId().equalsIgnoreCase(offerId)) {
                offer.displayed();
                break;
            }
        }
    }

    @ReactMethod
    public void extensionVersion(final Promise promise) {
        promise.resolve(Optimize.extensionVersion());
    }

    @ReactMethod
    public void clearCachedPropositions() {
        // clear the react native cache
        clearPropositionsCache();
        // clear the native cache
        Optimize.clearCachedPropositions();
    }

    @ReactMethod
    public void updatePropositions(final ReadableArray decisionScopesArray, ReadableMap xdm, ReadableMap data, @Nullable final Callback successCallback, @Nullable final Callback errorCallback) {
        Log.d(TAG, "updatePropositions called");
        final List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);

        Map<String, Object> mapXdm = xdm != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(xdm) : Collections.<String, Object>emptyMap();
        Map<String, Object> mapData = data != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(data) : Collections.<String, Object>emptyMap();
        
        Optimize.updatePropositions(decisionScopeList, mapXdm, mapData, new AdobeCallbackWithOptimizeError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(final AEPOptimizeError adobeError) {
                Log.e(TAG, "updatePropositions callback failed: " );
                if (errorCallback != null) {
                    final WritableMap response = RCTAEPOptimizeUtil.convertAEPOptimizeErrorToWritableMap(adobeError);
                    Log.d(TAG, "Invoking JS errorCallback with error: ");
                    errorCallback.invoke(response);
                }
            }

            @Override
            public void call(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {

                cachePropositionOffers(decisionScopePropositionMap);
                Log.d(TAG, "updatePropositions callback success.");
                if (successCallback != null) {
                    final WritableMap response = RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap);
                    Log.d(TAG, "Invoking JS successCallback with success: " + response.toString());
                    successCallback.invoke(response);
                }
            }
        });
    }

    @ReactMethod
    public void getPropositions(final ReadableArray decisionScopesArray, final Promise promise) {
        final List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);

        Optimize.getPropositions(decisionScopeList, new AdobeCallbackWithError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(final AdobeError adobeError) {
                promise.reject(String.valueOf(adobeError.getErrorCode()), adobeError.getErrorName());
            }

            @Override
            public void call(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                cachePropositionOffers(decisionScopePropositionMap);
                final WritableMap writableMap = new WritableNativeMap();
                for (final Map.Entry<DecisionScope, OptimizeProposition> entry : decisionScopePropositionMap.entrySet()) {
                    writableMap.putMap(entry.getKey().getName(), RCTAEPOptimizeUtil.convertPropositionToWritableMap(entry.getValue()));
                }
                promise.resolve(writableMap);
            }
        });
    }

    @ReactMethod
    public void getPropositionsWithTimeout(final ReadableArray decisionScopesArray, final double timeoutSeconds, final Promise promise) {
        final List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);

        Optimize.getPropositions(decisionScopeList, timeoutSeconds, new AdobeCallbackWithError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(final AdobeError adobeError) {
                promise.reject(String.valueOf(adobeError.getErrorCode()), adobeError.getErrorName());
            }

            @Override
            public void call(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                cachePropositionOffers(decisionScopePropositionMap);
                final WritableMap writableMap = new WritableNativeMap();
                for (final Map.Entry<DecisionScope, OptimizeProposition> entry : decisionScopePropositionMap.entrySet()) {
                    writableMap.putMap(entry.getKey().getName(), RCTAEPOptimizeUtil.convertPropositionToWritableMap(entry.getValue()));
                }
                promise.resolve(writableMap);
            }
        });
    }

    @ReactMethod
    public void updatePropositionsWithTimeout(final ReadableArray decisionScopesArray, ReadableMap xdm, ReadableMap data, final double timeoutSeconds, @Nullable final Callback successCallback, @Nullable final Callback errorCallback) {
        final List<DecisionScope> decisionScopeList = RCTAEPOptimizeUtil.createDecisionScopes(decisionScopesArray);

        Map<String, Object> mapXdm = xdm != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(xdm) : Collections.<String, Object>emptyMap();
        Map<String, Object> mapData = data != null ? RCTAEPOptimizeUtil.convertReadableMapToMap(data) : Collections.<String, Object>emptyMap();

        Optimize.updatePropositions(decisionScopeList, mapXdm, mapData, timeoutSeconds, new AdobeCallbackWithOptimizeError<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void fail(final AEPOptimizeError adobeError) {
                if (errorCallback != null) {
                    errorCallback.invoke(RCTAEPOptimizeUtil.convertAEPOptimizeErrorToWritableMap(adobeError));
                }
            }

            @Override
            public void call(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                cachePropositionOffers(decisionScopePropositionMap);
                if (successCallback != null) {
                    successCallback.invoke(RCTAEPOptimizeUtil.createCallbackResponse(decisionScopePropositionMap));
                }
            }
        });
    }

    private void cachePropositionOffers(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
        for (final Map.Entry<DecisionScope, OptimizeProposition> entry : decisionScopePropositionMap.entrySet()) {
            OptimizeProposition proposition = entry.getValue();
            if (proposition == null) {
                continue;
            }

            String activityId = null;
            try {
                Map<String, Object> activity = proposition.getActivity();
                if (activity != null && activity.containsKey("id")) {
                    activityId = DataReader.getString(activity, "id");
                } else {
                    Map<String, Object> scopeDetails = proposition.getScopeDetails();
                    if (scopeDetails != null && scopeDetails.containsKey("activity")) {
                        Map<String, Object> scopeDetailsActivity = DataReader.getTypedMap(Object.class, scopeDetails, "activity");
                        if (scopeDetailsActivity != null && scopeDetailsActivity.containsKey("id")) {
                            activityId = DataReader.getString(scopeDetailsActivity, "id");
                        }
                    }
                }
            } catch (DataReaderException e) {
                Log.w(TAG, "Failed to extract activity ID from proposition: " + e.getMessage());
                continue;
            }

            if (activityId != null) {
                propositionCache.put(activityId, proposition);
            }
        }
    }

    private void clearPropositionsCache() {
        propositionCache.clear();
    }

    @ReactMethod
    public void multipleOffersDisplayed(final ReadableArray offersArray) {
        List<Offer> nativeOffers = RCTAEPOptimizeUtil.getNativeOffers(offersArray, propositionCache);

        if (!nativeOffers.isEmpty()) {
            Log.d(TAG, "multipleOffersDisplayed: calling display for: " + nativeOffers.size() + " offers: " + nativeOffers.toString());
            OfferUtils.displayed(nativeOffers);
        }
    }

    @ReactMethod
    public void multipleOffersGenerateDisplayInteractionXdm(final ReadableArray offersArray, final Promise promise) {
        List<Offer> nativeOffers = RCTAEPOptimizeUtil.getNativeOffers(offersArray, propositionCache);

        if (!nativeOffers.isEmpty()) {
            Log.d(TAG, "multipleOffersGenerateDisplayInteractionXdm: calling generateDisplayInteractionXdm for: " + nativeOffers.size() + " offers: " + nativeOffers.toString());
            final Map<String, Object> interactionXdm = OfferUtils.generateDisplayInteractionXdm(nativeOffers);
            final WritableMap writableMap = RCTAEPOptimizeUtil.convertMapToWritableMap(interactionXdm);
            promise.resolve(writableMap);
        } else {
            promise.reject("multipleOffersGenerateDisplayInteractionXdm", "Error in generating Display interaction XDM for multiple offers: " + offersArray.toString());
        }
    }

    @ReactMethod
    public void onPropositionsUpdate() {
        if (propositionsUpdateListenerRegistered) {
            Log.d(TAG, "onPropositionsUpdate: AEP listener already registered, skipping duplicate registration.");
            return;
        }
        propositionsUpdateListenerRegistered = true;
        Optimize.onPropositionsUpdate(new AdobeCallback<Map<DecisionScope, OptimizeProposition>>() {
            @Override
            public void call(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
                cachePropositionOffers(decisionScopePropositionMap);
                sendUpdatedPropositionsEvent(decisionScopePropositionMap);
            }
        });
    }

    @ReactMethod
    public void offerTapped(final String offerId, final ReadableMap propositionMap) {
        final Map<String, Object> eventData = RCTAEPOptimizeUtil.convertReadableMapToMap(propositionMap);
        final OptimizeProposition proposition = OptimizeProposition.fromEventData(eventData);
        for (Offer offer : proposition.getOffers()) {
            if (offer.getId().equalsIgnoreCase(offerId)) {
                offer.tapped();
                break;
            }
        }
    }

    @ReactMethod
    public void generateDisplayInteractionXdm(final String offerId, final ReadableMap propositionMap, final Promise promise) {
        final Map<String, Object> eventData = RCTAEPOptimizeUtil.convertReadableMapToMap(propositionMap);
        final OptimizeProposition proposition = OptimizeProposition.fromEventData(eventData);
        Offer offerDisplayed = null;
        for (Offer offer : proposition.getOffers()) {
            if (offer.getId().equalsIgnoreCase(offerId)) {
                offerDisplayed = offer;
                break;
            }
        }

        if (offerDisplayed != null) {
            final Map<String, Object> interactionXdm = offerDisplayed.generateDisplayInteractionXdm();
            final WritableMap writableMap = RCTAEPOptimizeUtil.convertMapToWritableMap(interactionXdm);
            promise.resolve(writableMap);
        } else {
            promise.reject("generateDisplayInteractionXdm", "Error in generating Display interaction XDM for offer with id: " + offerId);
        }
    }

    @ReactMethod
    public void generateTapInteractionXdm(final String offerId, final ReadableMap propositionMap, final Promise promise) {
        final Map<String, Object> eventData = RCTAEPOptimizeUtil.convertReadableMapToMap(propositionMap);
        final OptimizeProposition proposition = OptimizeProposition.fromEventData(eventData);
        Offer offerTapped = null;
        for (Offer offer : proposition.getOffers()) {
            if (offer.getId().equalsIgnoreCase(offerId)) {
                offerTapped = offer;
                break;
            }
        }

        if (offerTapped != null) {
            final Map<String, Object> interactionXdm = offerTapped.generateTapInteractionXdm();
            final WritableMap writableMap = RCTAEPOptimizeUtil.convertMapToWritableMap(interactionXdm);
            promise.resolve(writableMap);
        } else {
            promise.reject("generateTapInteractionXdm", "Error in generating Tap interaction XDM for offer with id: " + offerId);
        }
    }

    @ReactMethod
    public void generateReferenceXdm(final ReadableMap propositionMap, final Promise promise) {
        final Map<String, Object> propositionEventData = RCTAEPOptimizeUtil.convertReadableMapToMap(propositionMap);
        final OptimizeProposition proposition = OptimizeProposition.fromEventData(propositionEventData);
        if (proposition != null) {
            Map<String, Object> referenceXdm = proposition.generateReferenceXdm();
            final WritableMap writableMap = RCTAEPOptimizeUtil.convertMapToWritableMap(referenceXdm);
            promise.resolve(writableMap);
        } else {
            promise.reject("generateReferenceXdm", "Error in generating Reference XDM.");
        }
    }

    // Required for React Native built in EventEmitter Calls.
    @ReactMethod
    public void addListener(String eventName) {}

    // Required for React Native built in EventEmitter Calls.
    @ReactMethod
    public void removeListeners(Integer count) {}

    private static Offer createOffer(Map<String, Object> offerEventData) {
        String id = (String) offerEventData.get("id");
        String type = (String) offerEventData.get("type");
        String content = (String) offerEventData.get("content");
        final Offer.Builder offerBuilder = new Offer.Builder(id, OfferType.from(type), content);
        offerBuilder.setEtag((String) offerEventData.get("etag"));
        offerBuilder.setSchema((String) offerEventData.get("schema"));
        offerBuilder.setLanguage((List<String>) offerEventData.get("language"));
        offerBuilder.setCharacteristics((Map<String, String>) offerEventData.get("characteristics"));
        Offer offer = offerBuilder.build();
        return offer;
    }

    private void sendUpdatedPropositionsEvent(final Map<DecisionScope, OptimizeProposition> decisionScopePropositionMap) {
        RCTAEPOptimizeUtil.emitOnPropositionsUpdate(reactContext, decisionScopePropositionMap, false);
    }
}