# Implementation Plan - Fix Google Sign-In on Web

The app is failing to initialize Google Sign-In on the web platform because the `clientId` is not provided. On the web, `google_sign_in` requires a specific Client ID even if a `serverClientId` is present.

## User Review Required

> [!IMPORTANT]
> You need to ensure you have a **Web Client ID** created in your [Google Cloud Console](https://console.cloud.google.com/apis/credentials).
>
> If `GOOGLE_SERVER_CLIENT_ID` in your `.env` file is already a **Web application** type Client ID, we can use it. If not, please add a new entry to your `.env` file:
> `GOOGLE_WEB_CLIENT_ID='YOUR_WEB_CLIENT_ID_HERE'`

## Proposed Changes

### [Initialization Logic]

#### [MODIFY] [main.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/main.dart)
Update the `GoogleSignIn.instance.initialize` call to pass the `clientId` when running on the web.

```dart
  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? dotenv.get('GOOGLE_WEB_CLIENT_ID') : null,
    serverClientId: dotenv.get('GOOGLE_SERVER_CLIENT_ID'),
  );
```

### [Web Configuration]

#### [MODIFY] [index.html](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/web/index.html)
(Optional but recommended) Add a meta tag as a fallback for the Google Sign-In SDK.

```html
<meta name="google-signin-client_id" content="YOUR_WEB_CLIENT_ID">
```

## Verification Plan

### Manual Verification
1. Update `.env` with the Web Client ID (if different).
2. Run the app on the web: `flutter run -d chrome`.
3. Verify that the "ClientID not set" assertion error no longer appears in the browser console.
