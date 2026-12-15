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

import NativeAEPLifecycle from './NativeAEPLifecycle';

interface ILifecycle {
  extensionVersion: () => Promise<string>;
  lifecycleStart: (additionalContextData?: Record<string, string>) => void;
  lifecyclePause: () => void;
}

const RCTAEPLifecycle: ILifecycle = NativeAEPLifecycle;

const Lifecycle: ILifecycle = {
  /**
   * Returns the version of the Lifecycle extension
   * @return  {string} Promise a promise that resolves with the extension version
   */
  extensionVersion(): Promise<string> {
    return Promise.resolve(RCTAEPLifecycle.extensionVersion());
  },

  /**
   * Starts a new lifecycle session. Note that on React Native the SDK starts and pauses
   * lifecycle automatically when lifecycle tracking is enabled, so calling this
   * manually may result in inaccurate lifecycle metrics.
   * @param {Record<string, string>} [additionalContextData] optional additional context data to be added to the lifecycle start event
   */
  lifecycleStart(additionalContextData?: Record<string, string>) {
    RCTAEPLifecycle.lifecycleStart(additionalContextData);
  },

  /**
   * Pauses the current lifecycle session. Should be called when the app goes to the background.
   */
  lifecyclePause() {
    RCTAEPLifecycle.lifecyclePause();
  }
};

export default Lifecycle;
