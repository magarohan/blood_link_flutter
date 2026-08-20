# Walkthrough - Enhanced Firestore JSON Logging

I have implemented a structured JSON logging system within `FirestoreService`. This allows you to see the exact data sent to and received from Firestore in a human-readable format.

## Changes Made

### Firestore Service Enhancements
I modified [firestore_service.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/core/service/firestore_service.dart) to include:

1.  **JSON Helper Methods**:
    - `_logJson`: A utility that pretty-prints Map data to the console.
    - `_sanitizeForJson`: A recursive helper that converts non-serializable Firestore types (like `Timestamp` and `DocumentReference`) into strings so they can be logged.

2.  **Instrumentation**:
    - Wrapped all `get`, `set`, and `snapshots` operations for Users, Blood Inventory, Blood Banks, and Requests.
    - Added count logging for collection-wide fetches.

## How to use

Simply run your app in **Debug Mode**. When a Firestore operation occurs, you will see a structured block in your console:

```text
--- [Firestore JSON: Get User (uid123)] ---
{
  "uid": "uid123",
  "email": "user@example.com",
  "displayName": "John Doe",
  "createdAt": "2026-08-12T14:20:00.000Z"
}
-----------------------------
```

> [!TIP]
> This logging is automatically disabled in Profile or Release modes because it is wrapped in a `kDebugMode` check.

## Verification Results
- **Syntax Check**: `analyze_file` returned no errors.
- **Type Safety**: The `_sanitizeForJson` method ensures that complex Firestore types won't cause the logger to crash.
