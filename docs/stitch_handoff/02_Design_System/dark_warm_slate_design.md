---
name: Caretendy — Warm Slate
colors:
  surface: '#11131b'
  surface-dim: '#11131b'
  surface-bright: '#373942'
  surface-container-lowest: '#0c0e15'
  surface-container-low: '#191b23'
  surface-container: '#1d1f27'
  surface-container-high: '#282a32'
  surface-container-highest: '#33343d'
  on-surface: '#e1e1ed'
  on-surface-variant: '#cbc6ba'
  inverse-surface: '#e1e1ed'
  inverse-on-surface: '#2e3039'
  outline: '#959085'
  outline-variant: '#49473e'
  surface-tint: '#cec7aa'
  primary: '#fef5d7'
  on-primary: '#35311d'
  primary-container: '#e1d9bc'
  on-primary-container: '#645f47'
  inverse-primary: '#645f47'
  secondary: '#bac8d3'
  on-secondary: '#25323a'
  secondary-container: '#3b4951'
  on-secondary-container: '#a9b7c1'
  tertiary: '#f5f4ff'
  on-tertiary: '#292f48'
  tertiary-container: '#d2d7f7'
  on-tertiary-container: '#575d78'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ebe2c5'
  primary-fixed-dim: '#cec7aa'
  on-primary-fixed: '#1f1c0a'
  on-primary-fixed-variant: '#4b4731'
  secondary-fixed: '#d6e4ef'
  secondary-fixed-dim: '#bac8d3'
  on-secondary-fixed: '#101d25'
  on-secondary-fixed-variant: '#3b4951'
  tertiary-fixed: '#dce1ff'
  tertiary-fixed-dim: '#c0c5e4'
  on-tertiary-fixed: '#141a32'
  on-tertiary-fixed-variant: '#40465f'
  background: '#11131b'
  on-background: '#e1e1ed'
  surface-variant: '#33343d'
typography:
  display-lg:
    fontFamily: Manrope
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.005em
  title-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: 0em
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0em
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0.01em
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
    letterSpacing: 0.015em
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
    letterSpacing: 0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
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

This design system is built for an Android mobile personal asset management and maintenance tracker. It serves homeowners, vehicle owners, and equipment caretakers who want a calm, reliable, and organized space to log service histories, monitor upcoming maintenance, and track ownership costs.

The visual language pairs **Corporate / Modern** structure with a restrained **Minimalism** tailored for dark-mode mobile ergonomics. Rather than cold, high-contrast neon or heavy glassmorphism, the interface relies on warm, tactile charcoal surfaces and a muted Warm Sand accent (`#E1D9BC`) to evoke the feeling of a well-kept physical logbook. The emotional response is one of quiet confidence, clarity, and preparedness—turning routine upkeep into an effortless, unhurried habit.

## Colors

The palette is anchored in neutral charcoal surfaces that avoid monochromatic navy casts, allowing Warm Sand highlights and muted semantic statuses to remain legible without eye strain.

### Surface & Neutral Hierarchy
- **Background (`#191B23`):** Main application canvas.
- **Surface (`#242731`):** Standard content containers, list rows, and bottom navigation bars.
- **Elevated Surface (`#2D303B`):** Elevated cards, grouped asset sections, and modal sheets.
- **High Surface (`#393A43`):** Input containers, search bars, and higher-emphasis interactive surfaces.
- **Warm Surface (`#3C3A34`):** Highlighted panels for featured assets or next-action maintenance items.
- **Subtle Border (`#50535E`):** Hairline dividers, card outlines, and input borders.

### Brand & Text Accents
- **Warm Sand (`#E1D9BC`):** Primary accent for active controls, selected states, and key highlights.
- **Soft Ivory (`#F0F0DB`):** Primary text and high-emphasis action labels.
- **Soft Blue Gray (`#ACBAC4`):** Supporting icons, metadata, and secondary labels.
- **Brand Deep Slate (`#30364F`):** Brand identity moments and selected brand elements.

### Semantic Status Colors
Status indicators use restrained foregrounds paired with low-luminance tinted backgrounds:
- **Overdue:** `#E57373` text/icon on `#3D262A` tint
- **Due Today:** `#E6B86A` text/icon on `#3B3324` tint
- **Due Soon:** `#E1D9BC` text/icon on `#3C3A34` tint
- **Upcoming:** `#ACBAC4` text/icon on `#2A303B` tint
- **Completed:** `#81C784` text/icon on `#243629` tint

## Typography

The typographic hierarchy pairs **Manrope** for asset headers and screen titles with **Inter** for maintenance logs, form inputs, and status labels.

- **Mobile-First Scale:** All headline sizes are capped at `32px` (`display-lg`) to ensure comfortable reading and wrapping on Android phone viewports without requiring separate mobile overrides.
- **Tabular Numerals:** Enable `font-variant-numeric: tabular-nums` on all cost figures, mileage/hour readings, and maintenance dates so columns and timelines align cleanly.
- **Contrast:** Use Soft Ivory (`#F0F0DB`) for primary headlines and body copy, and Soft Blue Gray (`#ACBAC4`) for secondary metadata and timestamps.

## Layout & Spacing

The layout uses a **4-column fluid grid** optimized for Android mobile screens, with `16dp` (`1rem`) outer margins and `16dp` (`1rem`) gutters between columns.

- **Mobile (compact):** Single-column stacked cards or 2-column summary metric tiles (`space-md` gap).
- **Tablet / Foldable (expanded):** Expands to an 8-column fluid grid with `24dp` (`1.5rem`) margins, allowing master-detail split views where the asset list sits beside the maintenance timeline.
- **Rhythm:** Use `space-xs` (`4dp`) for tight icon-to-label pairing, `space-sm` (`8dp`) for related metadata rows, `space-md` (`16dp`) for standard card padding and vertical list gaps, and `space-lg` (`24dp`) to separate major dashboard sections.

## Elevation & Depth

Visual hierarchy is communicated through **tonal layers** and **low-contrast outlines** rather than heavy drop shadows or blur effects.

- **Tonal Separation:** Stack surfaces in strict order from the `#191B23` background to `#242731` standard surfaces, `#2D303B` elevated cards, and `#393A43` high-emphasis inputs.
- **Featured Emphasis:** Reserve `#3C3A34` (Warm Surface) exclusively for high-priority "Next Action" or overdue summary panels so they stand out naturally without neon accents.
- **Outlines:** Use `1dp` borders in Subtle Border (`#50535E`) to define input fields, chips, and secondary cards where tonal contrast alone needs reinforcement.

## Shapes

The shape language uses moderate, approachable rounding (`roundedness: 2`), corresponding to an `8dp` (`0.5rem`) base radius.

- **Small (`0.5rem` / `8dp`):** Input fields, checkboxes, compact status chips, and small thumbnail containers.
- **Medium (`1rem` / `16dp`, `rounded-lg`):** Standard asset cards, maintenance log items, and primary action buttons.
- **Large (`1.5rem` / `24dp`, `rounded-xl`):** Bottom sheets, modal dialogs, and featured Warm Surface (`#3C3A34`) hero panels.

## Components

- **Buttons:** Primary actions use Warm Sand (`#E1D9BC`) fills with dark `#191B23` text and `16dp` (`rounded-lg`) corners. Secondary actions use High Surface (`#393A43`) with Soft Ivory (`#F0F0DB`) text and a `1dp` Subtle Border (`#50535E`).
- **Cards:** Standard asset and task cards sit on Elevated Surface (`#2D303B`) with `16dp` internal padding and `16dp` corner radius. Featured next-action cards use Warm Surface (`#3C3A34`) with a subtle Warm Sand (`#E1D9BC`) left accent or icon.
- **Chips & Status Badges:** Compact `8dp` rounded pills using the semantic status tint backgrounds (e.g., `#3D262A` for Overdue, `#243629` for Completed) paired with their matching foreground text (`#E57373`, `#81C784`).
- **Lists:** Maintenance history rows sit on Surface (`#242731`) separated by `1dp` Subtle Border (`#50535E`) hairline dividers, with tabular numerals right-aligned for costs and dates.
- **Input Fields:** Built on High Surface (`#393A43`) with `8dp` corners, `1dp` Subtle Border (`#50535E`), and Soft Ivory (`#F0F0DB`) input text. Focused states transition the border to Warm Sand (`#E1D9BC`).
- **Checkboxes & Radio Buttons:** Unchecked controls use a `2dp` Soft Blue Gray (`#ACBAC4`) outline; checked states fill with Warm Sand (`#E1D9BC`) and a `#191B23` checkmark.
- **Maintenance Timeline & Asset Header:** Pair Manrope `headline-md` for the asset name with Soft Blue Gray (`#ACBAC4`) `body-sm` serial/model metadata, followed by a vertical timeline using `2dp` `#50535E` connector lines and semantic status dots.