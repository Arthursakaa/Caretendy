<div align="center">

  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/branding/caretendy_mark_dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="mobile/assets/branding/caretendy_mark_light.svg" />
    <img src="mobile/assets/branding/caretendy_mark_light.svg" alt="Caretendy Brand Mark" width="88" height="88" />
  </picture>

  <h1>Caretendy</h1>

  <h3>Keep What Matters in Good Shape.</h3>

  <p>
    A calm, tactile logbook for personal belongings—track recurring maintenance, warranty countdowns,
    and care spending in one place, backed by a live ASP.NET Core &amp; Supabase cloud API.
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.50+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.50+" />
    <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.14" />
    <img src="https://img.shields.io/badge/ASP.NET%20Core-.NET%2011-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" alt="ASP.NET Core" />
    <img src="https://img.shields.io/badge/PostgreSQL-Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase PostgreSQL" />
    <img src="https://img.shields.io/badge/API-SnapDeploy-C4623D?style=for-the-badge" alt="SnapDeploy Cloud" />
  </p>

  <p>
    <a href="#screen-tour">Screen Tour</a> •
    <a href="#why-caretendy">Why Caretendy</a> •
    <a href="#core-features">Features</a> •
    <a href="#design-system--visual-assets">Design System</a> •
    <a href="#architecture">Architecture</a> •
    <a href="#quick-start">Quick Start</a> •
    <a href="#project-structure">Structure</a>
  </p>

  <br />

  <img src="docs/assets/caretendy_hero_showcase.png" alt="Caretendy Showcase — Asset Bento Grid, Tactile Light Home, and Dark Spending Insights" width="100%" />

</div>

---

## Why Caretendy

The things you rely on—your laptop, bike, air conditioner, camera, or power tools—rarely break all at once. They wear down quietly when filter cleanings, chain lubes, or expiring warranties slip through scattered notes.

Caretendy replaces forgotten calendar alerts with **one purposeful logbook**: see what needs care this week, mark tasks done in a single swipe, spot expiring warranties before coverage ends, and understand what upkeep actually costs over time.

---

## Screen Tour

Every screen honors Caretendy's **Tactile Logbook** aesthetic across both **Warm Alabaster Light** and **Warm Espresso Obsidian Dark** themes, anchored by a dark-capsule **Floating Pill Navigation Bar**.

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/assets/screen_home_light.png" alt="Home Dashboard Light Mode" width="230" /><br />
      <strong>Today &amp; Care Health</strong><br />
      <sub>Dual-tone urgency header, live Care Health Ring, 7-day strip, and notched Terracotta priority ticket.</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/assets/screen_assets_grid.png" alt="2-Column Asset Bento Grid" width="230" /><br />
      <strong>2-Column Asset Bento</strong><br />
      <sub>Grid or compact list toggle, instant search, category chips, and status pills for every item.</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/assets/screen_home_dark.png" alt="Home Dashboard Dark Mode" width="230" /><br />
      <strong>Warm Obsidian Dark Mode</strong><br />
      <sub>Deep espresso surfaces (<code>#151311</code>), crisp white dock icons, and high-contrast status chips.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/assets/screen_schedule.png" alt="Swipeable Maintenance Schedule" width="230" /><br />
      <strong>Swipeable Schedule</strong><br />
      <sub>Grouped Overdue, Today &amp; Upcoming queues—swipe right to complete, left to snooze.</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/assets/screen_insights.png" alt="Multi-Range Spending Insights" width="230" /><br />
      <strong>Spending Insights (6M · 1Y · All)</strong><br />
      <sub>Interactive cost bar chart across 6 months, 1 year, or all time, plus top asset cost rankings.</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/assets/screen_app_guide.png" alt="Interactive App Guide Simulation" width="230" /><br />
      <strong>Interactive App Guide</strong><br />
      <sub>4-step hands-on visual simulation shown on first sign-up or anytime from Profile, with Skip support.</sub>
    </td>
  </tr>
</table>

---

## Core Features

| Area | What It Does |
|---|---|
| **Care Health Ring & Week Strip** | Live dashboard ring (`fl_chart`) tracking healthy assets, paired with an interactive **This week** day selector and notched **Next care action** ticket card. |
| **Personal Asset Logbook** | Switch between a 2-column Bento grid and compact list, search/filter by category, inspect purchase metadata & notes, or archive retired gear with smooth `Hero` transitions. |
| **Warranty Coverage Countdown** | Visual progress bar showing remaining warranty days with automatic **Active**, **Expiring soon** (≤ 30 days), and **Expired** states. |
| **Smart Maintenance Presets** | One-tap interval templates tailored by category (*Electronics*, *Vehicle*, *Appliances*, *Furniture*, *Tools*, *Other*). |
| **Swipe Complete & Snooze** | Swipe right on any schedule card to mark **Done**, or swipe left to snooze **+3 days** / **+7 days**—alongside accessible 48dp checklists. |
| **Local Care Reminders** | On-device Android notifications scheduled at **09:00 AM** for **3 days before**, **1 day before**, and **due day**, toggled cleanly in Profile. |
| **6M · 1Y · All Spending Insights** | Interactive spending bar chart supporting 6-month, 1-year, and full-history views, top-cost asset ranking, and per-asset care log filtering. |
| **Multi-Currency Display** | Switch display formatting anytime between `IDR`, `USD`, `SGD`, `MYR`, and `EUR` in Profile. |
| **Interactive Visual Walkthrough** | Mini simulated widgets (warranty states, swipe actions, and chart previews) guide new users right after registration and remain replayable in Profile. |
| **Seamless Cloud Wake-Up** | Automatic `503` container auto-wake and single-flight JWT refresh inside `ApiClient`—no manual browser wake-up needed. |

---

## Design System & Visual Assets

Caretendy pairs warm paper-and-clay tokens with restrained motion (`AppMotion`, honoring Android *Remove Animations*), subtle haptics (`AppPressable`), and custom duotone SVG navigation icons.

| Token | Light (*Warm Alabaster*) | Dark (*Warm Espresso Obsidian*) |
|---|---|---|
| **Canvas (`background`)** | `#F6F4F0` | `#151311` |
| **Card Surface (`surface`)** | `#FFFFFF` | `#1F1C19` |
| **Warm Tint (`surfaceWarm`)** | `#F6E7E0` | `#35251E` |
| **Primary Text (`textPrimary`)** | `#1F2421` (*Deep Pine Charcoal*) | `#F4EFE8` (*Warm Off-White*) |
| **Warm Accent (`warmAccent`)** | `#C4623D` (*Terracotta Clay*) | `#E07A54` (*Warm Terracotta*) |
| **Typography** | **Bricolage Grotesque** (Headings) + **Onest** (Body & Tabular UI) | Same |

<details>
<summary><strong>🎨 Adaptive Category &amp; Maintenance Illustrations</strong></summary>

Each category artwork adapts automatically between Light and Dark themes using dedicated vector-derived PNG pairs in [`mobile/assets/illustrations/`](mobile/assets/illustrations):

<table>
  <tr>
    <td align="center" width="20%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/illustrations/assets/dark/asset_laptop_dark.png" />
        <img src="mobile/assets/illustrations/assets/light/asset_laptop.png" alt="Electronics Illustration" width="64" />
      </picture><br />
      <sub>Electronics</sub>
    </td>
    <td align="center" width="20%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/illustrations/assets/dark/asset_air_conditioner_dark.png" />
        <img src="mobile/assets/illustrations/assets/light/asset_air_conditioner.png" alt="Appliances Illustration" width="64" />
      </picture><br />
      <sub>Appliances</sub>
    </td>
    <td align="center" width="20%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/illustrations/assets/dark/asset_bicycle_dark.png" />
        <img src="mobile/assets/illustrations/assets/light/asset_bicycle.png" alt="Vehicle Illustration" width="64" />
      </picture><br />
      <sub>Vehicle</sub>
    </td>
    <td align="center" width="20%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/illustrations/assets/dark/asset_camera_dark.png" />
        <img src="mobile/assets/illustrations/assets/light/asset_camera.png" alt="Photography Gear Illustration" width="64" />
      </picture><br />
      <sub>Camera Gear</sub>
    </td>
    <td align="center" width="20%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="mobile/assets/illustrations/maintenance/maintenance_tools_dark.png" />
        <img src="mobile/assets/illustrations/maintenance/maintenance_tools.png" alt="Maintenance Tools Illustration" width="64" />
      </picture><br />
      <sub>Tools &amp; Care</sub>
    </td>
  </tr>
</table>

</details>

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
<summary><strong>⌨️ Run via Flutter CLI, Tests &amp; APK Build</strong></summary>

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
│   │   ├── app/                   # App root, config, routes, floating-pill 5-tab shell
│   │   ├── core/                  # Theme, network (auto-wake + JWT refresh), notifications, prefs, widgets
│   │   └── features/              # auth, dashboard, assets, schedules, history, profile, guide
│   └── test/                      # Unit & widget flow tests (38 tests)
├── backend/                       # ASP.NET Core Web API (.NET 11, EF Core, Npgsql)
│   ├── src/
│   │   ├── Caretendy.Domain/
│   │   ├── Caretendy.Application/
│   │   ├── Caretendy.Infrastructure/
│   │   └── Caretendy.Api/
│   └── tests/                     # Unit & integration tests (7 tests)
└── docs/                          # Product, UX, Architecture, API, Schema & README showcase assets
```

</details>

---

<div align="center">
  <sub>Built with care for everyday belongings • <a href="docs/PRD.md">PRD</a> · <a href="docs/DESIGN_SYSTEM.md">Design Spec</a> · <a href="docs/API_SPECIFICATION.md">API Spec</a></sub>
</div>
