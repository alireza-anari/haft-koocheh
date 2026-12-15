extends SceneTree
## Headless integration test for the first real Bazaar gameplay slice.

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
	var player: Variant = level.active_player
	if not _expect(player.is_on_floor(), "Player did not settle on the market ground"):
		return

	var rig: Node = player.get_node("VisualRig")
	var animated := rig.get_child(0) as AnimatedSprite2D
	if not _expect(animated != null, "Hero AnimatedSprite2D is missing"):
		return
	if not _expect(animated.sprite_frames.get_frame_count(&"run") == 4, "Expected four authored run frames"):
		return
	if not _expect(animated.sprite_frames.get_frame_count(&"jump") == 1, "Jump pose missing"):
		return
	if not _expect(animated.sprite_frames.get_frame_count(&"land") == 1, "Landing pose missing"):
		return

	while player.global_position.x < 470.0 and level.run_state == &"RUNNING" and guard < 300:
		await physics_frame
		guard += 1
	if not _expect(player.global_position.x >= 470.0, "Player did not reach first jump decision"):
		return
	player.request_jump()
	await physics_frame
	if not _expect(player.velocity.y < 0.0, "Fixed jump request did not launch the player"):
		return

	var score_label: Label = game.get_node("HUD/ScoreLabel")
	while not score_label.text.contains("سکه 02") and level.run_state == &"RUNNING" and guard < 420:
		await physics_frame
		guard += 1
	if not _expect(score_label.text.contains("سکه 02"), "First two optional coins were not collected"):
		return
	if not _expect(level.run_state == &"RUNNING", "Player failed before clearing the first crate"):
		return

	while player.global_position.x < 820.0 and level.run_state == &"RUNNING" and guard < 520:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING", "Player did not survive the first crate sequence"):
		return
	player.request_jump()
	await physics_frame
	if not _expect(player.velocity.y < 0.0, "Gap jump did not launch"):
		return

	while player.global_position.x < 1100.0 and level.run_state == &"RUNNING" and guard < 700:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING", "Player failed while crossing the first gap"):
		return
	if not _expect(player.is_on_floor(), "Player did not land on the second market platform"):
		return

	print("PASS: Bazaar starts; hero animations load; two coins collect; crate and first gap are traversable.")
	game.queue_free()
	quit(0)
