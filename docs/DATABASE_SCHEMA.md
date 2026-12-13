# Database Schema --- Caretendy

## 1. Database choice

Primary database: PostgreSQL. Use Entity Framework Core with Npgsql
provider. SQLite is not the production database for this cloud
multi-user application.

## 2. Conventions

-   Primary keys: UUID (`Guid` in C#).
-   Timestamps: UTC (`timestamp with time zone` / `timestamptz`).
-   Date-only business values such as due dates and performed dates:
    PostgreSQL `date`.
-   Monetary values: `numeric(12,2)` plus ISO 4217 currency code.
-   Names and emails are trimmed; email is normalized to lowercase for
    uniqueness.
-   Use `created_at`, `updated_at` on mutable records.
-   Use optimistic concurrency where useful (e.g., `row_version` or
    updated timestamp).
-   All user-owned entities include `user_id`.
-   Use database constraints as well as API validation.

## 3. Entities

### 3.1 users

  Column             Type           Rules
  ------------------ -------------- -----------------------------
  id                 uuid           PK
  display_name       varchar(100)   required
  email              varchar(320)   required; normalized unique
  password_hash      text           required
  default_currency   char(3)        required; default `IDR`
  created_at         timestamptz    required
  updated_at         timestamptz    required
  is_active          boolean        required; default true

Do not store plaintext passwords. Consider email verification fields in
a later auth milestone.

### 3.2 refresh_tokens

  Column                 Type           Rules
  ---------------------- -------------- -------------------------
  id                     uuid           PK
  user_id                uuid           FK users
  token_hash             text           required; unique
  expires_at             timestamptz    required
  created_at             timestamptz    required
  revoked_at             timestamptz    nullable
  replaced_by_token_id   uuid           nullable self-reference
  device_label           varchar(120)   nullable

Store only a hash of refresh tokens. Rotate refresh tokens and revoke
the old token when used.

### 3.3 categories

  Column       Type          Rules
  ------------ ------------- -----------------
  id           uuid          PK
  name         varchar(80)   required
  slug         varchar(80)   required unique
  icon_key     varchar(60)   required
  is_system    boolean       required
  sort_order   integer       required

MVP uses seeded system categories. No user_id is needed until custom
categories are approved.

### 3.4 assets

  Column                 Type            Rules
  ---------------------- --------------- -------------------------
  id                     uuid            PK
  user_id                uuid            FK users, required
  category_id            uuid            FK categories, required
  name                   varchar(120)    required
  description            varchar(1000)   nullable
  brand                  varchar(100)    nullable
  model                  varchar(100)    nullable
  serial_number          varchar(150)    nullable
  purchase_date          date            nullable
  purchase_price         numeric(12,2)   nullable, \>= 0
  warranty_expiry_date   date            nullable
  location_note          varchar(200)    nullable
  currency_code          char(3)         required
  is_archived            boolean         required, default false
  created_at             timestamptz     required
  updated_at             timestamptz     required

Indexes: - `(user_id, is_archived, created_at)` - `(user_id, name)` -
`(user_id, category_id)` - Optional search index later if normal ILIKE
search becomes insufficient.

### 3.5 maintenance_schedules

  -----------------------------------------------------------------------
  Column                  Type                    Rules
  ----------------------- ----------------------- -----------------------
  id                      uuid                    PK

  user_id                 uuid                    FK users, required

  asset_id                uuid                    FK assets, required

  title                   varchar(120)            required

  description             varchar(1000)           nullable

  due_date                date                    required

  recurrence_type         varchar(20)             `none`, `daily`,
                                                  `weekly`, `monthly`,
                                                  `yearly`

  recurrence_interval     integer                 required; \>= 1; 1 for
                                                  one-time

  estimated_cost          numeric(12,2)           nullable, \>= 0

  currency_code           char(3)                 required

  reminder_days_before    integer                 nullable; \>= 0

  is_active               boolean                 required, default true

  completed_at            timestamptz             nullable; primarily
                                                  one-time

  created_at              timestamptz             required

  updated_at              timestamptz             required
  -----------------------------------------------------------------------

Constraints: - `asset_id` must belong to the same `user_id`. - One-time
schedules use recurrence_type `none`. - Recurring schedules use one of
the supported recurrence types. - A completed one-time schedule is
inactive. - Do not allow schedule creation for archived assets unless
product owner approves.

Indexes: - `(user_id, is_active, due_date)` - `(asset_id, due_date)`

### 3.6 maintenance_logs

  Column           Type            Rules
  ---------------- --------------- -----------------------------------
  id               uuid            PK
  user_id          uuid            FK users, required
  asset_id         uuid            FK assets, required
  schedule_id      uuid            nullable FK maintenance_schedules
  title            varchar(120)    required
  description      varchar(1000)   nullable
  performed_date   date            required
  provider_name    varchar(120)    nullable
  cost             numeric(12,2)   nullable, \>= 0
  currency_code    char(3)         required
  notes            varchar(2000)   nullable
  created_at       timestamptz     required
  updated_at       timestamptz     required

Indexes: - `(user_id, performed_date DESC)` -
`(asset_id, performed_date DESC)` - `(schedule_id)`

A log may exist without a schedule. A schedule completion creates a log
with schedule_id set.

## 4. Relationships

-   User 1---many Assets
-   User 1---many MaintenanceSchedules
-   User 1---many MaintenanceLogs
-   Category 1---many Assets
-   Asset 1---many MaintenanceSchedules
-   Asset 1---many MaintenanceLogs
-   MaintenanceSchedule 1---many MaintenanceLogs (history of
    completions)

## 5. Ownership and integrity

Every query for user-owned data must scope by authenticated `user_id`.
Do not trust a user_id supplied by the client. Derive it from validated
claims. For relationships, validate that the referenced asset/schedule
belongs to the same authenticated user. Use composite constraints or
application-level validation to prevent cross-user references.

## 6. Delete and archive policy

-   Archive assets by setting `is_archived = true`.
-   Archived assets retain schedules and logs for history.
-   Permanent asset deletion is destructive and must be confirmed.
-   MVP may cascade delete schedules and logs after verifying all rows
    belong to the same owner.
-   Category deletion is not available for seeded categories.

## 7. Seed data

Seed the following system categories: `electronics`, `home-appliances`,
`vehicles`, `furniture`, `tools-equipment`, `personal-items`,
`sports-outdoor`, `musical-instruments`, `other`.

Seed process must be repeatable and idempotent.

## 8. Migration rules

-   Use EF Core migrations.
-   Never edit an already-applied production migration; create a new
    migration.
-   Review generated SQL for destructive changes.
-   Back up production data before risky migrations.
-   Keep development seed data separate from production user data.

## 9. Data examples

Example schedule: - title: "Clean air conditioner filter" - due_date:
`2027-01-15` - recurrence_type: `monthly` - recurrence_interval: `3` -
estimated_cost: `0.00` - currency_code: `IDR`

Example log: - title: "Air conditioner filter cleaning" -
performed_date: `2027-01-15` - cost: `75000.00` - currency_code: `IDR`
