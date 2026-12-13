# Folder Structure --- Caretendy

## 1. Repository layout

``` text
caretendy/
├── README.md
├── docs/
│   ├── PROJECT_BRIEF.md
│   ├── PRD.md
│   ├── BRAND_GUIDELINES.md
│   ├── DESIGN_SYSTEM.md
│   ├── DESIGN_ASSET_GUIDELINES.md
│   ├── UX_FLOW.md
│   ├── DATABASE_SCHEMA.md
│   ├── API_SPECIFICATION.md
│   ├── TECHNICAL_ARCHITECTURE.md
│   ├── FOLDER_STRUCTURE.md
│   ├── DEVELOPMENT_ROADMAP.md
│   ├── TESTING_STRATEGY.md
│   └── ANTIGRAVITY_INSTRUCTIONS.md
├── mobile/
│   └── caretendy_app/
└── backend/
    └── Caretendy.sln
```

## 2. Flutter structure

``` text
mobile/caretendy_app/
├── android/
├── ios/                 # Flutter-generated scaffold only; not actively developed in this phase
├── assets/
│   ├── fonts/
│   ├── icons/
│   ├── images/
│   ├── illustrations/
│   └── animations/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   └── app_config.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── network/
│   │   ├── storage/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   └── features/
│       ├── auth/
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       ├── dashboard/
│       ├── assets/
│       ├── categories/
│       ├── schedules/
│       ├── history/
│       └── profile/
├── test/
│   ├── core/
│   └── features/
├── integration_test/
└── pubspec.yaml
```

Keep feature subfolders consistent. Add domain/use-case layers only
where they add value; do not create empty boilerplate files.

## 3. .NET backend structure

``` text
backend/
├── Caretendy.sln
├── src/
│   ├── Caretendy.Api/
│   │   ├── Controllers/
│   │   ├── Middleware/
│   │   ├── Extensions/
│   │   ├── Configuration/
│   │   └── Program.cs
│   ├── Caretendy.Application/
│   │   ├── Abstractions/
│   │   ├── Auth/
│   │   ├── Assets/
│   │   ├── Categories/
│   │   ├── Schedules/
│   │   ├── MaintenanceLogs/
│   │   └── Dashboard/
│   ├── Caretendy.Domain/
│   │   ├── Entities/
│   │   ├── Enums/
│   │   └── Common/
│   └── Caretendy.Infrastructure/
│       ├── Persistence/
│       │   ├── Configurations/
│       │   ├── Migrations/
│       │   └── Seed/
│       ├── Authentication/
│       └── Services/
├── tests/
│   ├── Caretendy.UnitTests/
│   └── Caretendy.IntegrationTests/
└── README.md
```

## 4. Naming conventions

Flutter: - Files: `snake_case.dart` - Types: `PascalCase` -
Variables/functions: `camelCase` - Providers/controllers should have
clear feature names.

.NET: - Types: `PascalCase` - Methods/properties: `PascalCase` - Private
fields: `_camelCase` - DTO suffixes: `Request`, `Response`, or `Dto`
consistently. - Entity names singular: `Asset`, `MaintenanceSchedule`.

## 5. Configuration

-   Never hardcode API base URLs in multiple files.
-   Use environment-specific app configuration.
-   Do not commit `.env`, signing keys, database passwords, or
    production secrets.
-   Commit safe examples such as `.env.example` without real values.
-   Keep generated build artifacts out of version control.

## 6. Repository hygiene

Include: - `.gitignore` - root README - formatter/linter configuration -
test projects - environment example files - database migration
instructions

Do not create a monolithic `main.dart`, giant controller, or giant
widget file.


## 7. Design and asset organization
Keep approved reusable visual assets under `mobile/caretendy_app/assets/`: `icons/`, `images/`, `illustrations/`, `animations/`, and `fonts/` only when actually needed. Store a short `ASSET_CREDITS.md` alongside the assets or in the repository root for third-party asset source, license, author, and modification notes. Do not commit unlicensed or untraceable assets. Prefer SVG/vector assets for scalable UI icons; raster images are for photography or artwork. Keep source files where practical and export optimized app-ready assets.

The Flutter `ios/` directory may exist because Flutter scaffolds it, but it is inactive and is not a current development target. Do not configure it during the Android MVP.
