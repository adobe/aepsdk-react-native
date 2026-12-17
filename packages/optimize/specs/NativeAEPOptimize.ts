/*
 * Copyright 2026 Adobe. All rights reserved.
 * This file is licensed to you under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 */

import type { TurboModule } from 'react-native';
import type { EventEmitter } from 'react-native/Libraries/Types/CodegenTypes';
import { TurboModuleRegistry } from 'react-native';

export type PropositionsPayload = {
  propositions: Object;
};

export interface Spec extends TurboModule {
  extensionVersion(): Promise<string>;
  clearCachedPropositions(): void;
  getPropositions(decisionScopeNames: Array<string>): Promise<Object>;
  updatePropositions(
    decisionScopeNames: Array<string>,
    xdm?: Object,
    data?: Object,
    onSuccess?: (propositions: Object) => void,
    onError?: (error: Object) => void
  ): void;
  getPropositionsWithTimeout(decisionScopeNames: Array<string>, timeoutSeconds: number): Promise<Object>;
  updatePropositionsWithTimeout(
    decisionScopeNames: Array<string>,
    xdm: Object | undefined,
    data: Object | undefined,
    timeoutSeconds: number,
    onSuccess?: (propositions: Object) => void,
    onError?: (error: Object) => void
  ): void;
  onPropositionsUpdate(): void;
  multipleOffersDisplayed(offersArray: Array<Object>): void;
  multipleOffersGenerateDisplayInteractionXdm(offersArray: Array<Object>): Promise<Object>;
  offerDisplayed(offerId: string, propositionMap: Object): void;
  offerTapped(offerId: string, propositionMap: Object): void;
  generateDisplayInteractionXdm(offerId: string, propositionMap: Object): Promise<Object>;
  generateTapInteractionXdm(offerId: string, propositionMap: Object): Promise<Object>;
  generateReferenceXdm(propositionMap: Object): Promise<Object>;
  // Legacy event support (required for interop path's NativeEventEmitter)
  addListener(eventName: string): void;
  removeListeners(count: number): void;
  // TurboModule event support (codegen generates emitOnPropositionsUpdated:)
  // Different name from the legacy sendEventWithName:@"onPropositionsUpdate"
  // to avoid conflict between bridge and JSI event channels.
  readonly onPropositionsUpdated: EventEmitter<PropositionsPayload>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('NativeAEPOptimize');
