---
name: Caretendy
colors:
  surface: '#fbfbe5'
  surface-dim: '#dbdbc7'
  surface-bright: '#fbfbe5'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f5e0'
  surface-container: '#efefda'
  surface-container-high: '#e9e9d5'
  surface-container-highest: '#e4e4cf'
  on-surface: '#1b1d10'
  on-surface-variant: '#46464d'
  inverse-surface: '#303224'
  inverse-on-surface: '#f2f2dd'
  outline: '#76767e'
  outline-variant: '#c7c6ce'
  surface-tint: '#575d78'
  primary: '#1a2138'
  on-primary: '#ffffff'
  primary-container: '#30364f'
  on-primary-container: '#999fbd'
  inverse-primary: '#c0c5e4'
  secondary: '#536069'
  on-secondary: '#ffffff'
  secondary-container: '#d6e4ef'
  on-secondary-container: '#59666f'
  tertiary: '#25220f'
  on-tertiary: '#ffffff'
  tertiary-container: '#3b3723'
  on-tertiary-container: '#a7a085'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dce1ff'
  primary-fixed-dim: '#c0c5e4'
  on-primary-fixed: '#141a32'
  on-primary-fixed-variant: '#40465f'
  secondary-fixed: '#d6e4ef'
  secondary-fixed-dim: '#bac8d3'
  on-secondary-fixed: '#101d25'
  on-secondary-fixed-variant: '#3b4951'
  tertiary-fixed: '#ebe2c5'
  tertiary-fixed-dim: '#cec7aa'
  on-tertiary-fixed: '#1f1c0a'
  on-tertiary-fixed-variant: '#4b4731'
  background: '#fbfbe5'
  on-background: '#1b1d10'
  surface-variant: '#e4e4cf'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.015em
  headline-lg:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.005em
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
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
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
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
    letterSpacing: 0.02em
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

This design system establishes a calm, trustworthy, and approachable visual language for an Android care-management mobile application. Designed for individuals managing daily tasks, schedules, and caregiving responsibilities, the interface balances functional clarity with emotional warmth—reducing cognitive load while offering gentle encouragement.

The aesthetic blends **Modern Minimalism** with **Soft Colorful Illustrations**:
- **Modern Minimalism:** Generous whitespace, a restrained 4-color neutral-and-slate palette, crisp `Inter` typography, and uncluttered card layouts keep critical task information immediately scannable.
- **Soft Colorful Illustrations:** Warm, friendly spot illustrations and category visuals soften the utilitarian structure, adding human warmth without competing with primary actions or status indicators.

## Colors

The light-theme palette pairs a grounded slate primary with warm, organic neutrals to create a soothing, paper-like canvas:

- **Primary — Deep Slate (`#30364F`):** Used for primary brand moments, filled action buttons, active navigation states, and primary headings. Provides high contrast and authority.
- **Secondary — Soft Blue Gray (`#ACBAC4`):** Used for secondary surfaces, supporting UI containers, inactive icons, and subtle dividers.
- **Tertiary — Warm Sand (`#E1D9BC`):** Used for featured highlights, selected category surfaces, and gentle callout banners.
- **Neutral — Soft Ivory (`#F0F0DB`):** The main light-theme app background and warm neutral surface, eliminating harsh clinical glare.
- **Supporting Card Surface — Pure White (`#FFFFFF`):** Used for elevated task cards, input fields, and modal sheets to create crisp separation against the Soft Ivory canvas.

### Semantic Status Colors
Status indicators use restrained, low-saturation tones that harmonize with the warm palette:
- **Overdue:** Muted Red (`#B85C5C` text/icon on `#F9ECEC` tint)
- **Due Today:** Warm Amber (`#B58338` text/icon on `#FDF5E6` tint)
- **Upcoming:** Muted Blue-Gray (`#5E7382` text/icon on `#EDF1F4` tint)
- **Completed:** Muted Green (`#4F7A5A` text/icon on `#ECF3EE` tint)

## Typography

`Inter` is used across all typographic roles—headlines, body copy, and UI labels—to maintain a clean, systematic, and highly legible Android experience. Its tall x-height and open apertures ensure effortless scanning on mobile screens, even at smaller label sizes.

- **Hierarchy:** Headings use SemiBold (`600`) or Bold (`700`) weights in Deep Slate (`#30364F`) to anchor each screen. Body text uses Regular (`400`) for comfortable reading, while interactive labels and status badges use Medium (`500`) with subtle positive tracking.
- **Responsive Scaling:** On compact mobile viewports, `display-lg-mobile` (`28px`) replaces `display-lg` (`36px`) to prevent awkward line wrapping while preserving clear visual hierarchy.

## Layout & Spacing

The layout follows a **4dp (`0.25rem`) spacing rhythm** on a **fluid grid** tailored for Android mobile viewports.

- **Mobile (Compact, < 600dp):** A 4-column fluid grid with `16dp` (`1rem`) outer margins and `16dp` (`1rem`) gutters. Task cards and list items span all 4 columns, while quick-action tiles or category chips may sit in 2-column pairs.
- **Tablet & Foldable (Medium/Expanded, ≥ 600dp):** Expands to an 8-column or 12-column fluid grid with `24dp` (`1.5rem`) outer margins and `16dp` (`1rem`) gutters, allowing master-detail views or multi-column card grids without stretching line lengths beyond comfortable reading widths.
- **Component Rhythm:** Internal card padding uses `space-md` (`16dp`), vertical gaps between stacked cards use `space-sm` (`8dp`) to `space-md` (`16dp`), and major section breaks use `space-lg` (`24dp`) or `space-xl` (`32dp`).

## Elevation & Depth

Hierarchy is communicated primarily through **tonal surface layering** and **subtle low-contrast outlines**, paired with minimal ambient shadows:

- **Tonal Layers:** The Soft Ivory (`#F0F0DB`) background acts as the base canvas. Interactive cards and input containers sit on Pure White (`#FFFFFF`), while secondary or selected states use Soft Blue Gray (`#ACBAC4`) or Warm Sand (`#E1D9BC`).
- **Subtle Borders:** Cards and inputs use a crisp `1dp` border in a low-opacity Soft Blue Gray (`rgba(172, 186, 196, 0.45)`) to define edges cleanly without visual heaviness.
- **Minimal Shadows:** Floating elements (such as primary FABs, bottom navigation bars, or modal bottom sheets) use a soft, diffused shadow tinted with Deep Slate (`0px 4px 12px rgba(48, 54, 79, 0.08)`) rather than harsh black drop shadows.

## Shapes

A **moderate roundedness (`2`)** gives the interface a friendly, approachable Android feel while remaining structured and modern:

- **Default (`0.5rem` / `8dp`):** Applied to input fields, compact buttons, and smaller utility containers.
- **Large (`1rem` / `16dp`):** Applied to task cards, featured highlight banners, and dialog containers.
- **Extra Large (`1.5rem` / `24dp`):** Applied to bottom sheets, modals, and pill-style filter chips.

## Components

- **Buttons:**
  - *Primary:* Filled Deep Slate (`#30364F`) with White (`#FFFFFF`) `label-lg` text, `8dp` corner radius, and `48dp` minimum touch target height.
  - *Secondary:* Outlined with `1dp` Soft Blue Gray (`#ACBAC4`) border and Deep Slate (`#30364F`) text on a transparent or White surface.
  - *Text / Ghost:* Deep Slate (`#30364F`) `label-lg` text with `12dp` horizontal padding.
- **Chips:**
  - Filter and category chips use a `24dp` pill radius. Unselected chips sit on White (`#FFFFFF`) with a subtle Soft Blue Gray border; selected chips transition to Warm Sand (`#E1D9BC`) with Deep Slate (`#30364F`) text.
- **Cards:**
  - Pure White (`#FFFFFF`) surface, `16dp` corner radius, `16dp` internal padding, and a `1dp` subtle border (`rgba(172, 186, 196, 0.45)`). Featured summary cards may use Warm Sand (`#E1D9BC`) with a soft illustration.
- **Lists:**
  - Clean vertical stacks with `8dp`–`12dp` gaps. Each row pairs a leading icon or checkbox with `title-md` primary text and `body-sm` metadata, separated by `1dp` Soft Blue Gray dividers at 30% opacity.
- **Checkboxes & Radio Buttons:**
  - `20dp`–`24dp` controls with `2dp` Soft Blue Gray (`#ACBAC4`) borders when unchecked. Checked states fill with Deep Slate (`#30364F`) and a crisp White (`#FFFFFF`) checkmark or inner dot.
- **Input Fields:**
  - Pure White (`#FFFFFF`) background, `8dp` corner radius, `1dp` Soft Blue Gray (`#ACBAC4`) border, and `16dp` horizontal padding. Focused states highlight the border in Deep Slate (`#30364F`) at `2dp` thickness.
- **Status Badges:**
  - Compact `6dp`–`8dp` rounded pills using `label-sm` typography and the restrained semantic palette (Overdue, Due Today, Upcoming, Completed) for instant scannability.
- **Bottom Navigation Bar:**
  - Pure White (`#FFFFFF`) surface with a subtle top border and minimal Deep Slate-tinted shadow. Active destinations use Deep Slate (`#30364F`) icons and `label-sm` text; inactive destinations use Soft Blue Gray (`#ACBAC4`).