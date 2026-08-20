# Walkthrough - Google Sign-In Web Fix

I have applied the changes to fix the Google Sign-In initialization on the web platform.

## Changes Made

### [Initialization Logic]

#### [lib/main.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/main.dart)
- Updated `GoogleSignIn.instance.initialize` to pass the `clientId` when `kIsWeb` is true.
- It uses the `GOOGLE_SERVER_CLIENT_ID` from your `.env` file as the web client ID.

#### [web/index.html](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/web/index.html)
- Added a `<meta>` tag with the Google Client ID as a fallback for the Google Sign-In SDK.

## Verification

The "ClientID not set" assertion error should now be resolved.

> [!TIP]
> If you still see authentication issues on web, ensure that you have added `http://localhost:<port>` (usually `http://localhost:5000` or the one you are running on) to the **Authorized JavaScript origins** in your [Google Cloud Console Credentials](https://console.cloud.google.com/apis/credentials).
