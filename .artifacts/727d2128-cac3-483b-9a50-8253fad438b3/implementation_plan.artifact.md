# Implementation Plan - Enhanced Firestore JSON Logging

The goal is to provide a way to see structured JSON responses for Firestore network requests in the debug console, as Firestore's native logging is in gRPC/Protobuf format.

## User Review Required

> [!IMPORTANT]
> This change will add `print` statements to your console output for every Firestore read operation. While helpful for debugging, it can be noisy. I will wrap these in a `kDebugMode` check to ensure they don't impact production.

## Proposed Changes

### [Firestore Service]

#### [MODIFY] [firestore_service.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/core/service/firestore_service.dart)
- Import `dart:convert` and `package:flutter/foundation.dart`.
- Add a private helper method `_logJson(String label, Map<String, dynamic>? data)` that uses `jsonEncode` to print formatted JSON.
- Integrate this helper into key fetching methods: `getUser`, `streamUser`, `getAllUsers`, `getBlood`, etc.

## Verification Plan

### Manual Verification
- Run the app in debug mode.
- Navigate to a screen that fetches data (e.g., Profile or Blood Bank List).
- Verify that the debug console shows `[Firestore Response] <Collection Name>: { ... JSON DATA ... }`.
