# Testing Strategy --- Caretendy

## 1. Quality goals

-   Correctness of asset and maintenance workflows.
-   Strong user-data isolation.
-   Reliable authentication and session handling.
-   Accurate recurrence and date calculations.
-   Consistent behavior on Android.
-   Accessible, understandable UI states.

## 2. Backend testing

### Unit tests

Test: - Recurrence calculation for daily, weekly, monthly, and yearly
intervals. - Month-end behavior (Jan 31 + one month). - Leap-year
behavior (Feb 29 + one year). - Schedule status calculation. -
Validation rules. - Cost and currency aggregation. - Token rotation
rules.

### Integration tests

Test against a disposable PostgreSQL test database: - Register and
login. - Duplicate normalized email rejection. - Refresh-token rotation
and revocation. - Asset CRUD. - Category lookup. - Schedule CRUD. -
Schedule completion transaction. - Maintenance log CRUD. - Dashboard
totals. - Cross-user access denial.

Do not rely only on EF Core InMemory for relational behavior. Prefer
PostgreSQL integration tests for constraints and transaction behavior.

## 3. Flutter testing

### Unit tests

-   DTO parsing and serialization.
-   Repository mapping.
-   Form validators.
-   Date and currency formatting.
-   Auth/session state transitions.
-   Provider/controller behavior.

### Widget tests

-   Login and registration validation.
-   Asset list empty/loading/error/populated states.
-   Asset form validation.
-   Schedule status display.
-   Completion form.
-   Theme rendering.
-   Accessibility labels on key controls.

### Integration tests

Main journey: 1. Register/sign in. 2. Create an asset. 3. Create a
recurring schedule. 4. Complete schedule. 5. Verify history and next due
date. 6. Sign out and sign in again. 7. Verify data persists.

## 4. Security test cases

-   User A cannot GET, PUT, PATCH, or DELETE User B's asset.
-   User A cannot attach User B's asset ID to a schedule.
-   User A cannot complete User B's schedule.
-   Expired access token is rejected.
-   Revoked refresh token cannot be reused.
-   Password and tokens do not appear in logs.
-   Invalid payloads return safe validation errors.
-   Rate limits apply to authentication endpoints.

## 5. Recurrence test matrix

  -----------------------------------------------------------------------
  Scenario                            Expected
  ----------------------------------- -----------------------------------
  Weekly interval 1                   Add 7 calendar days

  Monthly from Jan 31                 Clamp to last valid day in February

  Monthly interval 3                  Add three calendar months

  Yearly from Feb 29 to non-leap year Use defined Feb 28 policy

  One-time completion                 Schedule becomes completed/inactive

  Recurring completion                Next due date advances from prior
                                      due date

  Completion request retried          No duplicate log when idempotency
                                      key is reused
  -----------------------------------------------------------------------

## 6. Manual QA matrix

Test at minimum:
- Compact Android phone viewport.
- Large Android phone viewport.
- Light theme and dark theme.
- Large system text and display scaling.
- Slow or unavailable network.
- Expired session.
- Empty account.
- Account with many assets and maintenance logs.
- Android back navigation, keyboard/IME behavior, and system-bar insets.

## 7. Release gates

-   All unit and integration tests pass.
-   No critical or high-severity security issue is open.
-   No cross-user access issue is open.
-   Schedule completion is transaction-safe.
-   App handles API/network failures without crashing.
-   Main journey passes on supported Android emulator/device profiles.
-   Accessibility and contrast review completed.
-   Production secrets are not present in repository.
-   Database backup and restore process tested.


## 8. Android visual and interaction verification
- Verify system bar/edge-to-edge insets, back navigation, keyboard behavior, and permission flows.
- Verify light/dark themes, text scaling, TalkBack semantics, and 48 dp touch targets.
- Exercise pressed/disabled/loading/success/error states; confirm every visible action works.
- Capture consistent screenshots on at least one compact and one larger Android viewport.
- Run a visual anti-slop review using `DESIGN_ASSET_GUIDELINES.md`; record concrete defects and fixes.
- iOS simulator/device testing is out of scope for this release.
