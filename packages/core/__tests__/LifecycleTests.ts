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

jest.mock('../src/NativeAEPLifecycle', () => ({
  __esModule: true,
  default: {
    extensionVersion: jest.fn().mockResolvedValue('1.0.0'),
    lifecycleStart: jest.fn(),
    lifecyclePause: jest.fn()
  }
}));
jest.mock('../src/NativeAEPCore', () => ({
  __esModule: true,
  default: { extensionVersion: jest.fn().mockResolvedValue('1.0.0') }
}));
jest.mock('../src/NativeAEPIdentity', () => ({
  __esModule: true,
  default: { extensionVersion: jest.fn().mockResolvedValue('1.0.0') }
}));
jest.mock('../src/NativeAEPSignal', () => ({
  __esModule: true,
  default: { extensionVersion: jest.fn().mockResolvedValue('1.0.0') }
}));

import { Lifecycle } from '../src';
import NativeAEPLifecycle from '../src/NativeAEPLifecycle';

describe('Lifecycle', () => {
  it('extensionVersion is called', async () => {
    expect(Lifecycle.extensionVersion).toBeDefined();
    await Lifecycle.extensionVersion();
    expect(NativeAEPLifecycle.extensionVersion).toHaveBeenCalled();
  });

  it('lifecycleStart is called with additional context data', () => {
    Lifecycle.lifecycleStart({ key: 'value' });
    expect(NativeAEPLifecycle.lifecycleStart).toHaveBeenCalledWith({ key: 'value' });
  });

  it('lifecycleStart is called without additional context data', () => {
    Lifecycle.lifecycleStart();
    expect(NativeAEPLifecycle.lifecycleStart).toHaveBeenCalledWith(undefined);
  });

  it('lifecyclePause is called', () => {
    Lifecycle.lifecyclePause();
    expect(NativeAEPLifecycle.lifecyclePause).toHaveBeenCalled();
  });
});
