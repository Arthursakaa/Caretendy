# API Specification --- Caretendy

## 1. General

-   Base path: `/api/v1`
-   Format: JSON
-   Authentication: Bearer access token for protected endpoints
-   Dates: ISO 8601 date (`YYYY-MM-DD`) for date-only values; UTC ISO
    8601 timestamps for instants
-   IDs: UUID strings
-   Pagination: `page` (1-based), `pageSize` (default 20, max 100)
-   API must return consistent error objects.

## 2. Standard response shapes

Success list:

``` json
{
  "items": [],
  "page": 1,
  "pageSize": 20,
  "totalCount": 0
}
```

Error:

``` json
{
  "type": "validation_error",
  "title": "One or more validation errors occurred.",
  "status": 400,
  "traceId": "correlation-id",
  "errors": {
    "name": ["Name is required."]
  }
}
```

Use RFC 7807 Problem Details semantics where practical. Never expose
stack traces, SQL, secrets, or internal exception messages.

## 3. Authentication endpoints

  Method   Path               Auth                Purpose
  -------- ------------------ ------------------- ------------------------
  POST     `/auth/register`   No                  Create account
  POST     `/auth/login`      No                  Authenticate
  POST     `/auth/refresh`    Refresh token       Rotate session
  POST     `/auth/logout`     Yes/refresh token   Revoke current session
  GET      `/auth/me`         Yes                 Current user profile

Register request:

``` json
{
  "displayName": "Alya",
  "email": "alya@example.com",
  "password": "Example-password-123"
}
```

Login request:

``` json
{
  "email": "alya@example.com",
  "password": "Example-password-123"
}
```

Auth response includes user profile, access token, access-token expiry,
and refresh token. Refresh-token transport/storage must be reviewed for
mobile security; use platform-secure storage in Flutter and never log
token values.

## 4. Categories

  Method   Path            Auth   Purpose
  -------- --------------- ------ ------------------------
  GET      `/categories`   Yes    List system categories

MVP does not expose category create/update/delete endpoints.

## 5. Assets

  Method   Path                          Purpose
  -------- ----------------------------- ---------------------------------------
  GET      `/assets`                     List/search assets
  POST     `/assets`                     Create asset
  GET      `/assets/{assetId}`           Asset detail
  PUT      `/assets/{assetId}`           Replace/update asset
  PATCH    `/assets/{assetId}/archive`   Archive asset
  DELETE   `/assets/{assetId}`           Permanently delete after confirmation

List query: - `search` - `categoryId` - `includeArchived` (default
false) - `page` - `pageSize`

Create request:

``` json
{
  "categoryId": "00000000-0000-0000-0000-000000000000",
  "name": "Laptop",
  "description": "Personal laptop",
  "brand": "Example",
  "model": "Model X",
  "serialNumber": null,
  "purchaseDate": "2026-10-10",
  "purchasePrice": 12500000,
  "warrantyExpiryDate": "2028-10-10",
  "locationNote": "Study desk",
  "currencyCode": "IDR"
}
```

The server derives user ownership from the access token. Do not accept
`userId` in create/update payloads.

## 6. Maintenance schedules

  Method   Path                                   Purpose
  -------- -------------------------------------- -------------------------
  GET      `/schedules`                           List schedules
  POST     `/schedules`                           Create schedule
  GET      `/schedules/{scheduleId}`              Schedule detail
  PUT      `/schedules/{scheduleId}`              Update schedule
  PATCH    `/schedules/{scheduleId}/deactivate`   Deactivate
  POST     `/schedules/{scheduleId}/complete`     Complete and create log

List query: - `status`: `upcoming`, `due`, `overdue`, `inactive`, or
`all` - `assetId` - `fromDate` - `toDate` - `page` - `pageSize`

Create request:

``` json
{
  "assetId": "00000000-0000-0000-0000-000000000000",
  "title": "Clean cooling system",
  "description": "Clean vents and check fan",
  "dueDate": "2027-01-15",
  "recurrenceType": "monthly",
  "recurrenceInterval": 3,
  "estimatedCost": 150000,
  "currencyCode": "IDR",
  "reminderDaysBefore": 3
}
```

Completion request:

``` json
{
  "performedDate": "2027-01-15",
  "cost": 125000,
  "currencyCode": "IDR",
  "providerName": "Service Center",
  "notes": "Completed successfully",
  "description": "Cleaned vents and fan"
}
```

Completion endpoint behavior: - Must run in a database transaction. -
Verify ownership and schedule eligibility. - Create exactly one log for
the completion request. - For recurring schedules, calculate next due
date from prior due date plus recurrence interval. - For one-time
schedules, mark complete and inactive. - Consider an idempotency key to
prevent duplicate logs if the client retries after a timeout. - Return
both the created log and updated schedule.

## 7. Maintenance logs

  Method   Path                          Purpose
  -------- ----------------------------- -------------------
  GET      `/maintenance-logs`           List logs
  POST     `/maintenance-logs`           Create manual log
  GET      `/maintenance-logs/{logId}`   Log detail
  PUT      `/maintenance-logs/{logId}`   Update log
  DELETE   `/maintenance-logs/{logId}`   Delete log

List query: - `assetId` - `fromDate` - `toDate` - `page` - `pageSize`

Manual log creation must allow `scheduleId` to be omitted.

## 8. Dashboard and summaries

  Method   Path                    Purpose
  -------- ----------------------- -----------------------------------
  GET      `/dashboard/summary`    Counts and current-month spending
  GET      `/dashboard/upcoming`   Next due schedules

Dashboard summary response example:

``` json
{
  "activeAssetCount": 8,
  "overdueScheduleCount": 1,
  "dueTodayCount": 2,
  "upcomingScheduleCount": 4,
  "currentMonthMaintenanceCost": 350000,
  "currencyCode": "IDR"
}
```

## 9. Health endpoints

  Method   Path              Purpose
  -------- ----------------- -----------------------------------------
  GET      `/health/live`    Process liveness
  GET      `/health/ready`   Readiness including database dependency

Health endpoints must not disclose connection strings or sensitive
infrastructure details.

## 10. Authorization rules

-   All endpoints except register, login, and refresh require valid
    authentication.
-   Every user-owned resource lookup includes current user ID.
-   Return 404 for resources that do not exist or do not belong to the
    current user.
-   Never rely only on client-side hiding.
-   Validate category, asset, schedule, and log relationships on the
    server.

## 11. Versioning and compatibility

-   Keep `/api/v1` stable during MVP.
-   Avoid breaking field renames after mobile implementation begins.
-   Document contract changes and update Flutter models and tests in the
    same milestone.
-   Generate and publish OpenAPI/Swagger in development; restrict or
    protect production documentation as appropriate.
