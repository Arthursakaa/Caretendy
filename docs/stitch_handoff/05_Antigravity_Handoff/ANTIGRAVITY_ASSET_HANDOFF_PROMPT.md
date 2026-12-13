# ANTIGRAVITY PROMPT — CARETENDY STITCH ASSET HANDOFF

The folder `Caretendy_Stitch_Handoff` has been added to the root of this Flutter project.

Your first task is to inspect and organize the design handoff. Do not start implementing all screens yet.

## 1. Read the handoff

Read:
- `Caretendy_Stitch_Handoff/README.md`
- `Caretendy_Stitch_Handoff/02_Design_System/light_caretendy_design.md`
- `Caretendy_Stitch_Handoff/02_Design_System/dark_warm_slate_design.md`

Also inspect all files under:
- `01_Design_References/`
- `03_Assets/`
- `04_Stitch_HTML_Source/`

Treat the approved Stitch screenshots as the visual source of truth. Use the matching design-system document for tokens. The old `light_slate_porcelain_design.md` is historical reference only if it conflicts with the current Caretendy light design.

## 2. Preserve approved design decisions

- The wireframe structure and page layouts are approved. Do not redesign or rearrange them.
- Caretendy is an Android-only Flutter application for the current MVP.
- Both Light Theme and Dark Theme must be supported.
- All visible in-app UI text must be English.
- Preserve the existing Caretendy branding and approved app icon direction.
- Keep the existing product scope and architecture documentation unchanged.
- Do not invent new screens or features.

## 3. Create an asset inventory

Create a report that lists:
- Asset filename.
- Asset type.
- Theme (Light, Dark, or shared).
- Image dimensions.
- Transparency/alpha availability where relevant.
- Suggested Flutter destination path.
- Which screen/component should use it.

Identify duplicate, missing, ambiguous, or low-resolution assets. Do not silently discard duplicates or overwrite existing project assets.

Navigation icon PNG files are 48×48 exports. Do not upscale them and call them production-ready vector icons. Use them as references or temporary raster assets, and report if a higher-resolution SVG/vector export is needed.

## 4. Prepare Flutter asset placement

First inspect the existing Flutter project and its `pubspec.yaml`.

If the project structure is already established, follow it. Otherwise propose a clean asset structure such as:

- `assets/branding/`
- `assets/icons/navigation/light/`
- `assets/icons/navigation/dark/`
- `assets/illustrations/assets/light/`
- `assets/illustrations/assets/dark/`
- `assets/illustrations/maintenance/`
- `assets/illustrations/empty_states/`

Do not create duplicate asset directories if equivalent directories already exist.

After reporting the plan, copy the approved assets into the project's canonical Flutter asset directories, preserving original files in the handoff folder. Update `pubspec.yaml` only as needed and run `flutter pub get`.

## 5. Design tokens

Prepare a token mapping for:
- Light Theme colors.
- Dark Theme colors.
- Typography.
- Spacing.
- Radius.
- Semantic statuses.

Do not guess missing values. If a token is not defined in the source documents, mark it as needing confirmation or derive a clearly labeled implementation proposal.

Keep Light and Dark Theme tokens separate and make them accessible through Flutter ThemeData / ColorScheme or the project's existing theme architecture.

Do not hardcode colors separately in each screen.

## 6. Do not implement screens yet

Do not build or rewrite Dashboard, Assets, Add Asset, Maintenance Schedule, or Asset Detail in this task.

Do not modify backend code, database schema, API contracts, or authentication.

## 7. Deliverables

Return:
1. Asset inventory.
2. Missing/duplicate/low-resolution asset report.
3. Recommended asset-to-screen mapping.
4. Flutter asset folder placement summary.
5. `pubspec.yaml` changes, if any.
6. Design token mapping for Light and Dark.
7. Any conflicts between screenshots and design documents.
8. Confirmation that the approved wireframe structure was preserved.

Wait for approval before starting the Flutter Design System implementation milestone.
