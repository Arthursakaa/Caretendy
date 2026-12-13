# Project Brief --- Caretendy

## 1. Overview

Caretendy is a Android personal asset-care application. It gives
users one organized place to record what they own, remember when items
need attention, and preserve a history of maintenance and related
spending.

**Tagline:** Keep What Matters in Good Shape.

## 2. Problem

People own many different types of belongings: electronics, vehicles,
appliances, furniture, tools, musical instruments, and more. Their
purchase details, warranties, maintenance dates, service notes, and
costs are often scattered across receipts, messages, calendars, and
memory.

This creates several problems: - Maintenance is forgotten until an item
breaks. - Users cannot easily recall when an item was last serviced. -
Spending on maintenance is difficult to review. - Information about
belongings is fragmented. - Users have no consistent system that works
across different asset types.

## 3. Product vision

Make caring for personal belongings simple, organized, and easier to
maintain over time.

Caretendy should feel like a calm personal companion, not an enterprise
asset-management console.

## 4. Target users

Primary: - Individuals who own multiple valuable or frequently
maintained items. - Students, renters, homeowners, hobbyists, and
vehicle owners. - People who want reminders and maintenance history
without complex administration.

Secondary: - Users who want to understand how much they spend
maintaining their belongings.

## 5. Product principles

1.  Universal: support different asset types without requiring a
    separate workflow for every type.
2.  Simple: common actions should take only a few steps.
3.  Useful history: maintenance records should remain easy to find.
4.  Preventive mindset: encourage timely care, not just repair after
    failure.
5.  Private by default: one account must never access another account's
    data.
6.  Calm visual language: avoid clutter, excessive color, and dashboard
    overload.

## 6. Goals and success indicators

MVP goals: - A new user can create an account and add their first
asset. - A user can schedule maintenance and see its due status. - A
user can complete a maintenance task and retain a history record. - A
user can review maintenance costs over a selected period. - The same
account can sign in on supported Android devices and see
server-stored data.

Suggested early product metrics: - Registration completion rate. -
Percentage of registered users who create at least one asset. -
Percentage of assets with at least one maintenance schedule. - Schedule
completion rate. - Weekly active users. - API error rate and median
response time.

Do not add analytics or third-party tracking without a privacy review
and explicit product decision.

## 7. Scope

### In scope for MVP

-   Account registration and authentication.
-   Dashboard.
-   Asset management.
-   System categories.
-   One-time and recurring schedules.
-   Maintenance logs.
-   Schedule completion workflow.
-   Basic expense summaries.
-   Light and dark themes.
-   Loading, empty, error, and offline/network-failure states.

### Out of scope for MVP

-   Multi-user sharing, family accounts, and teams.
-   Role-based organization administration.
-   AI recommendations or AI-generated schedules.
-   OCR, receipt scanning, and barcode/QR scanning.
-   Marketplace, technician booking, and service-provider integrations.
-   Depreciation, resale valuation, and insurance claims.
-   Full offline-first data entry and synchronization.
-   Web dashboard.
-   Push notifications unless approved as a separate implementation
    decision.

## 8. Product constraints and assumptions

-   Internet is required for account and cloud data operations.
-   Each account owns its own assets, schedules, and logs.
-   The backend is authoritative for persisted data and schedule
    calculations.
-   Store timestamps in UTC; display dates and times using the user's
    device locale/time zone.
-   Default locale: Indonesian (`id-ID`) and default currency: IDR, but
    design money fields so currency can be configured later.
-   The MVP should not assume every asset has a serial number, purchase
    date, warranty, or image.
-   Categories are broad labels; custom categories may be considered
    after MVP.

## 9. Risks

  -----------------------------------------------------------------------
  Risk                                Mitigation
  ----------------------------------- -----------------------------------
  Scope grows too quickly             Enforce MVP boundaries and
                                      milestone approvals

  Cross-user data exposure            Enforce ownership checks in every
                                      user-scoped query and test
                                      isolation

  Confusing recurrence behavior       Define recurrence rules and edge
                                      cases before coding

  Cloud hosting cost or complexity    Keep deployment provider-neutral
                                      and begin with one API service and
                                      managed PostgreSQL

  Time-zone bugs                      Store UTC timestamps and test
                                      date-only versus timestamp behavior

  AI-generated inconsistent code      Require small tasks, tests, and
                                      review at every milestone
  -----------------------------------------------------------------------

## 10. Definition of MVP success

MVP is ready for a controlled demo when a user can register, sign in,
create and manage assets, schedule maintenance, complete scheduled work,
view its history, and see spending summaries on Android, with
data persisted in PostgreSQL and protected by account ownership checks.


## 8. Current platform scope
The current portfolio build targets Android only. The developer works on Windows and validates the app with Android Emulator and physical Android devices. iOS build, signing, TestFlight, and App Store work are deferred and require a separately approved future phase.
