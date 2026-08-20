# Walkthrough - Fixed Admin Login Navigation

I have fixed the issue where admin logins were incorrectly redirecting to the donor home screen. The root cause was a combination of missing session management for administrators and a race condition during the initial authentication check.

## Changes Made

### 1. Admin Session Management
Updated the `Repository` to treat the administrator as a first-class user type with persistent sessions:
- [repository.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/repository/repository.dart): `loginAdmin` now saves an `adminToken` to `SharedPreferences`.
- [repository.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/repository/repository.dart): `getStoredSession` now retrieves the `adminToken`.

### 2. Prioritized Authentication Check
Modified the BLoC logic to ensure that an active admin session is prioritized and that stale states are cleared:
- [main_bloc.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/bloc/auth/main_bloc.dart): `_onAuthCheckRequested` now checks for `adminToken` first. It also explicitly clears the `userType` if no valid session is found, preventing accidental redirects to the wrong screen based on previous states.

### 3. UI Improvements
Updated the `LoginScreen` to better reflect the available roles:
- [login.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/presentation/screens/auth/login.dart): Added "Admin" to the user type selection dropdown.
- [enums.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/core/constants/enums.dart): Added `admin` to the `UserType` enum.

## Verification Results

### Automated Tests
- N/A (Manual verification of navigation flow is recommended).

### Manual Verification Path
1.  **Admin Login**: Enter `admin` / `admin` on the login screen. You should be redirected to the **Admin Panel**.
2.  **Persistence**: Close and reopen the app after an admin login. You should land directly back in the **Admin Panel**.
3.  **Logout**: Log out from the Admin Panel. You should be returned to the Login Screen.
4.  **Donor Login**: Log in with donor credentials. You should be redirected to the **Donor Home** (matching requests list).

> [!TIP]
> The admin credentials remain hardcoded as `admin`/`admin`. If you want to move these to a more secure configuration or Firebase Auth in the future, the `Repository` is now structured to support a `adminToken` seamlessly.
