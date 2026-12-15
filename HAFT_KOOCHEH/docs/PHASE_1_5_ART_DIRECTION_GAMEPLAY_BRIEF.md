# HAFT KOOCHEH — Phase 1.5 Art Direction & Vertical Slice Brief

Status: ACTIVE DESIGN BASELINE — implementation and device QA still pending.
Branch: phase-1.5-art-direction-gameplay
Base: main (canonical phase 1.3). Phase 1.4 remains separate/deferred and is not silently marked complete.

## 1. Product decision

This phase develops the real HAFT KOOCHEH project in `HAFT_KOOCHEH/`. The standalone Bazaar Rush experiments are not the product baseline and must not be copied over as a replacement.

The target is a premium-feeling 2D/2.5D Persian fantasy auto-runner for Android:
- Godot 4.7.2 Standard, typed GDScript.
- Landscape 1280x720 logical canvas; Compatibility renderer.
- 60 Hz physics; performance target is stable 60 FPS on Samsung Galaxy A16 4G, to be measured rather than assumed.
- Offline, no account, no network service.
- Auto-run to the right and one-tap fixed jump. No double-jump, slide, combat, shield, boss, speed ramp, random generation, or extra controls in this MVP. These contradict the approved movement/GDD contracts.
- Preserve the canonical Player, LevelController, collision/failure/restart behavior, Coin/ScoreManager contracts and regression tests. Do not rewrite stable systems for visual polish.

## 2. Art direction — “Persian storybook cinema”

The game should feel like a hand-painted animated feature translated into a responsive side-scroller: crafted, warm, magical, tactile and unmistakably Persian. It must not look like generic mobile clip-art, flat emoji art, a child’s worksheet, or a photobashed screenshot.

### Visual pillars
1. Architectural authenticity: brick iwans, muqarnas-inspired transitions, turquoise and lapis tilework, carved wood, copper lamps, woven kilims, glazed pottery, spice stalls and layered bazaar alleys. Avoid mixing unrelated regional motifs without a deliberate reason.
2. Cinematic light: late-afternoon amber key light, cool turquoise bounce, controlled volumetric shafts, subtle dust motes and warm lantern pools. Keep the gameplay plane readable.
3. Material richness: hand-painted texture variation, edge wear, textile weave, glazed ceramic highlights, hammered copper and stone bevels. Detail belongs mostly in background and large props, never on collision silhouettes.
4. Strong silhouette language: hero, coins, safe ground, solid obstacles and lethal hazards must remain identifiable at phone size and in peripheral vision.
5. Restrained magic: the lost-storybook premise appears through tiny luminous calligraphic particles and a restrained visual motif, not UI clutter or constant screen effects.

### Palette
- Deep lapis / night blue: structural shadow and distant depth.
- Turquoise: tilework and interactive accent.
- Warm ivory / parchment: UI surfaces and readable type.
- Burnished gold: collectible and reward feedback.
- Fired brick / muted terracotta: masonry and grounded warmth.
- Crimson scarf: hero recognition accent.
Use value contrast before hue contrast. Hazard color treatment must remain distinct from decorative red/gold.

## 3. Composition and depth

Build the scene as deliberate parallax layers, not one flattened background:
- Far: hazy skyline, domes, minarets and distant roofs; low contrast, slowest motion.
- Mid: bazaar arches, shop fronts, hanging textiles and lanterns; medium parallax.
- Near decor: occasional foreground silhouettes at screen edges only; never obscure hazard preview or hero.
- Gameplay plane: separate tileable ground/platform art with clean collision top edge.
- Gameplay props: obstacles/hazards have independent sprites and explicit collision geometry.
No decorative object may visually imply a safe surface where no collider exists, or hide a real collider.

Composition safe zones at 1280x720:
- Hero occupies a stable readable zone around 28–36% of viewport width.
- Forward warning space stays open to the right; gameplay hazard preview must be visible at least 0.8 s before the decision point, with 1.2 s for first-time teaching.
- HUD stays inside Android safe margins and does not overlap hero, coins, or hazard preview.
- No baked-in UI/text in environment artwork.

## 4. Hero character production spec

One original, consistent hero design. Do not change costume, proportions, face, scarf or palette between animations.
Required gameplay states:
- idle/ready: 4–6 frames, subtle breathing and scarf settle.
- run: 8–10-frame loop, clear foot contacts, opposing arm swing, body compression and scarf follow-through.
- jump: anticipation, take-off, ascent, apex, descent and landing recovery; use authored poses, not only vertical sprite translation.
- fall/death: readable short reaction that hands off to the existing failure state; do not make a lethal collision look like a successful landing.
- victory: short relief/celebration pose after the real finish trigger.
All frames share baseline, pivot, canvas dimensions and consistent lighting. Use alpha PNG; trim transparent padding while preserving a documented pivot. No AI-generated sprite sheet is accepted without frame-by-frame cleanup, consistent anatomy, and import/runtime inspection.

## 5. Animation and motion quality

- Physics remains authoritative at 60 Hz. Render interpolation may smooth presentation but must never alter collision truth.
- Use authored animation curves and eased secondary motion for scarf, cloth, lantern chains and ambient props.
- Avoid tweening the physics body as a substitute for CharacterBody2D movement.
- Camera follows with a damped horizontal lead; no continuous shake. Shake is reserved for rare, meaningful feedback and has a low-amplitude accessibility-safe setting.
- Landing feedback: short squash/stretch on the visual child only, dust puff, tiny camera impulse; collider remains unchanged.
- Jump input contract remains one press = one fixed jump. Existing coyote/buffer timings are preserved unless a separately approved movement change is tested.
- Coin pickup uses a brief scale/brightness response, a concise sound and a small HUD count animation. Do not flood the screen with particles.
- Effects must be pooled or short-lived and capped; no per-frame node creation.

## 6. Level design — Bazaar of Seven Colors

The market is one coherent, authored region with distinct sub-areas and a clear visual crescendo. The MVP's approved content is ten short, handcrafted, repeatable levels (bazaar_01 to bazaar_10), not a procedurally generated endless runner.

Pacing:
1. Arrival / visual promise: safe run, readable landmark, first optional coin line.
2. Teach: one obstacle type at a time with a safe preview.
3. Repeat with variation: same rule, altered spacing and coin placement.
4. Combine: obstacle + gap only after each has been taught separately.
5. Mastery: tighter but fair timing; retain the fixed movement model.
6. Story payoff: a strong bazaar gate / book-fragment visual and a short narrative sting. It is not a boss fight in this MVP.

Challenge quality comes from handcrafted timing, silhouette, anticipation, spacing and optional risk/reward coin paths—not surprise collisions, hidden hazards, random placement or unapproved mechanics. Every mandatory jump must be validated against the real player collider and movement constants. Coins remain optional and never gate completion.

## 7. UI and sound direction

UI should feel like a refined illustrated travel journal: parchment, restrained lapis framing, gold accent, clear Persian typography and right-to-left layout. Use a licensed Persian font with verified glyph coverage (ی/ک, نیم‌فاصله, Persian digits). Keep text short and large enough for a phone.

Required states: title/start, level select, gameplay HUD, pause, failure, success and audio settings. State changes must be driven by the existing gameplay lifecycle, not decorative mock buttons.

Audio: original or properly licensed Persian-inspired instrumental palette; restrained plucked strings, daf-like pulse and airy ambience. Separate music/SFX buses; short dry UI/coin/jump/landing cues. No sound should mask hazard cues. Music intensity may change at authored sub-area transitions, not every few seconds.

## 8. Technical and performance budgets (initial gates, to be measured)

- 60 Hz physics; target stable 60 FPS on the target handset in representative gameplay.
- Avoid unbounded particles, per-frame allocations, oversized full-screen transparent sprites and excessive simultaneous audio voices.
- Use atlas/sprite sheets only where they improve batching and workflow; keep source art clean and licensed.
- Backgrounds are layered and streamed/segmented only if profiling shows a need.
- Keep gameplay collision geometry simple and independent of artwork.
- Record APK size, peak memory, frame-time percentiles and thermal behavior on the actual A16. Do not claim 60 FPS from desktop or headless tests.

## 9. Acceptance gates

A visual feature is not complete because an image exists. Each gate requires project integration and evidence.

A. Art consistency: hero turnaround and animation sheets reviewed for anatomy, pivots, baseline and palette consistency.
B. Scene integration: real Godot scene imports without errors; no missing resources; no placeholder collision polygons.
C. Readability: capture at 1280x720 and phone-equivalent scale; every mandatory hazard is distinguishable and previewed.
D. Motion: run/jump/land cycles inspected at 30/60/120 render FPS while physics remains 60 Hz; no jitter, input duplication or collision drift.
E. Gameplay: all ten authored levels are completable without coins; every jump/hazard is tested; restart resets all attempt state.
F. UI/audio: all buttons work, Persian typography renders correctly, pause freezes gameplay/audio behavior as specified, volume settings persist.
G. Device: install and play on Samsung Galaxy A16 4G; capture frame-time, memory, input latency, audio and thermal evidence.
H. Delivery: source archive and debug APK share the same commit SHA; checksums, build metadata and QA report included.

## 10. Explicit exclusions and honesty rule

Do not introduce double jump, slide, hawk AI, boss fight, shield, combat, speed ramp, three-star economy, daily missions or extra collectibles in this MVP. Those appeared in disconnected experiments and are not in the approved GDD.

Never report an asset, animation, mechanic, APK, device test or performance result as complete unless it exists in the real repository/build and has evidence. Design concepts, generated concept art, static checks, Godot runtime tests, APK export and physical-device tests must be reported as different evidence levels.

## 11. Immediate implementation sequence

1. Audit phase-1.3 source tree and all existing tests; preserve canonical files.
2. Create and approve hero/environment visual target before producing a large asset batch.
3. Produce a small representative asset set: hero run/jump/land, ground kit, one arch/shop parallax set, coin, one obstacle and one hazard.
4. Integrate into a single real bazaar vertical-slice scene using existing gameplay systems.
5. Run Godot import/headless/graphical tests and visual captures; repair before scaling to ten levels.
6. Expand the approved visual kit and author the remaining bazaar levels.
7. Export and test on Samsung A16; do not call the phase complete before device evidence.

