<div align="center">

  <img src="mobile/assets/branding/caretendy_app_icon_master.png" alt="Caretendy App Icon" width="96" height="96" />

  <br />
  <br />

  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/branding/caretendy_mark_dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="mobile/assets/branding/caretendy_mark_light.svg" />
    <img src="mobile/assets/branding/caretendy_mark_light.svg" alt="Caretendy Brand Mark" width="36" height="36" />
  </picture>

  <h1>Caretendy</h1>

  <p><strong>Keep What Matters in Good Shape.</strong></p>
  <p>
    A calm, tactile logbook for tracking personal belongings, recurring maintenance schedules,
    warranty coverage, and care spending—backed by a live cloud API.
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.50+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.50+" />
    <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.14" />
    <img src="https://img.shields.io/badge/ASP.NET%20Core-.NET%2011-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" alt="ASP.NET Core" />
    <img src="https://img.shields.io/badge/PostgreSQL-Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase PostgreSQL" />
    <img src="https://img.shields.io/badge/API-SnapDeploy-C4623D?style=for-the-badge" alt="SnapDeploy Cloud" />
  </p>

  <p>
    <a href="#why-caretendy">Why Caretendy</a> •
    <a href="#core-features">Features</a> •
    <a href="#design-system-tactile-logbook">Design System</a> •
    <a href="#architecture">Architecture</a> •
    <a href="#quick-start">Quick Start</a> •
    <a href="#project-structure">Structure</a>
  </p>

</div>

---

## Why Caretendy

The things you rely on—your laptop, bike, air conditioner, camera, or tools—rarely break all at once. They wear down when routine care slips through the cracks.

Caretendy replaces scattered notes and forgotten calendar alerts with **one quiet place** to see what you own, what needs attention next, when warranties expire, and how much upkeep actually costs over time.

---

## Core Features

| Area | What It Does |
|---|---|
| **Home Care Health Ring** | Live dashboard ring (`fl_chart`) showing the percentage of your assets currently on track, next priority action, and recently accessed items. |
| **Personal Asset Logbook** | Track purchase price, purchase date, brand/model, notes, archive state, search, category filters, and smooth `Hero` transitions into details. |
| **Warranty Coverage Countdown** | Visual progress bar showing remaining warranty days with automatic **Active**, **Expiring soon** (≤ 30 days), and **Expired** indicators. |
| **Smart Maintenance Presets** | One-tap schedule templates tailored by category (*Electronics*, *Vehicle*, *Appliances*, *Furniture*, *Tools*, *Other*). |
| **Swipe Complete & Snooze** | Swipe right on any schedule card to mark **Done**, or swipe left to snooze **+3 days** / **+7 days**—plus accessible 48dp checklists. |
| **Local Care Reminders** | On-device Android notifications scheduled at **09:00 AM** for **3 days before**, **1 day before**, and **due day**, with an opt-in switch in Profile. |
| **6-Month Spending Insights** | Interactive monthly spending bar chart, top assets by maintenance cost, and per-asset filtering in the Insights tab. |
| **Multi-Currency Display** | Switch display formatting anytime between `IDR`, `USD`, `SGD`, `MYR`, and `EUR` in Profile. |
| **Seamless Cloud Wake-Up** | Automatic 503 container auto-wake and single-flight JWT refresh inside `ApiClient`—no manual browser wake-up required. |

---

## Design System ("Tactile Logbook")

Caretendy pairs a warm paper-and-clay aesthetic with restrained motion (`AppMotion`, honoring Android *Remove Animations*), tactile haptics (`AppPressable`), and custom duotone SVG navigation icons.

| Token | Light (*Warm Alabaster*) | Dark (*Warm Espresso Obsidian*) |
|---|---|---|
| **Canvas (`background`)** | `#F6F4F0` | `#151311` |
| **Card Surface (`surface`)** | `#FFFFFF` | `#1F1C19` |
| **Warm Tint (`surfaceWarm`)** | `#F6E7E0` | `#35251E` |
| **Primary Text (`textPrimary`)** | `#1F2421` (*Deep Pine Charcoal*) | `#F4EFE8` (*Warm Off-White*) |
| **Warm Accent (`warmAccent`)** | `#C4623D` (*Terracotta Clay*) | `#E07A54` (*Warm Terracotta*) |
| **Typography** | **Bricolage Grotesque** (Headings) + **Onest** (Body & Tabular UI) | Same |

---

## Architecture

```mermaid
flowchart LR
    A["Flutter Android App\n(Provider + go_router + http)"] -->|HTTPS + JWT + Auto-Wake| B["ASP.NET Core Web API\n(SnapDeploy Container)"]
    B -->|EF Core + Npgsql| C[("PostgreSQL\n(Supabase Session Pooler)")]
    A -->|flutter_local_notifications| D["Local 9:00 AM Reminders"]
    A -->|flutter_secure_storage| E["Encrypted Token Vault"]
```

- **Live Cloud API:** `https://caretendy-d11c5.containers.snapdeploy.app` *(pre-configured as the default `AppConfig.apiBaseUrl`)*
- **Health Checks:** [`/api/v1/health/live`](https://caretendy-d11c5.containers.snapdeploy.app/api/v1/health/live) · [`/api/v1/health/ready`](https://caretendy-d11c5.containers.snapdeploy.app/api/v1/health/ready)

---

## Quick Start

<details open>
<summary><strong>📱 Run Directly in Android Studio (One-Click ▶ Run)</strong></summary>

Because this repository holds both `mobile/` and `backend/`, opening the root folder in Android Studio hides the Flutter run toolbar.

1. In Android Studio, click **File → Open...** and select **`Caretendy/mobile`** (the folder that contains `pubspec.yaml`, not the repo root).
2. Make sure the **Flutter** and **Dart** plugins are installed in Android Studio (*Settings → Plugins*).
3. Wait for Gradle / Flutter sync to finish, pick your Android emulator or physical device in the top device dropdown, and select `main.dart`.
4. Click the green **▶ Run** button.

</details>

<details>
<summary><strong>⌨️ Run via Flutter CLI, Tests & APK Build</strong></summary>

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

**Build a Release APK** (already defaults to the live SnapDeploy backend):
```powershell
cd mobile
flutter build apk --release
```

**Optional overrides** (local dev backend or offline mock mode):
```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5009
flutter run --dart-define=USE_MOCK_DATA=true
```

</details>

<details>
<summary><strong>⚙️ Run the ASP.NET Core Backend Locally</strong></summary>

```powershell
dotnet test backend/Caretendy.sln
cd backend/src/Caretendy.Api
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "<your-postgres-connection-string>"
dotnet user-secrets set "Jwt:SigningKey" "<32+-char-random-secret>"
dotnet run --urls http://0.0.0.0:5009
```

See [backend/README.md](backend/README.md) and [docs/API_SPECIFICATION.md](docs/API_SPECIFICATION.md) for deployment and endpoint details.

</details>

---

## Project Structure

<details>
<summary><strong>📂 View Repository Layout</strong></summary>

```text
Caretendy/
├── mobile/                        # Flutter Android app (open this directly in Android Studio)
│   ├── android/                   # Gradle & Android manifest (compileSdk 37, desugaring)
│   ├── assets/                    # App icon, brand SVGs, nav icons, illustrations, fonts
│   ├── lib/
│   │   ├── app/                   # App root, config, routes, 5-tab shell
│   │   ├── core/                  # Theme, network (auto-wake + JWT refresh), notifications, prefs, widgets
│   │   └── features/              # auth, dashboard, assets, schedules, history, profile
│   └── test/                      # Unit & widget flow tests (35 tests)
├── backend/                       # ASP.NET Core Web API (.NET 11, EF Core, Npgsql)
│   ├── src/
│   │   ├── Caretendy.Domain/
│   │   ├── Caretendy.Application/
│   │   ├── Caretendy.Infrastructure/
│   │   └── Caretendy.Api/
│   └── tests/                     # Unit & integration tests
└── docs/                          # Product, UX, Architecture, API & Schema documentation
```

</details>

---

<div align="center">
  <sub>Built with care for everyday belongings • <a href="docs/PRD.md">PRD</a> · <a href="docs/DESIGN_SYSTEM.md">Design Spec</a> · <a href="docs/API_SPECIFICATION.md">API Spec</a></sub>
</div>
