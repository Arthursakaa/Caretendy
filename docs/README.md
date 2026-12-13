# Caretendy — Project Documentation

**Tagline:** Keep What Matters in Good Shape.  
**Product category:** Personal Asset Management & Maintenance Tracker  
**Current platform:** Android only  
**Development OS:** Windows  
**Architecture:** Flutter Android client + ASP.NET Core Web API (.NET 10) + PostgreSQL  
**Status:** Approved baseline; implementation begins after environment verification.  
**Documentation version:** 1.2 — updated brand palette and Dark Warm Slate theme.

## 1. Project purpose
Caretendy helps people organize the belongings they own and take better care of them. Users can register assets, record maintenance activities, plan recurring or one-time maintenance, track costs, and see what needs attention. Caretendy is a personal asset-care product, not an enterprise facility-management or field-service system.

## 2. Current release decision
The portfolio MVP is **Android-only**. Development, builds, manual testing, and release preparation will be performed from Windows using Flutter and Android tooling. iOS, macOS, Xcode, Codemagic, TestFlight, and App Store distribution are explicitly out of scope for this phase. Keep the Flutter codebase reasonably portable, but do not spend time maintaining or validating iOS during the MVP. A future iOS phase requires a separate approval.

## 3. Technology baseline
- Mobile: Flutter stable + Dart.
- State management: Provider.
- HTTP: `http`.
- Secure token storage: `flutter_secure_storage`.
- Formatting: `intl`.
- Navigation: `go_router` may be adopted after confirming it fits the project.
- Backend: ASP.NET Core Web API, C#, .NET 10.
- ORM: Entity Framework Core 10.
- Database: PostgreSQL using Npgsql.
- API prefix: `/api/v1`.

## 4. Documentation map
| File | Purpose |
|---|---|
| `PROJECT_BRIEF.md` | Product overview, goals, scope, constraints |
| `PRD.md` | Requirements, feature behavior, acceptance criteria |
| `BRAND_GUIDELINES.md` | Brand positioning, voice, visual identity |
| `DESIGN_SYSTEM.md` | Tokens, components, layout, accessibility |
| `DESIGN_ASSET_GUIDELINES.md` | UI asset, icon, illustration, motion, and anti-slop rules |
| `UX_FLOW.md` | Navigation and primary user journeys |
| `DATABASE_SCHEMA.md` | Entities, relationships, constraints |
| `API_SPECIFICATION.md` | REST endpoints and contracts |
| `TECHNICAL_ARCHITECTURE.md` | Flutter, .NET, data, and security architecture |
| `FOLDER_STRUCTURE.md` | Repository and source layout |
| `DEVELOPMENT_ROADMAP.md` | Milestones and exit criteria |
| `TESTING_STRATEGY.md` | Unit, integration, UI, and release tests |
| `ANTIGRAVITY_INSTRUCTIONS.md` | Working agreement for the coding agent |

## 5. MVP feature summary
1. Register, sign in, sign out, and refresh session.
2. View a dashboard with asset counts and maintenance status.
3. Create, view, edit, archive, and delete assets.
4. Browse system categories and assign a category to an asset.
5. Create one-time and recurring maintenance schedules.
6. View upcoming, due, and overdue maintenance.
7. Complete a schedule and create a maintenance log.
8. View, edit, and delete maintenance history.
9. Record maintenance cost and optional notes.
10. View simple expense summaries.

## 6. How to use this package
Read in this order: README, PROJECT_BRIEF, PRD, BRAND_GUIDELINES, DESIGN_SYSTEM, DESIGN_ASSET_GUIDELINES, UX_FLOW, DATABASE_SCHEMA, API_SPECIFICATION, TECHNICAL_ARCHITECTURE, FOLDER_STRUCTURE, DEVELOPMENT_ROADMAP, TESTING_STRATEGY, ANTIGRAVITY_INSTRUCTIONS.

Treat these files as the approved project baseline. If a requirement is ambiguous or documents conflict, report the exact conflict and propose a resolution; do not silently invent behavior.

## 7. Scope control
Do not add subscriptions, AI recommendations, OCR, barcode scanning, shared households, marketplace integrations, complex depreciation, inventory valuation, or offline synchronization to MVP unless the product owner approves a change. iOS development is also deferred.

## 8. Visual identity update — v1.2
The approved core brand colors are Deep Slate `#30364F`, Soft Blue Gray `#ACBAC4`, Warm Sand `#E1D9BC`, and Soft Ivory `#F0F0DB`. The Light Theme uses the warm Slate & Porcelain treatment. The Dark Theme now uses the layered Warm Slate palette documented in `BRAND_GUIDELINES.md` and `DESIGN_SYSTEM.md`. Earlier dark navy tokens are superseded and must not be used for new implementation work.

## 9. Brand-name note
Caretendy is the approved project name for this build. This project decision is not legal trademark clearance. Before public commercial release, independently verify trademarks, app-store naming, and domain availability in intended markets.
