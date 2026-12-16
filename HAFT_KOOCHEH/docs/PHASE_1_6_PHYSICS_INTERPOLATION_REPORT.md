# Phase 1.6 — Physics interpolation and movement presentation

Status: implementation committed on `phase-1.6-physics-interpolation`; CI verification is pending. Android device verification remains pending.

## Root cause found

The canonical PlayerController already simulated movement on a fixed 60 Hz physics step. The visible Bazaar world had a separate render path, however: `market.gd` read the raw `Player.position.x` in `_process()` to position its hand-drawn scenery, and read the same raw position again for the floor shadow. Those values only changed on physics ticks. The player body could therefore be rendered between physics ticks while the custom-drawn world and shadow still advanced in discrete 60 Hz steps.

The first fix is not to change gravity, jump velocity, movement speed, collision geometry, or the physics tick rate. It is to make the render-only world follow the same interpolation fraction as the player.

## Changes

- Enabled Godot's `physics/common/physics_interpolation` project setting.
- Preserved the deterministic 60 Hz physics tick.
- Called `reset_physics_interpolation()` immediately after PlayerController places the body during `configure()`, preventing interpolation across a spawn/checkpoint teleport.
- Captured the Player's previous and current physics X positions in BazaarWorld's `_physics_process()`. The world uses physics-process priority 1 so the PlayerController (priority 0) completes its movement first.
- Blended those two snapshots with `Engine.get_physics_interpolation_fraction()` in `_process()`.
- Used the resulting render X for the manually drawn scenery camera and floor shadow.
- Used the same render X for the HUD progress bar. Checkpoint thresholds continue to use the authoritative physics position so render timing cannot alter gameplay decisions.
- Added a Godot regression test for the 60 Hz contract, interpolation enablement, render-follow interpolation math, and render-follow reset after teleport.
- Added static guards for the interpolation project setting, Player reset call, and Bazaar render-follow wiring.

## Preserved gameplay contract

No changes were made to run speed (280 px/s), gravity (1200 px/s²), jump velocity (-480 px/s), collider dimensions (32×48), coyote time (0.08 s), jump buffer (0.10 s), obstacle placement, or the 60 Hz simulation rate.

## Verification gates

| Gate | Status |
|---|---|
| Regression test fails before implementation | Confirmed in CI run 25: the test reported that physics interpolation was disabled |
| Static inventory and documentation validation | Passed in the red-phase CI run after test inventory was updated |
| Godot 4.7.2 import and Bazaar full-route regression | Passed in the red-phase run before the new interpolation test stopped the workflow |
| Physics interpolation regression after implementation | Pending |
| Android Debug APK export after implementation | Pending |
| Rendered visual QA at 30/60/90/120 FPS | Pending |
| Physical Samsung A16 touch and frame-pacing QA | Pending |

## Engine references

- [Godot 4.7 physics interpolation quick start](https://docs.godotengine.org/en/4.7/tutorials/physics/interpolation/physics_interpolation_quick_start_guide.html)
- [Godot 4.7 2D and 3D interpolation notes](https://docs.godotengine.org/en/4.7/tutorials/physics/interpolation/2d_and_3d_physics_interpolation.html)

Headless tests can prove the configuration and interpolation math, but they cannot certify perceived smoothness on a physical Android display. That remains an explicit device QA gate.
