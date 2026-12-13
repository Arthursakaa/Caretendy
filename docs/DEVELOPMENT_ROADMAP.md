# Development Roadmap — Caretendy

## 1. Working method
Build in small, reviewable milestones. Do not generate the entire application in one prompt. For each milestone: read relevant docs; confirm scope and assumptions; list expected files; implement only the approved scope; run formatter, analyzer, build, and tests; summarize changes and known issues; wait for product-owner approval.

## 2. Milestones

### M0 — Environment and repository verification
- Verify Flutter/Dart, .NET 10 SDK, Git, IDE, Android SDK, emulator/device.
- Inspect the existing repository and documentation; do not overwrite existing work.
- Confirm `flutter doctor` has no blocking Android issues.
- Confirm Git status and ignore rules.
**Exit:** environment report accepted; no project scaffolding duplicated.

### M1 — Repository and application foundation
- Create/complete repository layout from `FOLDER_STRUCTURE.md`.
- Create Flutter Android app shell and .NET solution/API skeleton.
- Add formatter/linter, configuration examples, health endpoint, and basic tests.
**Exit:** Flutter app launches on Android; API runs locally and health endpoint responds; initial Git commit exists.

### M2 — Backend foundation and PostgreSQL
- Configure EF Core 10 and compatible Npgsql provider.
- Configure local/development PostgreSQL.
- Create entities, configurations, migrations, and idempotent system-category seed.
- Add health checks and OpenAPI.
**Exit:** migration applies cleanly; categories endpoint works; integration tests use PostgreSQL.

### M3 — Authentication and account isolation
- Register, login, refresh, logout, current-user endpoints.
- Vetted password hashing and rotating refresh-token strategy.
- Enforce ownership-scoped data access.
**Exit:** auth tests pass; two users cannot access each other's data; secrets are not committed.

### M4 — Flutter foundation and Caretendy design system
- Implement the approved four-color brand palette, Light Slate & Porcelain tokens, and layered Dark Warm Slate tokens.
- Build app shell, navigation, reusable controls, feedback states, typography, icon rules, and accessibility foundations.
- Configure Provider, HTTP client, routing if approved, and secure token storage.
- Review real Android screenshots against design docs.
**Exit:** Android app launches with approved identity; theme and navigation work; design QA checklist passes.

### M5 — Authentication UI integration
- Welcome, registration, sign-in, sign-out.
- Token persistence/refresh and validation/error states.
**Exit:** user can register/sign in; session restoration and expiry behavior are tested.

### M6 — Categories and asset management
- Category list; asset create/list/detail/edit/archive/delete; search and basic filters.
**Exit:** CRUD works through API with complete loading/empty/error states and ownership tests.

### M7 — Maintenance schedules
- Schedule CRUD; recurrence service; schedule list/detail.
- Test monthly-end and leap-year behavior.
**Exit:** one-time/recurring schedules and due/upcoming/overdue states work.

### M8 — Maintenance logs and completion transaction
- Manual log CRUD; complete-schedule endpoint; atomic log creation and next-due calculation; idempotency.
**Exit:** completion creates one linked log; recurring and one-time behavior is correct; rollback works.

### M9 — Dashboard and expense summaries
- Dashboard summary/upcoming endpoints; dashboard and history summaries; chart only where it improves understanding.
**Exit:** dashboard reconciles with fixtures; currency and date filters are correct; chart has accessible labels.

### M10 — Quality, Android release, and portfolio preparation
- Full unit/integration/widget test pass.
- Security, dependency/license, accessibility, and anti-slop visual review.
- Test on small/large Android screens and physical device when available.
- Prepare Android release APK/AAB, app icon, screenshots, demo data, and portfolio walkthrough.
- Document deployment, environment variables, and database backup/restore.
**Exit:** no open critical/high defects; Android release build installs; main journeys pass; portfolio evidence is ready.

## 3. Suggested learning cadence
For each feature, learn what user problem it solves, which screen/API/database entities are involved, how validation and authorization work, and how to test success and failure paths. Prefer understanding over speed.

## 4. Platform boundary
Current development OS: Windows. Current target: Android only. iOS/macOS/Xcode/Codemagic/TestFlight/App Store tasks are deferred and must not appear as current milestone work. Revisit only after a separate product-owner decision.

## 5. Change control
Changes to cloud architecture, database, authentication, data ownership, recurrence, design direction, dependencies, or MVP scope require a proposal covering rationale, affected documents, migration/security/testing impact, and explicit product-owner approval.
