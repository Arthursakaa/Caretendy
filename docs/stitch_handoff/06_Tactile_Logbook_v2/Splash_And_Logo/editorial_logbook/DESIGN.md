---
name: Editorial Logbook
colors:
  surface: '#fbf9f5'
  surface-dim: '#dbdad6'
  surface-bright: '#fbf9f5'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3ef'
  surface-container: '#f0eeea'
  surface-container-high: '#eae8e4'
  surface-container-highest: '#e4e2de'
  on-surface: '#1b1c1a'
  on-surface-variant: '#56423c'
  inverse-surface: '#30312e'
  inverse-on-surface: '#f2f0ec'
  outline: '#89726b'
  outline-variant: '#dcc1b8'
  surface-tint: '#9d4322'
  primary: '#893415'
  on-primary: '#ffffff'
  primary-container: '#a84b2a'
  on-primary-container: '#ffe0d6'
  inverse-primary: '#ffb59d'
  secondary: '#5b605c'
  on-secondary: '#ffffff'
  secondary-container: '#dfe4de'
  on-secondary-container: '#616661'
  tertiary: '#005766'
  on-tertiary: '#ffffff'
  tertiary-container: '#007184'
  on-tertiary-container: '#b7efff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdbd0'
  primary-fixed-dim: '#ffb59d'
  on-primary-fixed: '#390c00'
  on-primary-fixed-variant: '#7e2c0d'
  secondary-fixed: '#dfe4de'
  secondary-fixed-dim: '#c3c8c3'
  on-secondary-fixed: '#181d1a'
  on-secondary-fixed-variant: '#434844'
  tertiary-fixed: '#abedff'
  tertiary-fixed-dim: '#80d2e8'
  on-tertiary-fixed: '#001f26'
  on-tertiary-fixed-variant: '#004e5c'
  background: '#fbf9f5'
  on-background: '#1b1c1a'
  surface-variant: '#e4e2de'
typography:
  headline-lg:
    fontFamily: Newsreader
    fontSize: 36px
    fontWeight: '500'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Newsreader
    fontSize: 28px
    fontWeight: '500'
    lineHeight: 36px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Newsreader
    fontSize: 28px
    fontWeight: '500'
    lineHeight: 36px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Newsreader
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
    letterSpacing: -0.01em
  title-lg:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
  title-md:
    fontFamily: Manrope
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Manrope
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Manrope
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: Manrope
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Manrope
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Manrope
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Manrope
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.04em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system elevates the tactile logbook into a refined editorial journal. Designed for Caretendy, it serves caregivers, families, and care coordinators who need a calm, trustworthy, and grounded space to record daily observations, schedules, and health notes. The interface avoids clinical sterility and high-contrast urgency, instead evoking the quiet authority of a well-bound paper ledger paired with modern digital clarity.

The aesthetic blends **Minimalism** with **Tactile** warmth. Generous whitespace, restrained warm stone surfaces, and crisp hairline rules establish an unhurried reading rhythm. Literary serif headlines (`Newsreader`) lend editorial gravitas to dates, summaries, and section headers, while crisp sans-serif body text (`Manrope`) ensures effortless legibility for dense care logs, timestamps, and form inputs.

## Colors

The palette is anchored in warm stone neutrals and a deeper sienna accent, operating exclusively in **light mode** to preserve the clarity and familiarity of paper.

- **Primary (`#A84B2A`):** A deep, grounded sienna used sparingly for primary actions, active navigation states, focus rings, and key status indicators.
- **Accent Surface (`#F6E7E0`):** A soft terracotta wash used for active chip backgrounds, selected logbook rows, and subtle callout banners.
- **Background (`#F6F4F0`):** A warm stone canvas that reduces eye strain compared to stark white and frames elevated white cards.
- **Surface (`#FFFFFF`) & Elevated (`#EFECE6`):** Crisp white cards sit atop the warm stone canvas, while `#EFECE6` distinguishes secondary containers, sidebars, and recessed input wells.
- **Text & Borders:** Primary ink (`#1F2421`) provides high-contrast readability without harsh pure black. Secondary text (`#5C615D`) handles metadata, timestamps, and helper copy. Hairline borders (`#EAE5DD`) define structure without visual noise.

## Typography

The typographic hierarchy pairs **Newsreader** for editorial headlines with **Manrope** for functional UI, body copy, and metadata.

- **Headlines (`Newsreader`):** Used for page titles, daily logbook date headers, and empty-state prompts. Slight negative tracking tightens the serif forms for a composed, literary presence. On mobile viewports, `headline-lg` scales down to `headline-lg-mobile` (28px) to prevent awkward wrapping.
- **Body & UI (`Manrope`):** Used for all care notes, form labels, timestamps, and navigation. Generous line heights (`1.5x` to `1.57x`) ensure multi-line journal entries remain comfortable to scan.
- **Labels (`Manrope`):** Uppercase or semibold small labels (`label-sm`, `label-md`) with subtle positive tracking distinguish metadata, category tags, and table headers from narrative text. Use tabular numerals (`font-variant-numeric: tabular-nums`) for all timestamps, medication dosages, and vital signs.

## Layout & Spacing

This design system uses a **12-column fluid grid** on desktop and tablet, collapsing to a **4-column fluid grid** on mobile, with a maximum reading container width of `1120px` to preserve editorial line lengths.

- **Desktop (`>= 1024px`):** 12 columns with `1rem` (16px) gutters and `2rem` (32px) outer canvas margins. Logbook timelines and primary reading panes typically span 8 columns, leaving 4 columns for contextual summaries or quick-entry sidebars.
- **Tablet (`768px – 1023px`):** 8 columns with `1rem` gutters and `1.5rem` (24px) outer margins. Sidebars stack below the primary timeline or collapse into slide-over drawers.
- **Mobile (`< 768px`):** 4 columns with `1rem` gutters and `1rem` outer margins. All multi-column cards stack vertically into a single-column stream.

Component padding and vertical rhythm strictly follow the `space-*` scale: `space-sm` (8px) for tight label-to-input pairings, `space-md` (16px) for standard card padding and list gaps, and `space-lg` (24px) to `space-xl` (32px) to separate distinct daily logbook sections.

## Elevation & Depth

Visual hierarchy relies on **tonal layers** and **low-contrast outlines** rather than heavy drop shadows, reinforcing the flat, tactile quality of paper on a desk.

- **Base Canvas (`#F6F4F0`):** The warm stone background sits at the lowest elevation.
- **Primary Surface (`#FFFFFF`):** Cards, logbook entries, and modals sit directly on the canvas, separated by a crisp `1px solid #EAE5DD` hairline border.
- **Recessed & Elevated Tiers (`#EFECE6`):** Used for secondary panels, grouped table headers, and inactive input backgrounds to create subtle depth without shadows.
- **Interactive Lift:** Floating elements such as dropdown menus, popovers, and sticky action bars use a barely perceptible ambient shadow (`0 4px 16px rgba(31, 36, 33, 0.06)`) paired with a `1px solid #EAE5DD` border to separate them cleanly from scrolling content.

## Shapes

This design system uses a **Soft (`1`)** roundedness level. Sharp corners feel overly clinical, while pill-shaped containers feel too casual for a care logbook.

- **Default (`0.25rem` / 4px):** Applied to buttons, input fields, checkboxes, and small badges, giving them a crisp, tailored edge.
- **Medium (`0.5rem` / 8px, `rounded-lg`):** Applied to standard cards, logbook entry containers, and dropdown menus.
- **Large (`0.75rem` / 12px, `rounded-xl`):** Reserved for large modal dialogs, hero summary panels, and bottom sheets.

## Components

All components share the `0.25rem`–`0.5rem` shape language, hairline `#EAE5DD` borders, and restrained `#A84B2A` sienna accents.

- **Buttons:**
  - *Primary:* Solid `#A84B2A` fill with `#FFFFFF` label (`label-lg`), `0.25rem` radius, and `0.5rem 1rem` padding. Hover darkens slightly to `#8E3E22`.
  - *Secondary:* `#FFFFFF` fill with `1px solid #EAE5DD` border and `#1F2421` text. Hover shifts background to `#EFECE6`.
  - *Ghost:* Transparent background with `#5C615D` text; hover reveals `#EFECE6` fill.
- **Chips & Tags:**
  - Used for care categories (e.g., *Medication*, *Vitals*, *Meal*). Default state uses `#EFECE6` fill with `#5C615D` text (`label-md`). Active or selected chips use `#F6E7E0` (Accent Surface) with `#A84B2A` text and a `1px solid #A84B2A` border.
- **Input Fields:**
  - `#FFFFFF` background, `1px solid #EAE5DD` border, `0.25rem` radius, and `0.625rem 0.75rem` padding. Focus state transitions the border to `#A84B2A` with a subtle `2px` `#F6E7E0` outer ring. Labels sit above inputs in `label-md` (`#1F2421`).
- **Checkboxes & Radio Buttons:**
  - `18px` × `18px` with `0.25rem` radius (checkbox) or full circle (radio), `1.5px solid #5C615D` border. Checked state fills with `#A84B2A` and a crisp `#FFFFFF` checkmark or inner dot.
- **Cards & Logbook Entries:**
  - `#FFFFFF` surface, `1px solid #EAE5DD` border, `0.5rem` radius, and `space-md` (16px) or `space-lg` (24px) internal padding. Daily log entries pair a `Newsreader` date/title header with `Manrope` body copy and right-aligned tabular timestamps in `#5C615D`.
- **Lists:**
  - Separated by `1px solid #EAE5DD` horizontal dividers rather than alternating zebra stripes. Interactive list rows highlight with `#EFECE6` on hover and `#F6E7E0` when selected.