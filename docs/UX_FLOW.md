# UX Flow --- Caretendy

## 1. Information architecture

Unauthenticated: - Splash / app initialization - Welcome - Sign in -
Register - Forgot password (P1)

Authenticated: - Home dashboard - Assets - Asset list - Add asset -
Asset detail - Edit asset - Asset maintenance schedules - Asset
maintenance history - Schedule - Schedule list - Schedule detail -
Create/edit schedule - Complete schedule - History - Maintenance log
list - Log detail - Create/edit log - Profile - Account details - Theme
preference - Default currency - Sign out

## 2. Primary user journey

1.  User opens Caretendy.
2.  App checks for a valid stored session.
3.  If signed out, show welcome/sign-in.
4.  User registers or signs in.
5.  Dashboard loads from API.
6.  User selects "Add asset".
7.  User enters required asset name and category; optional details can
    be added.
8.  Asset is saved to the cloud.
9.  User opens the asset and adds a maintenance schedule.
10. Schedule appears in the Schedule tab and dashboard.
11. When maintenance is performed, user opens the schedule and chooses
    Complete.
12. User confirms performed date, cost, provider, and notes.
13. Backend creates a linked maintenance log and updates the schedule in
    one transaction.
14. User can review the log in History and see the next due date for
    recurring schedules.

## 3. Authentication flow

### Register

-   Fields: name, email, password, confirm password.
-   Validate required fields and email format on client.
-   Server remains authoritative for validation and uniqueness.
-   Show actionable errors without exposing internal exception details.
-   On success, establish authenticated session and route to dashboard.

### Sign in

-   Fields: email and password.
-   Provide password visibility toggle.
-   On invalid credentials, show a generic error.
-   On success, save tokens using platform-secure storage and load
    dashboard.

### Session refresh

-   Attach access token to protected requests.
-   If API returns 401 due to expired access token, attempt one refresh.
-   Retry the original request once after successful refresh.
-   If refresh fails, clear local credentials and return to sign-in.
-   Prevent concurrent requests from triggering multiple refresh
    operations.

## 4. Dashboard layout

Recommended order: 1. Greeting and profile shortcut. 2. Compact asset
count summary. 3. Maintenance attention summary: overdue, due today,
upcoming. 4. Next maintenance list. 5. Current-month spending summary.
6. Quick action: Add asset.

Do not overload dashboard with charts in MVP.

## 5. Asset flow

### Asset list

-   Search by name, brand, or model.
-   Default filter: active assets.
-   Show asset name, category, and next due item if available.
-   Provide empty state with "Add your first asset".

### Add/edit asset

Required: - Name - Category

Optional: - Brand - Model - Serial number - Purchase date - Purchase
price - Warranty expiry - Description - Location/notes

### Asset detail

Sections: - Asset identity and metadata - Next maintenance - Active
schedules - Recent maintenance history - Total recorded maintenance
spending

Archive is preferred over delete. Permanent delete requires explicit
confirmation.

## 6. Schedule flow

-   Schedule list supports tabs/filters: All, Upcoming, Due, Overdue,
    Inactive.
-   Schedule card shows title, asset, due date, and status.
-   Schedule detail shows recurrence and history context.
-   Complete action opens a form for performed date, actual cost,
    provider, and notes.
-   Completion confirmation explains that a maintenance record will be
    created.
-   On success, update schedule and history views.

## 7. History flow

-   Default sort: performed date descending.
-   Each row shows title, asset, date, and cost if provided.
-   Filters: date range and asset (P1 if schedule allows).
-   Log detail shows description, provider, cost, notes, and linked
    schedule where applicable.

## 8. Profile and settings

MVP settings: - Display name - Email (read-only unless account update is
implemented) - Theme: System / Light / Dark - Default currency
(initially IDR) - Sign out

Do not implement account deletion UI until a complete deletion and
retention policy is supported.

## 9. Error and edge cases

-   No internet: show connection message and retry; do not imply changes
    were saved.
-   Expired session: attempt refresh once, then sign out if refresh
    fails.
-   Duplicate email: show a clear registration message.
-   Asset not found or not owned: show not found; do not reveal another
    user's resource.
-   Schedule already completed or inactive: disable completion and
    explain why.
-   Validation failure: show field-level messages.
-   Empty dashboard: guide user to add the first asset.

## 10. UX acceptance checklist

-   [ ] User can reach core features within the five-tab navigation.
-   [ ] Primary actions have clear labels.
-   [ ] Every list has loading, empty, error, and populated states.
-   [ ] Destructive actions require confirmation.
-   [ ] No successful state is shown before API success.
-   [ ] Schedule completion clearly explains log creation.


## 7. Interaction and state requirements
Each flow must specify entry point, primary action, secondary actions, validation, loading, success, empty, error, cancellation, and destructive confirmation behavior. Every tap target must produce an expected result and accessible feedback. Keep Android back behavior predictable. Use subtle transitions only when they clarify navigation or state changes.

## 8. Android scope
All flows in this release are designed and verified for Android phones. iOS-specific navigation, permission, and release flows are deferred.
