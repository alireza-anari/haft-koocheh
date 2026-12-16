extends SceneTree
## Regression coverage for fixed-step physics interpolation and render-follow math.

const SLICE := preload("res://scenes/gameplay/bazaar_vertical_slice.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true

func _run() -> void:
	if not _expect(
		bool(ProjectSettings.get_setting("physics/common/physics_interpolation", false)),
		"Physics interpolation must be enabled in the project settings."
	):
		return
	if not _expect(
		Engine.physics_ticks_per_second == 60,
		"Gameplay physics must remain deterministic at 60 ticks per second."
	):
		return

	var game := SLICE.instantiate()
	root.add_child(game)
	await process_frame
	var level: Variant = game.get_node("Level")
	var guard := 0
	while (not is_instance_valid(level.active_player) or level.run_state != &"RUNNING") and guard < 180:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING", "Bazaar level did not enter RUNNING"):
		return

	var player: CharacterBody2D = level.active_player
	if not _expect(
		player.is_physics_interpolated_and_enabled(),
		"Player branch must inherit enabled physics interpolation."
	):
		return

	var world: Node = level.world
	if not _expect(
		world.has_method("_update_render_follow") and world.has_method("reset_render_follow"),
		"Bazaar render-follow interpolation helpers are missing."
	):
		return

	world.set("previous_player_x", 100.0)
	world.set("current_player_x", 200.0)
	world.call("_update_render_follow", 0.25)
	if not _expect(
		is_equal_approx(float(world.get("render_player_x")), 125.0),
		"Render-follow position must interpolate between physics snapshots."
	):
		return
	if not _expect(
		is_equal_approx(float(world.get("camera_x")), -155.0),
		"Drawn scenery camera must follow the interpolated player position."
	):
		return

	world.call("_update_render_follow", 0.75)
	if not _expect(
		is_equal_approx(float(world.get("render_player_x")), 175.0),
		"Render-follow interpolation must respect the current frame fraction."
	):
		return

	player.configure(Vector2(3700.0, 550.0), 1000.0)
	world.call("reset_render_follow")
	if not _expect(
		is_equal_approx(float(world.get("previous_player_x")), 3700.0)
		and is_equal_approx(float(world.get("current_player_x")), 3700.0)
		and is_equal_approx(float(world.get("render_player_x")), 3700.0),
		"Restart/checkpoint placement must reset both render-follow snapshots."
	):
		return
	if not _expect(
		is_equal_approx(float(world.get("camera_x")), 3420.0),
		"Camera offset must be recalculated immediately after a teleport."
	):
		return
	if not _expect(
		player.is_physics_interpolated_and_enabled(),
		"Player interpolation must remain enabled after configure/teleport."
	):
		return

	print("PASS: fixed 60 Hz physics, player interpolation, smooth render-follow and teleport reset")
	game.queue_free()
	await process_frame
	quit(0)
