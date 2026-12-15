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

/**
 * Response codes of a Places query, as surfaced by `Places.getNearbyPointsOfInterest`.
 * When a query fails the promise is rejected with `error.code` set to the string form of one of these values
 * (for example `"3"`) and `error.message` set to the native name (Android: `PlacesRequestError` name,
 * iOS: `PlacesQueryResponseCode` name).
 */
enum PlacesQueryResponseCode {
  OK = 0,
  CONNECTIVITY_ERROR = 1,
  SERVER_RESPONSE_ERROR = 2,
  INVALID_LATLONG_ERROR = 3,
  CONFIGURATION_ERROR = 4,
  QUERY_SERVICE_UNAVAILABLE = 5,
  PRIVACY_OPTED_OUT = 6,
  UNKNOWN_ERROR = 7
}

export default PlacesQueryResponseCode;
