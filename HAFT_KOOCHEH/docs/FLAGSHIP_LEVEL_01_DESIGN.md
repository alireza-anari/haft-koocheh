# Flagship Level 01 — The Book of Seven Colors

Status: implementation baseline for `product/flagship-bazaar-level-01`.
Engine: Godot 4.7.2 Standard; landscape 1280×720; compatibility renderer.
Core: auto-run to the right, one fixed-height tap jump, 60 Hz authoritative physics.

## Product promise

The first level must teach the player to read the world, not memorize arbitrary coordinates. It is a handcrafted rhythm-runner inspired by the clarity and escalating pattern language of precision platformers. It does not copy Geometry Dash's presentation or music. The Persian bazaar, its craft traditions, and the lost Book of Stories remain the game's identity.

Target clean-run duration: approximately 64 seconds at 280 px/s from x=160 to the finish at x=18,000. The target is a compact premium vertical slice, not a claim of AAA parity.

## Narrative arc

The Book of Stories has lost its pages inside the Bazaar of Seven Colors. The runner follows a trail of luminous calligraphic marks through three connected districts:
1. **The Brass Gate** — warm afternoon light; teach the language of a single jump, a gap, and a grounded low arch.
2. **The Carpet Arcade** — deeper indigo and turquoise; combine familiar patterns, introduce wider crate silhouettes and tighter but still readable sequences.
3. **The Archive Approach** — blue-hour light turning to dawn; use the complete learned vocabulary in a deliberate climax, then reveal the illuminated archive gate.

The three distant book landmarks are narrative set dressing only. They are not new collectibles and never obscure the collision lane. Checkpoint lanterns at x=6,100 and x=12,100 preserve the story and reduce repetition after a failure.

## Gameplay grammar

The level uses four readable obstacle languages:
- **Crates:** jump over a solid, clearly outlined obstacle.
- **Floor spikes:** jump over a lethal floor strip; the glow is warning, not decoration.
- **Gaps:** leave the ground and land beyond the visible far edge.
- **Low arches:** remain grounded; jumping into the hanging teeth is fatal.

A low arch is the deliberate counter-beat to the jump language. It must be previewed by its turquoise ground inlay and overhead silhouette. It is never placed immediately after an obstacle in a way that makes the previous jump unavoidable.

One jump request is used for each mandatory crate, floor hazard, and gap. The jump cue is authored at a fixed offset before the obstacle and drawn in the ground material. The full route is tested through the real PlayerController and collision shapes. No obstacle relies on a coin being collected to be survivable.

## Route inventory

| System | Count | Contract |
|---|---:|---|
| Mandatory jump cues | 34 | Strictly ordered; one per mandatory obstacle |
| Gaps | 12 | 50–120 px wide; clear far edge and landing margin |
| Crates | 12 | Two wider silhouettes; same collision authority |
| Floor hazards | 10 | Fixed lethal spikes |
| Low-arch no-jump passages | 6 | Grounded route; jumps are intentionally unsafe |
| Optional coins | 36 | 12 per act; never gate the finish |
| Acts | 3 | Brass Gate, Carpet Arcade, Archive Approach |
| Checkpoints | 2 | x=6,100 and x=12,100; bank 12 coins per completed act |

The flagship route contains **34 mandatory jump cues, 12 gaps, 12 crates, 10 floor hazards, 6 low-arch no-jump passages, 36 optional coins, and three acts**. The executable arrays in `scripts/gameplay/market.gd` are the source of truth.

## Authored beat map

All coordinates are world X positions. `JUMP_CUES` in `scripts/gameplay/market.gd` is the canonical take-off list; obstacle centers are approximately 110 px after their cue.

| Act | World range | Main pattern | Teaching / payoff |
|---|---:|---|---|
| I | 160–6,100 | crate → gap → low arch → spike → gap | establish jump, then teach the grounded counter-beat |
| II | 6,100–12,100 | alternating crate/gap/spike with two low arches | repeat the grammar with less empty runway and clear recovery zones |
| III | 12,100–18,000 | longer gap, wide crate, spike and arch combinations | mastery sequence; no new rule introduced in the finale |

The exact authored arrays are executable source data, not this table. If a cue changes, the full-route regression must change with it and prove the same route is completable.

## Fairness rules

- Every lethal silhouette must be visible before the player reaches the take-off decision.
- The player must have a grounded decision window at each jump cue; a new cue cannot arrive while the prior fixed jump is still airborne.
- A low arch is preceded by enough clear ground for a player who has just landed to remain grounded.
- Gap art must show both lips and the void; decorative texture must not look like safe ground.
- Coin lines reward clean arcs but never create a false mandatory route.
- The finish has a clean landing runway after the last gap.
- Failure feedback names the actual cause; restart returns to the last checkpoint without stale input or duplicate coins.

## Visual and audio direction

- Keep the gameplay plane high-contrast and uncluttered; parallax layers sit behind it.
- Far skyline moves slowest; arches and shop fronts move at medium parallax; hanging rugs sway subtly above the play lane.
- The story landmarks reveal the lost book in three stages without introducing a fake gameplay objective.
- Gold ground diamonds mean jump; turquoise bars mean stay grounded. Never reuse one color for both meanings.
- Music intensity changes by act; sound effects remain short and never mask the landing or hazard cue.
- Particles are capped and short-lived. No unbounded node creation is allowed in the frame loop.

## Acceptance gates

1. Static validators prove the route inventory and scene/resource references.
2. Godot 4.7.2 imports the project with no parse or missing-resource errors.
3. Headless full-route test executes all 34 cues, clears all 6 low arches, collects all 36 optional coins, crosses both checkpoints, and reaches the finish.
4. A negative test skips a mandatory cue and confirms the relevant obstacle causes failure.
5. A checkpoint restart proves coins before the checkpoint stay banked and the remaining route is still playable.
6. Rendered capture at 1280×720 confirms parallax, act lighting, landmark staging and hazard readability.
7. Physical Samsung Galaxy A16 4G QA measures frame pacing, input latency, heat and memory. This cannot be inferred from CI.
8. APK and source archive must be generated from the same commit, with SHA-256 and build metadata.

## Honest delivery rule

Passing headless tests proves code paths and route simulation, not that the level feels excellent. Art direction, rendered visual QA, real touch timing, device performance and player enjoyment are separate gates. The project is not called final until each gate has evidence.
