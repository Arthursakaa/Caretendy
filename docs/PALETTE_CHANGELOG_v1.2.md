# Caretendy Palette Changelog — v1.2

## Why this update exists
The previous documentation still contained the older Slate & Porcelain light/dark palette. The approved brand palette and the later Warm Slate Dark Theme refinement were not reflected consistently. This update aligns the engineering documentation with the latest design decisions.

## Approved core brand palette
- Deep Slate: `#30364F`
- Soft Blue Gray: `#ACBAC4`
- Warm Sand: `#E1D9BC`
- Soft Ivory: `#F0F0DB`

## Theme direction
- Light Theme: warm Slate & Porcelain; retain the approved Stitch Light Theme composition.
- Dark Theme: Warm Slate, with charcoal background and layered surfaces. Avoid a monochromatic navy appearance.

## Dark Warm Slate tokens
- Background: `#191B23`
- Surface: `#242731`
- Elevated Surface: `#2D303B`
- High Surface: `#393A43`
- Warm Surface: `#3C3A34`
- Brand Deep Slate: `#30364F`
- Text Primary: `#F0F0DB`
- Text Secondary: `#ACBAC4`
- Warm Accent: `#E1D9BC`
- Border: `#50535E`

## Superseded tokens
The previous Dark Theme set (`#171D24`, `#202832`, `#E8EDF0`, `#91A8B8`, `#D2A574`, `#35414C`) is superseded for new implementation work.

## Implementation notes
- Treat `BRAND_GUIDELINES.md` and `DESIGN_SYSTEM.md` as the source of truth.
- Do not recolor the approved Light Theme by guessing; use the four approved brand colors and current Stitch reference.
- Use semantic color roles in Flutter, not raw hex values throughout feature widgets.
- Contrast-test every real foreground/background pair before claiming WCAG compliance.
- This palette update does not authorize layout or UX redesign.
