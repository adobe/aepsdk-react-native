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

import { DeviceEventEmitter, EmitterSubscription } from 'react-native';
import NativeAEPCore from './NativeAEPCore';
import Event from './models/Event';
import { LogLevel } from './models/LogLevel';
import { PrivacyStatus } from './models/PrivacyStatus';
import { InitOptions } from './models/InitOptions';
import { ProfileAttributes } from './models/ProfileAttributes';

interface IMobileCore {
  extensionVersion: () => Promise<string>;
  configureWithAppId: (appId?: string) => void;
  updateConfiguration: (configMap?: Record<string, any>) => void;
  setLogLevel: (mode: LogLevel) => void;
  getLogLevel: () => Promise<LogLevel>;
  setPrivacyStatus: (privacyStatus: PrivacyStatus) => void;
  getPrivacyStatus: () => Promise<PrivacyStatus>;
  getSdkIdentities: () => Promise<string>;
  dispatchEvent: (event: Event) => Promise<boolean>;
  dispatchEventWithResponseCallback: (event: Event, timeoutMS: number) => Promise<Event>;
  trackAction: (action?: string, contextData?: Record<string, any>) => void;
  trackState: (state?: string, contextData?: Record<string, string>) => void;
  setAdvertisingIdentifier: (advertisingIdentifier?: string) => void;
  setPushIdentifier: (pushIdentifier?: string) => void;
  collectPii: (data: Record<string, string>) => void;
  setSmallIconResourceID: (resourceID: number) => void;
  setLargeIconResourceID: (resourceID: number) => void;
  setAppGroup: (appGroup?: string) => void;
  resetIdentities: () => void;
  collectMessageInfo: (messageInfo: Record<string, any>) => void;
  collectLaunchInfo: (userInfo: Record<string, any>) => void;
  configureWithFileInPath: (filePath: string) => void;
  configureWithFileInAssets: (fileName: string) => void;
  updateProfileAttributes: (attributes: ProfileAttributes) => void;
  registerEventListener: (
    eventType: string,
    eventSource: string,
    callback: (event: Event) => void
  ) => EmitterSubscription;
  clearUpdatedConfiguration: () => void;
  initialize: (initOptions: InitOptions) => Promise<void>;
  initializeWithAppId: (appId: string) => Promise<void>;
}

const RCTAEPCore = NativeAEPCore;

const MobileCore: IMobileCore = {
  /**
   * Returns the version of the AEPCore extension
   * @return  {string} Promise a promise that resolves with the extension version
   */
  extensionVersion(): Promise<string> {
    return Promise.resolve(RCTAEPCore.extensionVersion());
  },
  
 /**
 * Initializes the MobileCore with the provided initialization options.
 *
 * This method sets up the Adobe Mobile Services SDK with the specified configuration.
 * The initialization process includes setting the Adobe Mobile Services App ID, enabling 
 * or disabling automatic lifecycle tracking, and passing additional lifecycle context data.
 *
 * @param {InitOptions} initOptions - The options to use for initialization.
 *   - `appId` (string, required): A unique identifier assigned to the app instance by Adobe Mobile Services.
 *   - `lifecycleAutomaticTrackingEnabled` (boolean, optional): Determines whether automatic lifecycle 
 *      tracking should be enabled. Defaults to `true` if not provided.
 *   - `lifecycleAdditionalContextData` (object, optional): Key-value pairs of additional context data 
 *      to be included with lifecycle events.
 *   - `appGroupIOS` (string, optional): The application group identifier for iOS, enabling data sharing 
 *      between the main app and its extensions.
 *
 * @returns {Promise<void>} A promise that resolves when the initialization is complete.
 */
  initialize(initOptions: InitOptions): Promise<void> {
    return RCTAEPCore.initialize(initOptions);
  },

/**
 * Initializes the MobileCore with the provided application ID.
 * 
 * @param appId - a unique identifier assigned to the app instance by the Adobe Mobile Services.
 */
  initializeWithAppId(appId: string): Promise<void> {
    return this.initialize({appId});
  },
  /**
   * Load remote configuration specified by the given application ID
   *
   * Configure the SDK by downloading the remote configuration file hosted on Adobe servers
   * specified by the given application ID. The configuration file is cached once downloaded
   * and used in subsequent calls to this API. If the remote file is updated after the first
   * download, the updated file is downloaded and replaces the cached file.
   *
   * The appid is preserved, and on application restarts, the remote configuration file specified by \p appid
   * is downloaded and applied to the SDK.
   *
   * On failure to download the remote configuration file, the SDK is configured using the cached
   * file if it exists, or if no cache file exists then the existing configuration remains unchanged.
   *
   * Calls to this API will replace any existing SDK configuration except those set using
   * AEPCore::updateConfiguration: or AEPCore::setPrivacyStatus:. Configuration updates
   * made using AEPCore::updateConfiguration:
   * and AEPCore::setPrivacyStatus: are always applied on top of configuration changes made using this API.
   *
   * @param  {String?} appId a unique identifier assigned to the app instance by the Adobe Mobile Services. It is automatically
   * added to the ADBMobile JSON file when downloaded from the Adobe Mobile Services UI and can be
   * found in Manage App Settings. A value of `nil` has no effect.
   */
  configureWithAppId(appId?: string) {
    RCTAEPCore.configureWithAppId(appId);
  },

  /**
   *
   * @brief You can clear any programmatic updates made to the configuration via this API. 
   *
   */
   clearUpdatedConfiguration() {
    RCTAEPCore.clearUpdatedConfiguration();
  },

  /**
   * Update specific configuration parameters
   *
   * Update the current SDK configuration with specific key/value pairs. Keys not found in the current
   * configuration are added. Configuration updates are preserved and applied over existing or new
   * configurations set by calling AEPCore::configureWithAppId: or AEPCore::configureWithFileInPath:,
   * even across application restarts.
   *
   * Using `nil` values is allowed and effectively removes the configuration parameter from the current configuration.
   *
   * @param  {Record<string, any>} configMap configuration key/value pairs to be updated or added. A value of `nil` has no effect.
   */
  updateConfiguration(configMap?: Record<string, any>) {
    RCTAEPCore.updateConfiguration(configMap);
  },

  /**
   * Set the logging level of the SDK
   *
   * @param {LogLevel} mode LogLevel to be used by the SDK
   */
  setLogLevel(mode: LogLevel) {
    RCTAEPCore.setLogLevel(mode);
  },

  /**
   * Get the {@link LogLevel} level for the Mobile SDK
   * @return the set {@code LogLevel}
   */

  getLogLevel(): Promise<LogLevel> {
    return RCTAEPCore.getLogLevel() as Promise<LogLevel>;
  },

  /**
   * Set the Adobe Mobile Privacy status
   *
   * @param privacyStatus {@linkPrivacyStatus} to be set to the SDK
   */
  setPrivacyStatus(privacyStatus: PrivacyStatus) {
    RCTAEPCore.setPrivacyStatus(privacyStatus);
  },

  /**
   * Get the current Adobe Mobile Privacy Status
   *
   * @return {PrivacyStatus} the current privacy status
   */
  getPrivacyStatus(): Promise<PrivacyStatus> {
    return RCTAEPCore.getPrivacyStatus() as Promise<PrivacyStatus>;
  },

  /**
   * Calls the provided callback with a JSON string containing all of the user's identities known by the SDK
   *
   * @return {string?} known identifier as a JSON string
   */
  getSdkIdentities(): Promise<string> {
    return RCTAEPCore.getSdkIdentities();
  },

   /**
   * Called by the extension public API to dispatch an event for other extensions or the internal SDK to consume.
   * Any events dispatched by this call will not be processed until after `start` has been called.
   *
   * @param event Required parameter with {@link Event} instance to be dispatched. Should not be nil.
   * @return true if the the event dispatching operation succeeded, otherwise the promise will return an error.
   */
  dispatchEvent(event: Event): Promise<boolean> {
    return RCTAEPCore.dispatchEvent(event);
  },

  /**
   * This method will be used when the provided {@code Event} is used as a trigger and a response event
   * is expected in return.
   * <p>
   *
   * @param event required parameter, {@link Event} instance to be dispatched, used as a trigger
   * @param timeoutMS the timeout specified in milliseconds
   * @return Promise a promise that resolves with {@link Event}
   *
   */
  dispatchEventWithResponseCallback(event: Event, timeoutMS: number): Promise<Event> {
    return RCTAEPCore.dispatchEventWithResponseCallback(event, timeoutMS) as Promise<Event>;
  },

  /**
   * This method sends a generic Analytics action tracking hit with context data.
   *
   *  Actions represent events that occur in your application that you want to measure; the corresponding metrics will
   *  be incremented each time the event occurs. For example, you may want to track when an user click on the login
   *  button or a certain article was viewed.
   *
   * @param  {String?} action containing the name of the action to track
   * @param  {Record<string, string>} contextData containing context data to attach on this hit
   */
  trackAction(action?: string, contextData?: Record<string, string>) {
    RCTAEPCore.trackAction(action, contextData);
  },

  /**
   * This method sends a generic Analytics state tracking hit with context data.
   *
   *  States represent different screens or views of you application. When the user navigates between application pages,
   *  a new track call should be sent with current state name. Tracking state name is typically called from a
   *  Component in the componentDidMount function.
   *
   * @param  {String?} state containing the name of the state to track
   * @param  {Record<string, string>} contextData containing context data to attach on this hit
   */
  trackState(state?: string, contextData?: Record<string, string>) {
    RCTAEPCore.trackState(state, contextData);
  },

  /**
   * Submits a generic event containing the provided IDFA with event type `generic.identity`.
   *
   * When using the Adobe Identity extension, the following applies:
   *   - If the IDFA was set in the SDK, the IDFA will be sent in lifecycle. It can also be accessed in Signals (Postbacks).
   *   - This ID is preserved between app upgrades, is saved and restored during the standard application backup process,
   *     and is removed at uninstall.
   *   - If the Mobile SDK is configured with `identity.adidEnabled` set to `false`, then the advertising identifier
   *     is not set or stored.
   *
   * @param {String?} advertisingIdentifier the advertising identifier string.
   */
  setAdvertisingIdentifier(advertisingIdentifier?: string) {
    RCTAEPCore.setAdvertisingIdentifier(advertisingIdentifier);
  },

  /**
   * Submits a generic event containing the provided push token with event type `generic.identity`.
   *
   * When using the Adobe Identity extension, the following applies:
   *   - If the current SDK privacy status is \ref PrivacyStatusOptOut, then the push identifier is not set.
   *
   * @param {String?} pushIdentifier the device token for push notifications
   */
  setPushIdentifier(pushIdentifier?: string) {
    RCTAEPCore.setPushIdentifier(pushIdentifier);
  },

  /**
   * Collect PII data. Although using this call enables collection of PII data, the SDK does not
   * automatically send the data to any Adobe endpoint.
   * @param  {Record<string, string>} data the dictionary containing the PII data to be collected
   */
  collectPii(data: Record<string, string>) {
    RCTAEPCore.collectPii(data);
  },

  /**
   * Sets the resource Id for small icon.
   * @param resourceID the resource Id of the icon
   */
  setSmallIconResourceID(resourceID: number) {
    RCTAEPCore.setSmallIconResourceID(resourceID);
  },

  /**
   * Sets the resource Id for large icon.
   * @param resourceID the resource Id of the icon
   */
  setLargeIconResourceID(resourceID: number) {
    RCTAEPCore.setLargeIconResourceID(resourceID);
  },

  /**
   * iOS Only
   * @brief set the app group used to sharing user defaults and files among containing app and extension apps
   * @note This *must* be called in AppDidFinishLaunching and before any other interactions with the Adobe Mobile library have happened.
   * Only the first call to this function will have any effect.
   * @platform ios
   */
  setAppGroup(appGroup?: string) {
    RCTAEPCore.setAppGroup(appGroup);
  },

  /**
   *
   * @brief This method requests that each extension resets the identities it owns. Each extension responds to this request uniquely.
   *
   */
  resetIdentities() {
    RCTAEPCore.resetIdentities();
  },

  /**
   * Collects message data for scenarios where the app is launched as a result of a notification tap.
   * No event is dispatched if the data is empty.
   * @param {Record<string, any>} messageInfo the data relevant to the expected use case
   */
  collectMessageInfo(messageInfo: Record<string, any>) {
    RCTAEPCore.collectMessageInfo(messageInfo);
  },

  /**
   * Collects launch data for scenarios where the app is launched as a result of a push message or
   * deep link click-through. No event is dispatched if the data is empty.
   * @note Android collects launch info automatically from the Activity, so this is a no-op there.
   * @param {Record<string, any>} userInfo the data relevant to the expected use case
   * @platform ios
   */
  collectLaunchInfo(userInfo: Record<string, any>) {
    RCTAEPCore.collectLaunchInfo(userInfo);
  },

  /**
   * Configures the SDK with a JSON configuration file at the given path.
   * @param {string} filePath absolute path of the configuration file
   */
  configureWithFileInPath(filePath: string) {
    RCTAEPCore.configureWithFileInPath(filePath);
  },

  /**
   * Configures the SDK with a JSON configuration file bundled with the app.
   * On Android the file is read from the assets folder; on iOS from the main bundle.
   * @param {string} fileName name of the configuration file
   */
  configureWithFileInAssets(fileName: string) {
    RCTAEPCore.configureWithFileInAssets(fileName);
  },

  /**
   * Syncs the supplied profile attributes to the Adobe Experience Platform profile.
   * No event is dispatched if no attributes are set.
   * @param {ProfileAttributes} attributes the attributes to sync, e.g. { timeZone: 'America/New_York' }
   */
  updateProfileAttributes(attributes: ProfileAttributes) {
    RCTAEPCore.updateProfileAttributes(attributes);
  },

  /**
   * Registers a listener that is called for every event dispatched with the given type and source.
   * Call `remove()` on the returned subscription to stop receiving events.
   * @param {string} eventType the event type to listen for, e.g. "com.adobe.eventType.configuration"
   * @param {string} eventSource the event source to listen for, e.g. "com.adobe.eventSource.responseContent"
   * @param {function} callback called with each matching event
   * @return {EmitterSubscription} the subscription used to stop listening
   */
  registerEventListener(
    eventType: string,
    eventSource: string,
    callback: (event: Event) => void
  ): EmitterSubscription {
    RCTAEPCore.registerEventListener(eventType, eventSource);
    return DeviceEventEmitter.addListener('AEPCoreEvent', (event: Event) => {
      if (event?.eventType === eventType && event?.eventSource === eventSource) {
        callback(event);
      }
    });
  }
};

export default MobileCore;
