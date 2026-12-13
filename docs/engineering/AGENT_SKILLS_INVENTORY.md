# Caretendy — Agent Skills Inventory

**Last verified:** 2026-12-14  
**Workspace root:** `D:\Projects\Caretendy`  
**Discovery path:** `.agents/skills/*/SKILL.md` (project workspace) and `~/.gemini/config/skills/*/SKILL.md` (global)  
**Lockfile:** [skills-lock.json](../../skills-lock.json)

---

## 1. Status Legend

- **Installed and verified**: Files exist on disk, `SKILL.md` frontmatter is valid, and skill discovery was verified in a fresh Antigravity subagent conversation.
- **Installed but not verified**: Files exist on disk, but runtime discovery or activation has not been confirmed.
- **Reviewed but not installed**: Repository and `SKILL.md` were inspected, and the skill was intentionally excluded (duplicate, out of scope, or plugin-coupled).
- **Not compatible**: Format or runtime requirements conflict with Antigravity.
- **Deferred**: Postponed until user action or a later project phase.

---

## 2. Official Antigravity Plugin Status

| Plugin / MCP | Publisher / Source | Status | Responsibility | Notes |
|---|---|---|---|---|
| **Dart and Flutter** (`antigravity-plugins-official/plugin/flutter`) | Google Antigravity Official Marketplace | **Installed and verified** | Official Flutter/Dart rules, `flutter_a11y_agent`, and `flutter_dart-mcp-server` (`analyze_files`, `lsp`, `pub`, `widget_inspector`, `hot_reload`, etc.) | Installed via Marketplace card; `flutter_dart-mcp-server` and `flutter_a11y_agent` verified active in Antigravity context. Workspace `.agents/skills/` remain checked into repo for portable team parity (workspace precedence applies). |
| **Android CLI** (`android-cli`, `android-device-hub`, `compose-preview`) | Installed Antigravity Plugin | **Installed and verified** | Android emulator/AVD control, layout inspection, screenshots (`android` CLI) | Active in Antigravity; `android.exe` verified in `C:\Users\Arthur Saka\AppData\AndroidCLI\`. |

---

## 3. Installed & Verified Skills

### 3.1 Flutter Official Skills (`flutter/agent-plugins`)
- **Repository:** https://github.com/flutter/agent-plugins  
- **License:** BSD-3-Clause  
- **Antigravity Compatibility:** Compatible (standard `SKILL.md` installed via `--agent universal` to `.agents/skills/`)

| Skill Name | Official Skill Path | Local Path | Status | Main Responsibility | When to Activate | Known Limitations |
|---|---|---|---|---|---|---|
| `flutter-apply-architecture-best-practices` | `skills/flutter-apply-architecture-best-practices/SKILL.md` | `.agents/skills/flutter-apply-architecture-best-practices/SKILL.md` | Installed and verified | Layered Flutter architecture (UI, Logic, Data) | Structuring features or refactoring layers | Must honor Caretendy's `Provider` choice over other state patterns |
| `flutter-build-responsive-layout` | `skills/flutter-build-responsive-layout/SKILL.md` | `.agents/skills/flutter-build-responsive-layout/SKILL.md` | Installed and verified | Responsive mobile layouts (`LayoutBuilder`, `MediaQuery`, `Flexible`) | Building screens for compact & large Android viewports | Tablet multi-column redesign is out of MVP scope |
| `flutter-fix-layout-issues` | `skills/flutter-fix-layout-issues/SKILL.md` | `.agents/skills/flutter-fix-layout-issues/SKILL.md` | Installed and verified | Fixing RenderFlex overflow and unbounded constraint errors | Debugging layout/scroll/keyboard overflow | Dart MCP helpers require the Dart & Flutter plugin |
| `flutter-implement-json-serialization` | `skills/flutter-implement-json-serialization/SKILL.md` | `.agents/skills/flutter-implement-json-serialization/SKILL.md` | Installed and verified | Manual `fromJson` / `toJson` DTO serialization | Mapping `/api/v1` REST contracts in feature `data/` layers | Reviewed locally after Snyk heuristic flag; markdown-only safe guide |
| `flutter-use-http-package` | `skills/flutter-use-http-package/SKILL.md` | `.agents/skills/flutter-use-http-package/SKILL.md` | Installed and verified | REST API calls with `package:http` | Implementing API client & repositories | Must add Caretendy auth token refresh & Problem Details handling |
| `flutter-setup-localization` | `skills/flutter-setup-localization/SKILL.md` | `.agents/skills/flutter-setup-localization/SKILL.md` | Installed and verified | `intl` formatting & localization setup | Formatting dates (`id-ID`) and currency (`IDR`) | Caretendy MVP UI copy stays English; `intl` handles locale/currency |
| `flutter-setup-declarative-routing` | `skills/flutter-setup-declarative-routing/SKILL.md` | `.agents/skills/flutter-setup-declarative-routing/SKILL.md` | Installed and verified | `MaterialApp.router` / `go_router` setup | Setting up navigation & auth redirects | Adopt `go_router` only if approved for the milestone |
| `flutter-add-widget-test` | `skills/flutter-add-widget-test/SKILL.md` | `.agents/skills/flutter-add-widget-test/SKILL.md` | Installed and verified | `WidgetTester` component & state tests | Testing design system widgets and forms | None |
| `flutter-add-integration-test` | `skills/flutter-add-integration-test/SKILL.md` | `.agents/skills/flutter-add-integration-test/SKILL.md` | Installed and verified | End-to-end `integration_test` journeys | Verifying main user journeys on Android emulator | Flutter Driver / MCP helpers require Dart & Flutter plugin |
| `flutter-add-widget-preview` | `skills/flutter-add-widget-preview/SKILL.md` | `.agents/skills/flutter-add-widget-preview/SKILL.md` | Installed and verified | Interactive widget previews (`previews.dart`) | Reviewing design system components in isolation | Requires Flutter 3.35+ widget preview support (3.50.3 installed) |

### 3.2 Dart Official Skills (`dart-lang/skills`)
- **Repository:** https://github.com/dart-lang/skills  
- **License:** BSD-3-Clause  
- **Antigravity Compatibility:** Compatible (`.agents/skills/`)

| Skill Name | Official Skill Path | Local Path | Status | Main Responsibility | When to Activate | Known Limitations |
|---|---|---|---|---|---|---|
| `dart-add-unit-test` | `skills/dart-add-unit-test/SKILL.md` | `.agents/skills/dart-add-unit-test/SKILL.md` | Installed and verified | Unit tests for models, formatters, validators | Writing unit tests in `test/` | Use `flutter_test` alongside `package:test` conventions |
| `dart-collect-coverage` | `skills/dart-collect-coverage/SKILL.md` | `.agents/skills/dart-collect-coverage/SKILL.md` | Installed and verified | LCOV coverage collection | Checking test coverage before milestone sign-off | None |
| `dart-fix-runtime-errors` | `skills/dart-fix-runtime-errors/SKILL.md` | `.agents/skills/dart-fix-runtime-errors/SKILL.md` | Installed and verified | Async, null-safety, and runtime error debugging | Investigating runtime exceptions | None |
| `dart-generate-test-mocks` | `skills/dart-generate-test-mocks/SKILL.md` | `.agents/skills/dart-generate-test-mocks/SKILL.md` | Installed and verified | Test mocks/fakes (`http.Client`, storage, repos) | Isolating API and storage dependencies in tests | None |
| `dart-resolve-package-conflicts` | `skills/dart-resolve-package-conflicts/SKILL.md` | `.agents/skills/dart-resolve-package-conflicts/SKILL.md` | Installed and verified | `pubspec.yaml` dependency conflict resolution | Adding or upgrading Flutter/Dart packages | Must comply with Caretendy dependency policy |
| `dart-run-static-analysis` | `skills/dart-run-static-analysis/SKILL.md` | `.agents/skills/dart-run-static-analysis/SKILL.md` | Installed and verified | `dart analyze` and lint enforcement | Before finishing every coding task | None |
| `dart-use-doc-examples` | `skills/dart-use-doc-examples/SKILL.md` | `.agents/skills/dart-use-doc-examples/SKILL.md` | Installed and verified | Executable doc-comment examples | Documenting public core utilities/widgets | None |
| `dart-use-path-package` | `skills/dart-use-path-package/SKILL.md` | `.agents/skills/dart-use-path-package/SKILL.md` | Installed and verified | Cross-platform path handling via `package:path` | If tooling/test scripts manipulate paths | Minimal direct use in mobile UI |
| `dart-use-pattern-matching` | `skills/dart-use-pattern-matching/SKILL.md` | `.agents/skills/dart-use-pattern-matching/SKILL.md` | Installed and verified | Idiomatic Dart 3 switch expressions & destructuring | Parsing JSON/DTOs and state unions | None |
| `dart-use-primary-constructors` | `skills/dart-use-primary-constructors/SKILL.md` | `.agents/skills/dart-use-primary-constructors/SKILL.md` | Installed and verified | Dart 3.10+ primary constructor syntax | Reviewing/writing new Dart 3.14+ classes | Verify team readability preference |
| `dart-write-documentation` | `skills/dart-write-documentation/SKILL.md` | `.agents/skills/dart-write-documentation/SKILL.md` | Installed and verified | Effective Dart docstrings & comments | Documenting Design System APIs and services | Preserve existing comments on edits |

### 3.3 Flutter UI/UX & Design Skills

| Skill Name | Repository | Official Skill Path | Local / Global Path | License | Status | Main Responsibility | When to Activate | Known Limitations |
|---|---|---|---|---|---|---|---|---|
| `ui-ux-pro-max` | `yuusakuri/agent-skills` | `skills/ui-ux-pro-max/SKILL.md` | `~/.gemini/config/skills/ui-ux-pro-max/SKILL.md` (Global) | MIT | Installed and verified | Design consistency, accessibility, contrast, and Flutter UI checks | Auditing UI hierarchy, typography, spacing, and interactions | Must not override approved Stitch layouts or Caretendy v1.2 palette |
| `design` | `gabros20/design-skill` | `skills/design/SKILL.md` | `.agents/skills/design/SKILL.md` | MIT | Installed and verified | UX review, interaction states, and frontend design handoff | Reviewing un-wireframed flows (Auth, Insights, Profile) and handoff quality | Do not invent new product requirements; Snyk WARN is doc/script heuristic only |
| `flutter-custom-design-system` | `TheSimpleApp/flutter-app-skills` | `skills/flutter-custom-design-system/SKILL.md` | `.agents/skills/flutter-custom-design-system/SKILL.md` | MIT | Installed and verified | `ThemeExtension` tokens, centralized theme architecture, custom components | Implementing `AppColors`, `AppTheme`, and reusable widgets | Do not invent new tokens beyond `DESIGN_SYSTEM.md` |
| `flutter-building-forms` | `TheSimpleApp/flutter-app-skills` | `skills/flutter-building-forms/SKILL.md` | `.agents/skills/flutter-building-forms/SKILL.md` | MIT | Installed and verified | `Form`, `TextFormField`, `AutovalidateMode`, `forceErrorText`, focus & scroll | Building Auth, Add/Edit Asset, Schedule, and Log forms | None |
| `flutter-improving-accessibility` | `TheSimpleApp/flutter-app-skills` | `skills/flutter-improving-accessibility/SKILL.md` | `.agents/skills/flutter-improving-accessibility/SKILL.md` | MIT | Installed and verified | 48dp touch targets, `Semantics`, TalkBack order, text scaling | Auditing every widget and screen | Requires real Android emulator/TalkBack QA |
| `no-ai-design-slop` | `MengTo/Skills` | `agent-skills/ui/no-ai-design-slop/SKILL.md` | `.agents/skills/no-ai-design-slop/SKILL.md` | MIT | Installed and verified | Visual quality gate against generic templates, clutter, and inconsistent icons | Final visual review of components and screens | Visual gate only; do not redesign Stitch wireframes |

### 3.4 Backend Engineering Skills (Future Milestones)

| Skill Name | Repository | Official Skill Path | Local Path | License | Status | Main Responsibility | When to Activate | Known Limitations |
|---|---|---|---|---|---|---|---|---|
| `aspnet-core` | `openai/skills` | `skills/.curated/aspnet-core/SKILL.md` | `.agents/skills/aspnet-core/SKILL.md` | Apache-2.0 | Installed and verified | ASP.NET Core Web API architecture, DI, middleware, JWT auth, testing | Starting M1/M2/M3 backend milestones | Backend implementation is deferred past Phase 1 |

---

## 4. Reviewed But Not Installed / Deferred Items

| Item | Repository / Source | Official Path | License | Status | Rationale |
|---|---|---|---|---|---|
| `dart-build-cli-app`, `dart-setup-ffi-assets`, `dart-use-ffigen`, `dart-migrate-to-checks-package` | `dart-lang/skills` | `skills/<name>/SKILL.md` | BSD-3-Clause | **Reviewed but not installed** | CLI/FFI tooling and `package:checks` migration are outside Caretendy's Android Flutter MVP scope. |
| `dart-*` duplicate copies inside `flutter/agent-plugins` | `flutter/agent-plugins` | `skills/dart-*/SKILL.md` | BSD-3-Clause | **Reviewed but not installed** | Exact duplicates of `dart-lang/skills`; avoided duplicate installs. |
| `flutter-native-ui` | `TheSimpleApp/flutter-app-skills` | `skills/flutter-native-ui/SKILL.md` | MIT | **Reviewed but not installed** | Targets stock Material/Cupertino apps and conflicts with Caretendy's custom design system direction (`flutter-custom-design-system`). |
| `ef-core` & `dotnet-agent-kit` plugin | `codewithmukesh/dotnet-agent-kit` | `skills/ef-core/SKILL.md` | MIT | **Reviewed but not installed** (Deferred backend reference) | Built primarily for Claude Code plugin + Roslyn MCP; cross-references sibling kit skills (`migrate`, `caching`, `modular-slices`). Noted key reference (`references/ef-core-10.md`): pin `Microsoft.EntityFrameworkCore` & `Npgsql.EntityFrameworkCore.PostgreSQL` to `10.0.x` when targeting `net10.0` (especially important since local machine has `.NET 11.0.101`). |
| **Dart and Flutter** Antigravity Plugin | Antigravity Marketplace (`antigravity-plugins-official/plugin/flutter`) | Marketplace Catalog | Official Google/Dart | **Installed and verified** | Now installed; `flutter_dart-mcp-server` and `flutter_a11y_agent` are active. |

---

## 5. Skill Conflict Resolution Order

If any skill conflicts with another or with project specs:
1. **Caretendy Approved Docs** (`docs/DESIGN_SYSTEM.md`, `BRAND_GUIDELINES.md`, `PRD.md`, `API_SPECIFICATION.md`, `DATABASE_SCHEMA.md`, `TECHNICAL_ARCHITECTURE.md`)
2. **Approved Stitch Visual References** (`docs/stitch_handoff/01_Design_References/` and `03_Assets/`)
3. **Official Flutter / Dart Skills** (`flutter/agent-plugins`, `dart-lang/skills`) for framework behavior
4. **Supporting UI/UX & Backend Skills** (`flutter-custom-design-system`, `flutter-building-forms`, `flutter-improving-accessibility`, `ui-ux-pro-max`, `design`, `no-ai-design-slop`, `aspnet-core`)
