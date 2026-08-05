# Add Blood Bank Feature for Admin

The administrator should be able to add new blood banks to the system. This involves creating a new screen for data entry and updating the admin interface to provide access to this screen.

## User Review Required

> [!IMPORTANT]
> The "Blood Banks" management will be added as a new feature card in the Admin Home screen.
> I will also add a FloatingActionButton to the Blood Bank List screen for quick access to add a new blood bank.

## Proposed Changes

### [Admin Component]

#### [NEW] [add_blood_bank.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/presentation/screens/admin/add_blood_bank.dart)
- Create a new stateful widget with a form to collect blood bank details:
    - Name
    - Address
    - Contact
    - Email
    - Latitude (optional)
    - Longitude (optional)
- Use `FirestoreService.saveBloodBank` to persist the data.

#### [MODIFY] [admin_home.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/presentation/screens/admin/admin_home.dart)
- Update the `AppBar` layout to accommodate a new "Blood Banks" feature card.
- I will change the single `Row` to a `Wrap` or multiple `Row`s to ensure cards are readable.
- Add navigation to `/bloodBankList` from the new feature card (it's already in the bottom nav, but a feature card is more explicit for "management").

#### [MODIFY] [bloodbank_list.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/presentation/screens/inventory/bloodbank_list.dart)
- Add a `FloatingActionButton` that navigates to `/addBloodBank`.
- (Optional) Implement a way to detect if the user is an admin to show/hide this FAB. For now, since it's an admin-requested feature, I'll add it.

#### [MODIFY] [main.dart](file:///home/rohan/Documents/Personal Projects/blood_link/blood_link_flutter/lib/main.dart)
- Register the `/addBloodBank` route.

## Verification Plan

### Manual Verification
- Log in as an Admin.
- Navigate to the "Blood Banks" section.
- Click on the "Add" button (FAB or feature card).
- Fill in the blood bank details and save.
- Verify that the new blood bank appears in the list.
- Verify that the data is correctly saved in Firestore (checked via the list view).
