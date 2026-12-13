# Technical Architecture --- Caretendy

## 1. Architecture overview

Caretendy uses a client-server architecture:

``` text
Flutter Android
        |
        | HTTPS + JSON REST API
        v
ASP.NET Core Web API (.NET 10)
        |
        | Entity Framework Core
        v
PostgreSQL (managed cloud database)
```

The backend is the source of truth. The mobile app stores session
credentials securely and may cache non-sensitive presentation data, but
MVP does not provide offline-first editing or background
synchronization.

## 2. Technology baseline

### Mobile

-   Flutter stable channel
-   Dart
-   Provider for state management
-   `http` or an approved HTTP client abstraction
-   `flutter_secure_storage` for tokens
-   `intl` for formatting
-   `go_router` may be used for navigation if adopted consistently
-   `flutter_test` and integration testing

Do not add packages without checking maintenance status, license,
platform support, and necessity.

### Backend

-   ASP.NET Core Web API, .NET 10
-   C#
-   Entity Framework Core 10
-   Npgsql PostgreSQL provider
-   Built-in dependency injection
-   FluentValidation or DataAnnotations (choose one consistent
    validation approach)
-   OpenAPI/Swagger in development
-   Structured logging
-   Health checks

### Infrastructure

-   Managed PostgreSQL
-   HTTPS hosting for API
-   Environment-based configuration and secret management
-   CI pipeline for build and test
-   Automated database backups before production use

Hosting provider is intentionally undecided; choose one only after
comparing cost, region, deployment complexity, and student-project
constraints.

## 3. Backend layering

Recommended layers: - API: controllers/endpoints, middleware,
request/response contracts. - Application: use cases, validators,
interfaces, business rules. - Domain: entities, enums, domain
behavior. - Infrastructure: EF Core, PostgreSQL, repositories if
justified, token services, email provider later.

Avoid unnecessary repository abstractions around every EF Core call. Use
clear application services/use cases and keep business rules out of
controllers.

## 4. Flutter architecture

Use feature-first organization: - `core`: networking, auth session,
routing, theme, errors, shared widgets. - `features/auth` -
`features/dashboard` - `features/assets` - `features/categories` -
`features/schedules` - `features/history` - `features/profile`

Each feature may contain: - `data`: DTOs, API data sources,
repositories. - `domain`: entities and use cases if complexity warrants
them. - `presentation`: pages, widgets, providers/controllers.

Keep API DTOs separate from UI models when mapping complexity justifies
it. Do not put API calls directly inside widget build methods.

## 5. Authentication and security

-   Use HTTPS in every non-local environment.
-   Hash passwords using a vetted password hashing implementation; do
    not invent a custom hash.
-   Use short-lived access tokens.
-   Use rotating refresh tokens; store only token hashes server-side.
-   Store mobile tokens in platform-secure storage.
-   Do not store tokens in SharedPreferences or plain files.
-   Configure JWT issuer, audience, signing key, and expiry through
    secret configuration.
-   Never commit secrets or production connection strings.
-   Rate-limit authentication endpoints.
-   Use generic login failure messages.
-   Validate all input on the server.
-   Enforce resource ownership on every query.
-   Apply CORS only if a browser client is introduced; do not use
    permissive wildcard settings by default.
-   Redact passwords, access tokens, refresh tokens, and sensitive
    request bodies from logs.

For a student MVP, use a well-reviewed authentication implementation. Do
not create a custom authentication protocol.

## 6. Data protection

-   PostgreSQL is authoritative.
-   Backups must be enabled before real user data is stored.
-   Define a retention and deletion policy before public release.
-   Use least-privilege database credentials.
-   Use separate development and production environments.
-   Never use production user data as test fixtures.
-   Keep uploaded files out of the database if attachments are added
    later; use object storage with private access and signed URLs.

## 7. API behavior

-   Version under `/api/v1`.
-   Use DTOs rather than exposing EF entities.
-   Use consistent Problem Details errors.
-   Paginate potentially large lists.
-   Use transactions for schedule completion.
-   Use idempotency protection for operations that may be retried.
-   Keep date-only values distinct from timestamps.

## 8. Date and recurrence strategy

-   Persist due dates and performed dates as date-only values.
-   Persist event timestamps in UTC.
-   Determine "today" using the user's configured time zone. MVP may
    initially use the device's local time zone, but the API contract
    should allow a future account time-zone setting.
-   Monthly recurrence must clamp to the last valid day of the target
    month (e.g., Jan 31 + one month -\> Feb 28/29).
-   Yearly recurrence must define leap-day behavior (Feb 29 -\> Feb 28
    in a non-leap year).
-   Implement recurrence calculation in one tested backend service, not
    separately in Flutter and API.

## 9. Deployment environments

Minimum: - Local development: local API + local PostgreSQL or
development database. - Staging: hosted API + isolated staging
PostgreSQL. - Production/demo: hosted API + production PostgreSQL.

Configuration: - `Development`, `Staging`, `Production` - Connection
strings and signing keys from environment secrets. - Database migrations
run through a controlled deployment step, not blindly on every API
startup in production.

## 10. Observability

-   Structured logs with correlation/trace ID.
-   Health endpoints for liveness and readiness.
-   Capture request duration and status code.
-   Do not log secrets or sensitive personal data.
-   Monitor database connectivity and API errors.

## 11. Architecture decisions

  -----------------------------------------------------------------------
  ID                      Decision                Reason
  ----------------------- ----------------------- -----------------------
  ADR-001                 Flutter for mobile      One codebase for
                                                  Android

  ADR-002                 ASP.NET Core Web API    C# backend aligned with
                                                  project learning goals

  ADR-003                 PostgreSQL for cloud    Multi-user relational
                          persistence             data and managed
                                                  hosting support

  ADR-004                 Account-based cloud     Access the same records
                          model                   across devices

  ADR-005                 No offline sync in MVP  Avoid premature
                                                  conflict-resolution
                                                  complexity

  ADR-006                 Maintenance costs live  Avoid duplicated
                          in logs                 expense records

  ADR-007                 Archive assets by       Preserve maintenance
                          default                 history
  -----------------------------------------------------------------------

## 12. Known limitations

-   Without offline sync, users cannot reliably create or edit records
    while disconnected.
-   Push notifications are not part of the initial baseline; schedule
    reminders can be added after notification permission, delivery, and
    time-zone behavior are defined.
-   File/photo attachments are post-MVP until secure object storage is
    selected.


## 13. Current platform boundary
The active client target is Android. Use Windows for local development and Android SDK tooling for builds and tests. Do not configure Xcode, macOS runners, iOS signing, Codemagic, TestFlight, or App Store Connect in this phase. Keep platform-specific code isolated behind Flutter abstractions where practical, but do not add iOS-specific implementation or validation tasks until the product owner approves an iOS milestone.
