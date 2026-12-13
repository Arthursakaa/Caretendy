---
name: Slate & Porcelain
colors:
  surface: '#FFFFFF'
  surface-dim: '#d8dadb'
  surface-bright: '#f8fafb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f5'
  surface-container: '#eceeef'
  surface-container-high: '#e6e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#42474b'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#eff1f2'
  outline: '#73787c'
  outline-variant: '#c3c7cc'
  surface-tint: '#4a6172'
  primary: '#486071'
  on-primary: '#ffffff'
  primary-container: '#61798a'
  on-primary-container: '#ffffff'
  inverse-primary: '#b1cadd'
  secondary: '#815524'
  on-secondary: '#ffffff'
  secondary-container: '#ffc388'
  on-secondary-container: '#7a4e1e'
  tertiary: '#735939'
  on-tertiary: '#ffffff'
  tertiary-container: '#8e714f'
  on-tertiary-container: '#ffffff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#cde6f9'
  primary-fixed-dim: '#b1cadd'
  on-primary-fixed: '#031e2c'
  on-primary-fixed-variant: '#324a59'
  secondary-fixed: '#ffdcbd'
  secondary-fixed-dim: '#f6bb81'
  on-secondary-fixed: '#2c1600'
  on-secondary-fixed-variant: '#663e0e'
  tertiary-fixed: '#ffddb8'
  tertiary-fixed-dim: '#e4c199'
  on-tertiary-fixed: '#2a1801'
  on-tertiary-fixed-variant: '#5a4224'
  background: '#f8fafb'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
  primary-text: '#26323D'
  border: '#DCE1E5'
typography:
  display-sm:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '500'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.01em
  caption:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes a **Modern Minimal** aesthetic tailored for personal asset management and maintenance tracking on Android. It is designed to feel calm, structured, and quietly dependable—helping users organize physical possessions, upcoming service schedules, and maintenance costs without visual noise.

- **Personality:** Professional, calm, and understatedly premium.
- **Target Audience:** Practical, detail-oriented individuals who want a reliable, distraction-free tool to track household electronics, vehicles, and equipment.
- **Emotional Response:** Clarity, control, and reassurance. Every screen prioritizes scannability, intentional whitespace, and functional hierarchy over decorative flair.
- **Design Movement:** Corporate / Modern rooted in Android Material 3 conventions. It relies on crisp typography, subtle `1px` borders, and restrained surface contrast rather than gradients, glassmorphism, heavy shadows, or ornamental shapes.

## Colors

The palette follows a **Slate & Porcelain** light theme built for high legibility and low visual fatigue.

- **Primary (`#61798A`):** Muted slate blue used sparingly for primary CTAs, active navigation states, and key interactive links.
- **Secondary (`#C28D57`):** Warm ochre-bronze reserved for secondary highlights and subtle accents. Use with restraint so primary actions remain unmistakable.
- **Neutral & Surfaces (`#F1F3F4` / `#FFFFFF`):** Cool porcelain background (`#F1F3F4`) paired with crisp white (`#FFFFFF`) primary surfaces to separate content groups cleanly without heavy elevation.
- **Text & Borders (`#26323D` / `#DCE1E5`):** Deep slate-charcoal (`#26323D`) ensures strong WCAG AA contrast on light surfaces, while `#DCE1E5` provides subtle `1px` dividers, outlines, and input borders.
- **Semantic Status Colors:** Use controlled, desaturated tones for `success`, `warning`, `error`, and `info` states. Always pair status colors with explicit text labels (e.g., "Due soon") so status is never communicated by color alone.

## Typography

**Inter** is used exclusively across all headlines, body copy, and interface labels to maintain a clean, utilitarian, and cohesive Android Material 3 hierarchy.

- **Scale & Readability:** Sizes are calibrated for portrait mobile screens (`360dp`–`393dp` width) so headlines never overwhelm the viewport and body text remains comfortable to scan.
- **Tabular Numerals:** Enable `font-variant-numeric: tabular-nums` on all costs (e.g., `Rp150,000`), dates (e.g., `December 18, 2026`), and summary metrics so columns align cleanly during rapid scanning.
- **Hierarchy:** Rely on weight (`400`, `500`, `600`) and clear size steps rather than oversized display text or excessive color variation.

## Layout & Spacing

This design system uses a **fluid 4-column mobile grid** (`393x852dp` reference viewport) built on a strict **4dp (`0.25rem`) spacing rhythm**.

- **Margins & Gutters:** Outer screen margins and column gutters are set to `16dp` (`1rem`), ensuring generous breathing room while maximizing usable horizontal space on `360dp`–`393dp` Android devices.
- **Section Rhythm:** Use `24dp` (`space-lg`) to `32dp` (`space-xl`) between distinct content sections, and `8dp` (`space-sm`) to `16dp` (`space-md`) for internal component padding and list item gaps.
- **Portrait-First & Safe Areas:** Account for Android system bars, bottom navigation, and on-screen keyboards. Primary CTAs must remain accessible above the keyboard, and all interactive targets must meet a minimum `48x48dp` touch area.

## Elevation & Depth

Visual hierarchy is achieved through **low-contrast outlines** and **tonal surface separation** rather than heavy drop shadows.

- **Surface & Border First:** Place `#FFFFFF` cards and containers directly on the `#F1F3F4` canvas, separated by crisp `1px` borders in `#DCE1E5`.
- **Restrained Shadows:** Avoid thick shadows on every card. Reserve subtle, low-opacity ambient shadows strictly for floating elements such as bottom sheets, confirmation dialogs, and snackbars.
- **Flat Structure:** Avoid nested cards or double borders. Group related information in a single flat container with clear internal spacing and dividers.

## Shapes

This design system uses a **Soft (`1`)** corner radius scale, balancing approachability with structured precision.

- **Base Radius (`0.25rem` / `4dp`):** Applied to compact controls, checkboxes, and small badges.
- **Medium/Large (`0.5rem` / `8dp`):** Applied to buttons, input fields, and standard list cards (`rounded-lg`).
- **Extra Large (`0.75rem` / `12dp`):** Applied to modal bottom sheets and dialogs (`rounded-xl`).
- **Restraint:** Avoid turning every chip, button, or container into a full pill. Moderate corners reinforce the calm, utilitarian character of the interface.

## Components

All components follow Android Material 3 interaction patterns and support **default, pressed, focused, disabled, error, selected, and loading** states where applicable. Use a single, consistent **outline vector icon family** throughout—never mix filled, 3D, or emoji icons.

- **App Bar & Bottom Navigation:** Clean `#FFFFFF` surface with a `1px` `#DCE1E5` bottom/top divider. Active bottom navigation items use `#61798A` with a clear label.
- **Buttons (Primary, Secondary, Text):** `48dp` minimum height, `8dp` (`0.5rem`) corner radius. Primary buttons use `#61798A` fill with `#FFFFFF` text; secondary buttons use a `1px` `#DCE1E5` outline with `#26323D` text.
- **Text Fields, Selectors & Search:** `1px` `#DCE1E5` border, `#FFFFFF` fill, `8dp` radius. Always include a visible label above the field—never rely on placeholder text alone. Focus state transitions the border to `#61798A`.
- **Filter Chips:** Use sparingly only when filtering is essential. Subtle `1px` `#DCE1E5` border with `#61798A` highlight when selected.
- **Asset & Maintenance List Items:** Clean rows on `#FFFFFF` with a simple category outline icon or monogram (no asset photos), primary title (`#26323D`), supporting metadata (e.g., due date or cost in tabular numerals), and a status indicator with both color and text label.
- **Summary Metrics:** Compact, scannable blocks without decorative charts.
- **Empty States, Dialogs & Snackbars:** Empty states clearly explain the next step; confirmation dialogs and bottom sheets use `#FFFFFF` with `12dp` (`0.75rem`) top corners; snackbars provide concise recovery or confirmation feedback.