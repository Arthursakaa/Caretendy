---
name: Warm Espresso Logbook
colors:
  surface: '#151311'
  surface-dim: '#151311'
  surface-bright: '#3c3936'
  surface-container-lowest: '#100e0c'
  surface-container-low: '#1d1b19'
  surface-container: '#211f1d'
  surface-container-high: '#2c2927'
  surface-container-highest: '#373432'
  on-surface: '#e8e1dd'
  on-surface-variant: '#e1bfb6'
  inverse-surface: '#e8e1dd'
  inverse-on-surface: '#33302e'
  outline: '#a88a82'
  outline-variant: '#59413b'
  surface-tint: '#ffb5a0'
  primary: '#ffb5a0'
  on-primary: '#601400'
  primary-container: '#f1643b'
  on-primary-container: '#541100'
  inverse-primary: '#ad330c'
  secondary: '#cec5ba'
  on-secondary: '#353028'
  secondary-container: '#4e4840'
  on-secondary-container: '#c0b7ad'
  tertiary: '#67d3fd'
  on-tertiary: '#003545'
  tertiary-container: '#1b9cc4'
  on-tertiary-container: '#002e3c'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdbd1'
  primary-fixed-dim: '#ffb5a0'
  on-primary-fixed: '#3b0900'
  on-primary-fixed-variant: '#872100'
  secondary-fixed: '#ebe1d6'
  secondary-fixed-dim: '#cec5ba'
  on-secondary-fixed: '#1f1b14'
  on-secondary-fixed-variant: '#4b463e'
  tertiary-fixed: '#bce9ff'
  tertiary-fixed-dim: '#67d3fd'
  on-tertiary-fixed: '#001f29'
  on-tertiary-fixed-variant: '#004d63'
  background: '#151311'
  on-background: '#e8e1dd'
  surface-variant: '#373432'
typography:
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Bricolage Grotesque
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Bricolage Grotesque
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 34px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Bricolage Grotesque
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 26px
  title-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Courier Prime
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Courier Prime
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Courier Prime
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Courier Prime
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 18px
    letterSpacing: 0.04em
  label-md:
    fontFamily: Courier Prime
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
    letterSpacing: 0.06em
  label-sm:
    fontFamily: Courier Prime
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.08em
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

This design system reimagines the tactile logbook through an **Experimental** lens, pairing sharp architectural edges with analog-inspired warmth. Designed for focused tracking, daily journaling, and structured record-keeping, it evokes the grounded presence of an ink-and-paper ledger resting on a dark espresso desk.

The visual language blends **Brutalism** (zero-radius geometry, crisp structural borders, monospaced data entries) with **Tactile** warmth (deep obsidian-espresso surfaces, terracotta accents, and high-contrast, ink-like typography). Users should feel a sense of calm precision, permanence, and deliberate craft.

## Colors

The palette is anchored in **dark mode**, built on warm espresso-obsidian neutrals that eliminate harsh digital glare while preserving crisp legibility.

- **Primary (`#E85D35`)**: A vibrant, kiln-fired terracotta used for primary actions, active states, and key logbook markers.
- **Secondary (`#A9A197`)**: A muted warm stone tone for secondary metadata, timestamps, and supporting labels.
- **Neutral (`#151311`)**: Deep espresso obsidian serving as the base canvas.
- **Surface Hierarchy**: Layered warm darks—`#1F1C19` for primary cards and log entries, `#292521` for elevated drawers or popovers, and `#332E29` for recessed input fields.
- **Borders & Text**: Hairline structural dividers use `#2E2A25`. Primary ink is `#F4EFE8` (warm bone white) for high-contrast reading without starkness.

## Typography

This design system pairs the expressive, architectural character of **Bricolage Grotesque** for headlines with the monospaced, literary precision of **Courier Prime** for body entries and labels.

- **Headlines (`Bricolage Grotesque`)**: Used for page titles, section headers, and key summary figures. Tight negative letter-spacing (`-0.01em` to `-0.02em`) gives large headers a dense, editorial presence.
- **Body & Entries (`Courier Prime`)**: Monospaced rhythm aligns dates, quantities, and log entries cleanly into vertical columns, reinforcing the analog ledger feel.
- **Labels (`Courier Prime`)**: Bold weight with wide uppercase tracking (`0.04em` to `0.08em`) distinguishes metadata, tags, and form labels from narrative text.
- **Responsive Scaling**: `headline-lg` steps down to `headline-lg-mobile` (`28px`) on viewports below `640px` to prevent awkward line wrapping on narrow screens.

## Layout & Spacing

The layout uses a **12-column fluid grid** with a disciplined `4px` (`0.25rem`) base unit, ensuring every logbook entry, border, and margin snaps cleanly to a predictable vertical and horizontal rhythm.

- **Mobile (`< 640px`)**: Single-column stack with `1rem` (`16px`) outer margins and `0.75rem` (`12px`) gutters.
- **Tablet (`640px – 1024px`)**: 8-column grid with `1.5rem` (`24px`) margins and `1rem` (`16px`) gutters. Primary log feeds span 6 columns, leaving 2 columns for contextual metadata or filters.
- **Desktop (`> 1024px`)**: Full 12-column grid with `2rem` (`32px`) margins and `1rem` (`16px`) gutters, capped at a `1280px` max-width container to preserve comfortable reading line lengths for monospaced text.

## Elevation & Depth

Hierarchy in this design system is conveyed through **tonal layers** and **low-contrast structural outlines** rather than drop shadows.

- **Tonal Stacking**: The base canvas (`#151311`) recedes behind primary content surfaces (`#1F1C19`), which sit below elevated panels and modals (`#292521`).
- **Crisp Borders**: Every surface tier is delineated by a `1px` solid border in `#2E2A25`, creating sharp architectural separation without visual clutter.
- **Focus & Active States**: Interactive focus replaces shadows with a `1px` or `2px` solid `#E85D35` outline, maintaining the flat, tactile ledger aesthetic.

## Shapes

This design system enforces **0px roundedness** across all components—buttons, cards, inputs, chips, and modals. Sharp, architectural 90-degree corners reinforce the analog logbook and brutalist grid aesthetic, ensuring every element aligns flush with its surrounding borders.

## Components

- **Buttons**: Sharp `0px` corners with `Courier Prime` bold uppercase labels. Primary buttons use `#E85D35` fill with `#151311` text; secondary buttons use `#1F1C19` fill with a `1px` `#2E2A25` border and `#F4EFE8` text.
- **Chips & Tags**: Rectangular `0px` badges with `1px` `#2E2A25` borders, `space-xs` vertical padding, and `space-sm` horizontal padding. Active filter chips invert to a `#35251E` terracotta-tinted surface with `#E85D35` text and border.
- **Lists & Log Entries**: Full-width rows separated by `1px` horizontal `#2E2A25` dividers. Monospaced timestamps align left in `#A9A197`, while entry titles and notes sit in `#F4EFE8`.
- **Checkboxes & Radio Buttons**: Sharp `0px` square or diamond-cut controls with `1px` `#A9A197` borders. Checked states fill with `#E85D35` and display a crisp `#151311` checkmark.
- **Input Fields**: Recessed `#332E29` background with a `1px` `#2E2A25` border and `0px` radius. Focus states transition the border to `#E85D35` without outer glow.
- **Cards**: `#1F1C19` surface with `1px` `#2E2A25` border and `space-md` internal padding, housing `Bricolage Grotesque` headers and `Courier Prime` body content.