extends SceneTree
## Headless integration test for the first real Bazaar gameplay slice.

const SLICE := preload("res://scenes/gameplay/bazaar_vertical_slice.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := SLICE.instantiate()
	root.add_child(game)
	await process_frame
	var level: Variant = game.get_node("Level")
	var guard := 0
	while (not is_instance_valid(level.active_player) or level.run_state != &"RUNNING") and guard < 180:
		await physics_frame
		guard += 1
	assert(level.run_state == &"RUNNING", "Bazaar level did not enter RUNNING")
	var player: Variant = level.active_player
	assert(player.is_on_floor(), "Player did not settle on the market ground")

	var rig: Node = player.get_node("VisualRig")
	var animated := rig.get_child(0) as AnimatedSprite2D
	assert(animated != null, "Hero AnimatedSprite2D is missing")
	assert(animated.sprite_frames.get_frame_count(&"run") == 4, "Expected four authored run frames")
	assert(animated.sprite_frames.get_frame_count(&"jump") == 1, "Jump pose missing")
	assert(animated.sprite_frames.get_frame_count(&"land") == 1, "Landing pose missing")

	while player.global_position.x < 470.0 and level.run_state == &"RUNNING" and guard < 300:
		await physics_frame
		guard += 1
	assert(player.global_position.x >= 470.0, "Player did not reach first jump decision")
	player.request_jump()
	await physics_frame
	assert(player.velocity.y < 0.0, "Fixed jump request did not launch the player")

	var score_label: Label = game.get_node("HUD/ScoreLabel")
	while not score_label.text.contains("سکه 02") and level.run_state == &"RUNNING" and guard < 420:
		await physics_frame
		guard += 1
	assert(score_label.text.contains("سکه 02"), "First two optional coins were not collected")
	assert(level.run_state == &"RUNNING", "Player failed before clearing the first crate")

	while player.global_position.x < 820.0 and level.run_state == &"RUNNING" and guard < 520:
		await physics_frame
		guard += 1
	assert(level.run_state == &"RUNNING", "Player did not survive the first crate sequence")
	player.request_jump()
	await physics_frame
	assert(player.velocity.y < 0.0, "Gap jump did not launch")

	while player.global_position.x < 1100.0 and level.run_state == &"RUNNING" and guard < 700:
		await physics_frame
		guard += 1
	assert(level.run_state == &"RUNNING", "Player failed while crossing the first gap")
	assert(player.is_on_floor(), "Player did not land on the second market platform")

	print("PASS: Bazaar vertical slice starts, hero animations load, two coins collect, crate and first gap are traversable.")
	game.queue_free()
	quit(0)
