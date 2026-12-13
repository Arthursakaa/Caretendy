# Design System — Caretendy

> **v2.0 Approved Visual Update (2026-12-14 — "Tactile Logbook"):** Following Android emulator visual QA, the palette, typography, and brand mark were upgraded to **Warm Stone & Terracotta** (`Light`: `#F6F4F0` canvas, `#FFFFFF` surface, `#EFECE6` elevated, `#F6E7E0` warm highlight, `#1F2421` primary ink, `#5C615D` secondary ink, `#C4623D` Terracotta Clay accent, `#EAE5DD` border; `Dark`: `#151311` Warm Espresso Obsidian canvas, `#1F1C19` surface, `#292521` elevated, `#332E29` high, `#35251E` warm highlight, `#F4EFE8` primary ink, `#A9A197` secondary ink, `#E07A54` Warm Terracotta accent, `#2E2A25` border), typography **Bricolage Grotesque** (headings/display) + **Onest** (body/UI/tabular numerals), **Concept B ("The Care Signature")** brand mark, and Terracotta duotone SVG navigation icons. The sections below retain v1.2 historical context.

## 1. Principles

1. Clarity before decoration.
2. Consistency across Android screens and device sizes.
3. Calm hierarchy with purposeful contrast.
4. Reusable components and centralized semantic tokens.
5. Accessible touch, text and color behavior.
6. Light and Dark themes should share the same brand identity while using theme-appropriate surface structures.

## 2. Color system

Implement tokens centrally. Do not hardcode palette hex values throughout feature widgets. Use semantic roles rather than referencing raw brand colors directly from screen code.

### 2.1 Approved core brand colors

| Token | Hex | Purpose |
|---|---|---|
| `brand.deepSlate` | `#30364F` | Primary brand identity |
| `brand.softBlueGray` | `#ACBAC4` | Supporting accents |
| `brand.warmSand` | `#E1D9BC` | Warm emphasis |
| `brand.softIvory` | `#F0F0DB` | Warm light canvas / dark-theme primary text |

### 2.2 Light Theme — Slate & Porcelain

| Semantic token | Hex |
|---|---|
| `color.background` | `#F0F0DB` |
| `color.surface` | `#FFFFFF` |
| `color.surface.elevated` | `#F7F7ED` |
| `color.text.primary` | `#30364F` |
| `color.text.secondary` | `#596174` |
| `color.brand.primary` | `#30364F` |
| `color.brand.secondary` | `#ACBAC4` |
| `color.accent.warm` | `#E1D9BC` |
| `color.border` | `#D8D8C9` |

### 2.3 Dark Theme — Warm Slate

| Semantic token | Hex |
|---|---|
| `color.background` | `#191B23` |
| `color.surface` | `#242731` |
| `color.surface.elevated` | `#2D303B` |
| `color.surface.high` | `#393A43` |
| `color.surface.warm` | `#3C3A34` |
| `color.brand.primary` | `#30364F` |
| `color.text.primary` | `#F0F0DB` |
| `color.text.secondary` | `#ACBAC4` |
| `color.accent.warm` | `#E1D9BC` |
| `color.border` | `#50535E` |

### 2.4 Semantic and component-state tokens

Define and test semantic tokens for:
- `text.disabled`
- `state.success`
- `state.warning`
- `state.danger`
- `state.info`
- `action.primary`
- `action.onPrimary`
- `action.disabled`
- `focus`
- `selection`
- `divider`

Do not assume semantic status colors are brand colors. Status colors must remain recognizable in both themes and must be paired with labels/icons.

### 2.5 Color application rules

- Use `color.background` only for the page canvas.
- Use `color.surface` for standard cards and content areas.
- Use elevated/high surfaces to create visible depth; do not use one dark tone for every layer.
- Use `color.surface.warm` selectively for featured or warm-highlighted content, not for every card.
- Use Warm Sand for meaningful emphasis and selected treatments, not as a universal fill.
- Use Soft Blue Gray for supporting content and illustration details.
- Use Deep Slate as a brand identity color; it must not become the dominant Dark Theme background.
- Use Soft Ivory for primary text in Dark Theme and as the approved warm canvas in Light Theme.
- Verify every actual foreground/background pairing. The hex values are design starting points, not proof of WCAG compliance.

## 3. Typography scale

Use Inter as the initial font family. `display`: 30/36 semibold; `headline`: 24/30 semibold; `title`: 20/26 semibold; `bodyLarge`: 16/24 regular; `body`: 14/21 regular; `label`: 12/16 medium; `caption`: 11/16 regular. Respect platform text scaling and avoid fixed-height text containers.

## 4. Spacing and shape

Spacing scale (4 dp base): 4, 8, 12, 16, 20, 24, 32, 40, 48.

Suggested corner radii:
- Small controls: 8 dp.
- Cards: 12–16 dp.
- Dialogs/bottom sheets: 20 dp.

Use subtle borders as the default separation method. Shadows should be restrained and used only when elevation clarifies hierarchy.

## 5. Component inventory

Build reusable components:
- `PrimaryButton`, `SecondaryButton`, `TextButton`
- `AppTextField`, `PasswordField`, `SearchField`
- `AppScaffold`, `AppAppBar`, `BottomNavigation`
- `AssetCard`, `AssetCategoryIcon`, `AssetStatusChip`
- `ScheduleListTile`, `ScheduleStatusBadge`
- `MaintenanceLogTile`
- `EmptyState`, `ErrorState`, `LoadingState`
- `ConfirmDialog`, `DatePickerField`, `MoneyInput`
- `SectionHeader`, `SummaryCard`, `FilterChip`

Components must support both themes and expose semantic labels.

## 6. Navigation

MVP bottom navigation: Home, Assets, Schedule, Insights, Profile. Use the approved custom navigation icon family from Stitch. Preserve icon meaning and geometry across themes; adjust color/asset variant only as needed for contrast. Authentication screens do not show the main navigation.

## 7. Screen layout rules

- Use safe areas.
- Use scrollable content for small screens.
- Keep primary actions reachable and visually obvious.
- Avoid placing too many summary cards above the fold.
- Asset detail should prioritize asset identity, next maintenance and recent history.
- Forms should group optional fields under a clearly labeled expandable section if the form becomes long.
- Use confirmation for destructive actions.
- Preserve the approved Stitch wireframe structure; visual refinement must not silently alter approved navigation or user flows.

## 8. States

Every server-backed screen must account for initial loading, pull-to-refresh or explicit retry where appropriate, empty state, validation error, network failure, unauthorized/session-expired state and server error. Do not show a blank screen when a request fails.

## 9. Accessibility

- Target 48 dp touch areas where practical.
- Support system font scaling.
- Provide labels for icon-only buttons.
- Ensure focus order is logical.
- Do not rely on color alone for status.
- Test contrast in both themes; target WCAG 2.2 AA.
- Test with Android TalkBack on representative journeys.

## 10. Responsive behavior

Primary target is mobile portrait. Support small and large phones without overflow. Use flexible layouts rather than fixed screen dimensions. Test minimum supported width and large text. Tablet-specific redesign is not MVP.

## 11. Design QA checklist

- [ ] Light and Dark themes use centralized semantic tokens.
- [ ] Light Theme matches the approved warm Slate & Porcelain direction.
- [ ] Dark Theme uses layered Warm Slate surfaces, not a single navy surface.
- [ ] Warm Sand is used selectively and does not overwhelm the interface.
- [ ] Deep Slate is used as brand identity, not the dominant Dark Theme surface.
- [ ] Approved Stitch navigation icon family is preserved.
- [ ] No hardcoded colors in feature widgets without documented exception.
- [ ] Text scaling does not clip.
- [ ] Empty/loading/error states exist.
- [ ] Buttons and fields have disabled/focus/error states.
- [ ] Contrast checked for actual text/control combinations.
- [ ] Android navigation conventions reviewed.

## 12. Android interaction and visual quality

- Use Flutter Material 3 primitives where they provide correct semantics and behavior, but do not accept the default generated look as the finished Caretendy design.
- Respect Android system bars, edge-to-edge insets, back navigation, keyboard/IME behavior, permission prompts and system font scaling.
- Every interactive control must have clear enabled, pressed, focused, disabled, loading, success and error behavior.
- Use short, purposeful transitions; provide reduced-motion-aware behavior where practical.
- Keep primary actions easy to reach and avoid overusing cards, pills, gradients, shadows, borders and floating elements.
- Review the actual running Android UI at small and large phone sizes; code inspection alone is not visual QA.
- Contrast-test every semantic token pair in both themes. Existing palette values are starting tokens, not proof of WCAG compliance.

## 13. Design and asset handoff

Follow `DESIGN_ASSET_GUIDELINES.md` for icon families, illustrations, app icon, empty states, animation, asset licensing and anti-AI-slop quality gates. The approved four-color brand palette and Warm Slate Dark Theme rules in this document and `BRAND_GUIDELINES.md` are authoritative.
