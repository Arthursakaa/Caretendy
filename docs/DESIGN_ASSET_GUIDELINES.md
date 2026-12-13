# Design & Asset Guidelines — Caretendy

## 1. Purpose
This document governs how Caretendy's UI, interaction details, icons, illustrations, app icon, and motion assets are designed and implemented. It complements `BRAND_GUIDELINES.md` and `DESIGN_SYSTEM.md`; it does not replace them.

## 2. Approved art direction
- Product: universal personal asset maintenance tracker.
- Direction: Modern Minimal.
- Mood: Professional, Calm, Premium, approachable.
- Palette: approved Deep Slate / Soft Blue Gray / Warm Sand / Soft Ivory brand colors. Use Light Slate & Porcelain and Dark Warm Slate semantic tokens from `DESIGN_SYSTEM.md`.
- Visual principle: clarity before decoration; useful density without clutter; refined typography and spacing; restrained accents.
- The product must feel like a thoughtful personal companion, not an enterprise inventory dashboard or a generic finance app.

## 3. Design from context, not templates
For each screen, first define: user goal, most important information, primary action, secondary actions, decision points, data density, and all UI states. Choose layout patterns based on the task. Do not reuse the same card stack on every screen. Use lists, sections, compact summaries, timelines, forms, and charts only where they fit the content.

Every component must answer at least one question: what information does it communicate, what action does it enable, or what state does it explain? Remove elements that do none of these.

## 4. Anti-AI-slop quality gate
Reject or redesign choices that look interchangeable with a random AI-generated SaaS/mobile template. Specifically avoid: 
- purple/blue gradient backgrounds or glows unrelated to the brand;
- glassmorphism, blur panels, decorative blobs, excessive shadows;
- nested cards and card grids used as the default structure;
- oversized pill buttons/chips everywhere;
- random badge proliferation and meaningless status colors;
- emoji in place of a coherent icon system;
- generic 3D illustrations, random stock photos, fake charts, fake testimonials, or invented data;
- inconsistent corner radii, icon weights, spacing, typography, or component behavior;
- animation added only to make the screen appear more impressive.

Do not interpret anti-slop as a demand for extreme or unusual design. A restrained, product-specific interface is preferred over novelty. Preserve the approved brand identity.

## 5. Interaction design
- Define behavior for idle, pressed, focused, disabled, loading, success, and error states as relevant.
- Buttons must perform the advertised action. A save action must wait for API confirmation before showing success.
- Use inline validation near the field and explain how to correct errors.
- Use confirmation for destructive actions.
- Use bottom sheets/dialogs only when they suit the task; avoid stacking modals.
- Use haptics only for meaningful confirmation and only if it improves feedback.
- Motion should communicate hierarchy, continuity, or state. Keep transitions short and consistent; avoid loops and attention-grabbing animation. Respect reduced-motion preferences where practical.
- Design empty states with a helpful explanation and a relevant next action, not decorative filler.

## 6. Asset strategy
### Icons
- Prefer a single coherent vector icon family (for example Material Symbols or Lucide) and use one consistent stroke/fill approach.
- Use semantic, recognizable symbols. Avoid mixing emoji, filled glyphs, outline SVGs, and unrelated icon packs.
- Maintain consistent optical size, stroke weight, alignment, and touch target.
- Do not create a bespoke icon when a standard icon clearly communicates the meaning.

### Category visuals
- The asset categories cover many unrelated belongings. Prefer consistent simple category icons over photorealistic category illustrations.
- If custom category illustrations are later approved, use one art direction, palette, lighting, perspective, and level of detail across the complete set. Do not mix styles.

### Photography and user assets
- Asset photos are optional/post-MVP unless the product owner approves them. Do not invent a photo-upload flow as part of MVP.
- Do not use random stock photography as decoration. Use photography only when it helps identify a user's real asset or supports an explicitly approved portfolio presentation.

### App icon and brand mark
- The app icon must be legible at small Android launcher sizes and in monochrome where applicable.
- Prefer a distinctive geometric Caretendy mark that hints at care/continuity; avoid literal wrench, house, car, or generic checkmark-in-a-rounded-square clichés.
- Prepare adaptive icon foreground/background assets and test safe zones on Android launchers.

### Motion and animation assets
- Prefer native Flutter animations for simple transitions and state changes.
- Use Lottie or Rive only when a concrete interaction or illustration requires them and the asset is optimized, licensed, and tested on Android.
- Avoid heavy animation libraries for simple opacity/slide/scale transitions.

## 7. Flutter asset and interaction libraries
Evaluate these only when a real screen or asset needs them; they are not a mandatory install list:
- Flutter built-in Material icons / Material Symbols: first choice for standard interface icons; no extra icon package is required for the built-in set.
- `flutter_svg`: use when Caretendy has approved custom SVG marks, illustrations, or vector assets. Keep SVGs optimized and provide semantic labels where appropriate.
- Flutter's built-in animation widgets and `AnimationController`: first choice for simple transitions and state feedback.
- `flutter_animate`: optional convenience API for small, purposeful effects; check current maintenance and SDK compatibility before adoption.
- `lottie` or `rive`: optional for a genuinely useful, custom animated asset or interactive illustration; do not add both by default, and review runtime size, performance, licensing, and asset provenance.
- `fl_chart`: optional for expense insights when a chart communicates information better than a clear summary or list.

Avoid introducing an icon package merely to access a few icons. Avoid shipping animation runtimes for a one-off fade or slide.

## 8. Asset sourcing, licensing, and provenance
- Prefer original vector assets or permissively licensed assets with clear terms.
- Record asset name, source URL, author, license, date obtained, and modifications in `ASSET_CREDITS.md`.
- Do not scrape, copy, or ship paid/copyrighted artwork without permission.
- Do not use AI-generated assets as a substitute for coherent art direction. If AI artwork is explicitly approved, create a consistent asset brief and manually review every output for anatomy, geometry, legibility, artifacts, and consistency.
- Optimize raster dimensions and file size; avoid shipping huge source images when a compressed export is sufficient.

## 9. Visual QA workflow
For each substantial screen: 1) review the user journey; 2) define layout hierarchy and component states; 3) implement using tokens; 4) run the Android app; 5) inspect screenshots at compact and larger phone sizes; 6) check light and dark themes; 7) test actual taps, keyboard, scrolling, and back behavior; 8) run TalkBack/contrast/text-scale checks; 9) perform anti-slop review; 10) fix issues before calling the screen complete.

A screenshot alone is not proof of functional interaction. A successful build alone is not proof of good design.

## 10. Design review checklist
- [ ] Screen has one clear primary purpose and action.
- [ ] Layout is specific to the user's task, not a generic template.
- [ ] Approved brand colors and Light Slate & Porcelain / Dark Warm Slate semantic tokens are used consistently.
- [ ] Typography and spacing establish clear hierarchy.
- [ ] Icons belong to one consistent family.
- [ ] No decorative element competes with content.
- [ ] All visible controls work and provide feedback.
- [ ] Loading, empty, error, and populated states are handled.
- [ ] Light/dark contrast, large text, and TalkBack are checked.
- [ ] Screen has been inspected on a running Android build.
- [ ] Asset provenance and licenses are recorded.
