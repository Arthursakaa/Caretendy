# Product Requirements Document --- Caretendy

## 1. Product summary

Caretendy is a cloud-based personal asset maintenance tracker for
Android. The MVP allows an authenticated user to manage personal
assets, plan maintenance, record completed work, and review related
costs.

## 2. User roles

MVP has one role: **Authenticated User**. - A user can access only their
own assets, schedules, logs, and dashboard. - There is no administrator
UI, shared household, or collaborator role in MVP. - System operators
may access infrastructure and operational logs, but must not have
routine access to personal content.

## 3. Functional requirements

Priority labels: P0 = must-have for MVP; P1 = useful if schedule allows;
P2 = post-MVP.

### 3.1 Authentication

-   `AUTH-01` P0: User can register using name, email, and password.
-   `AUTH-02` P0: Email must be unique after normalization.
-   `AUTH-03` P0: User can sign in using email and password.
-   `AUTH-04` P0: User can sign out and revoke the current refresh-token
    session.
-   `AUTH-05` P0: Client can refresh an expired access token using a
    valid refresh token.
-   `AUTH-06` P0: Passwords must be stored as secure password hashes;
    plaintext passwords must never be stored or logged.
-   `AUTH-07` P1: Password reset through verified email.
-   `AUTH-08` P1: Email verification.

### 3.2 Dashboard

-   `DASH-01` P0: Show total active assets.
-   `DASH-02` P0: Show schedules due today, upcoming, and overdue.
-   `DASH-03` P0: Show a short upcoming-maintenance list.
-   `DASH-04` P0: Show maintenance spending for the current month.
-   `DASH-05` P0: Dashboard must support loading, empty, and error
    states.

### 3.3 Asset management

-   `ASSET-01` P0: Create an asset with name and category.
-   `ASSET-02` P0: Optional fields include description, brand, model,
    serial number, purchase date, purchase price, warranty expiry, and
    location/notes.
-   `ASSET-03` P0: View asset list and asset details.
-   `ASSET-04` P0: Edit asset details.
-   `ASSET-05` P0: Archive an asset so it no longer appears in the
    default active list but its history remains.
-   `ASSET-06` P0: Permanently delete an asset only after confirmation;
    deletion behavior must be explicit and consistent for its schedules
    and logs.
-   `ASSET-07` P0: Search assets by name, brand, or model.
-   `ASSET-08` P1: Filter assets by category and status.
-   `ASSET-09` P2: Attach asset photos and documents.

### 3.4 Categories

-   `CAT-01` P0: Provide seeded system categories.
-   `CAT-02` P0: Each asset must have one category in MVP.
-   `CAT-03` P0: Category list is available to all authenticated users.
-   `CAT-04` P1: User-created categories.

Initial system categories: - Electronics - Home Appliances - Vehicles -
Furniture - Tools & Equipment - Personal Items - Sports & Outdoor -
Musical Instruments - Other

Categories must not constrain asset fields; the asset model remains
universal.

### 3.5 Maintenance schedules

-   `SCHED-01` P0: Create a schedule for an asset.
-   `SCHED-02` P0: Support one-time schedules.
-   `SCHED-03` P0: Support recurring schedules.
-   `SCHED-04` P0: Recurrence MVP supports daily, weekly, monthly, and
    yearly intervals with an integer interval value.
-   `SCHED-05` P0: Schedule contains title, optional description, due
    date, recurrence type, interval, and optional estimated cost.
-   `SCHED-06` P0: Show schedule status: upcoming, due, overdue,
    completed, or inactive.
-   `SCHED-07` P0: User can edit or deactivate a schedule.
-   `SCHED-08` P0: Completing a schedule creates a maintenance log and
    advances or deactivates the schedule.
-   `SCHED-09` P1: Support an optional reminder lead time.
-   `SCHED-10` P2: Support advanced recurrence rules such as specific
    weekdays or mileage/hour-meter intervals.

### 3.6 Maintenance logs

-   `LOG-01` P0: User can create a manual maintenance log for an asset.
-   `LOG-02` P0: Log includes title, performed date, optional
    description, provider, cost, and notes.
-   `LOG-03` P0: Logs are listed newest first by default.
-   `LOG-04` P0: User can view, edit, and delete a log.
-   `LOG-05` P0: Completing a schedule creates a linked log.
-   `LOG-06` P0: A log may exist without a schedule.
-   `LOG-07` P1: Attach receipts or photos.

### 3.7 Expense insights

-   `EXP-01` P0: Calculate spending from maintenance logs, not from a
    duplicated expense table.
-   `EXP-02` P0: Show total maintenance spending for the current month.
-   `EXP-03` P0: Show spending for a selected date range.
-   `EXP-04` P1: Group spending by asset and category.
-   `EXP-05` P1: Support multiple currencies only after a currency
    conversion policy is defined.

## 4. Core business rules

### 4.1 Schedule status

Status is derived from schedule state and due date: - `inactive` if the
schedule is deactivated. - `completed` is represented by a completed
one-time schedule; recurring schedules remain active after completion. -
`overdue` if active and due date is before today's date in the user's
relevant time zone. - `due` if active and due date is today. -
`upcoming` if active and due date is after today.

Do not persist a status value that can be derived, unless a future
performance requirement justifies it.

### 4.2 Completing a schedule

The operation must be atomic: 1. Verify schedule belongs to
authenticated user. 2. Verify schedule is active and eligible to
complete. 3. Create a maintenance log using the actual performed date,
entered cost, and notes. 4. Link the log to the schedule. 5. For
one-time schedule: mark it completed/deactivate it and set completion
metadata. 6. For recurring schedule: calculate the next due date from
the previous scheduled due date, not from the current date, unless the
user explicitly selects a reschedule option. 7. Commit the transaction.
8. Return updated schedule and created log.

If a recurring schedule is significantly overdue, do not silently skip
multiple periods. MVP behavior: advance one interval from the previous
due date. The UI may then show it still overdue; user can
edit/reschedule it.

### 4.3 Asset deletion

-   Archive is the recommended default action.
-   Permanent deletion requires a confirmation dialog.
-   MVP permanent deletion cascades to schedules and logs owned by the
    same user through database relationships, with a clear warning in
    UI.
-   Never cascade across another user's data.

### 4.4 Costs

-   Store cost as decimal numeric, never floating-point.
-   Store currency code with each monetary value (default `IDR`).
-   Do not sum values with different currency codes in one total. MVP UI
    should use one account currency setting or show separate totals if
    multi-currency entry is allowed.
-   Recommended MVP simplification: account has one default currency and
    all costs are recorded in that currency.

## 5. Non-functional requirements

-   Security: all private endpoints require authentication.
-   Authorization: enforce user ownership server-side for every
    resource.
-   Reliability: schedule completion is transactional and idempotency
    should be considered.
-   Performance: common list/detail requests should be paginated where
    lists may grow.
-   Accessibility: readable contrast, scalable text, accessible labels,
    and touch targets.
-   Maintainability: feature-based Flutter modules and layered backend.
-   Observability: structured logs, request correlation, and health
    checks.
-   Privacy: collect only data needed for product features.

## 6. Acceptance criteria for the main journey

A user can: 1. Register and sign in. 2. Create an asset called "Laptop".
3. Assign it to Electronics. 4. Create a recurring "Clean cooling
system" schedule due on a chosen date. 5. See that schedule on the
dashboard. 6. Complete the schedule and enter the actual cost. 7. See a
maintenance log linked to the schedule. 8. See the next due date for a
recurring schedule. 9. Sign in from another device and see the same
asset, schedule, and log. 10. Confirm that a different account cannot
retrieve any of those records.

## 7. MVP release criteria

All P0 requirements implemented, automated tests passing, no known
critical/high security issue, privacy and deletion behavior documented,
and Android release builds tested on real devices.


## 10. Platform and portfolio acceptance
- MVP is delivered as an Android application.
- Primary verification uses Android Emulator and at least one physical Android device when available.
- A signed Android release build (APK for direct testing and/or AAB for Play distribution preparation) is produced only after release checks.
- iOS is explicitly deferred and is not an MVP acceptance criterion.
