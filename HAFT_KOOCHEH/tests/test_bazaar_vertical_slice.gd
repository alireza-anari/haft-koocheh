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
	if not _expect(player.velocity.y < 0.0, "First fixed jump did not launch"):
		return

	var score_label: Label = game.get_node("HUD/ScoreLabel")
	while not score_label.text.contains("سکه 02") and level.run_state == &"RUNNING" and guard < 420:
		await physics_frame
		guard += 1
	if not _expect(score_label.text.contains("سکه 02"), "First two optional coins were not collected"):
		return
	if not _expect(level.run_state == &"RUNNING", "Player failed before clearing the first crate"):
		return

	var grounded_jumps := [820.0, 1630.0, 1920.0, 2240.0, 2970.0]
	for checkpoint: float in grounded_jumps:
		while player.global_position.x < checkpoint and level.run_state == &"RUNNING" and guard < 1250:
			await physics_frame
			guard += 1
		if not _expect(level.run_state == &"RUNNING", "Player failed before challenge at x=%s" % checkpoint):
			return
		if not _expect(player.is_on_floor(), "Expected a grounded jump decision at x=%s" % checkpoint):
			return
		player.request_jump()
		await physics_frame
		if not _expect(player.velocity.y < 0.0, "Jump failed at challenge x=%s" % checkpoint):
			return

	# The final hazard follows the third gap closely. Buffer the jump before landing;
	# the existing PlayerController must consume it on the landing tick.
	while player.global_position.x < 3180.0 and level.run_state == &"RUNNING" and guard < 1350:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING", "Player failed before final hazard"):
		return
	player.request_jump()
	while player.velocity.y >= 0.0 and level.run_state == &"RUNNING" and guard < 1450:
		await physics_frame
		guard += 1
	if not _expect(player.velocity.y < 0.0, "Buffered post-gap jump was not consumed"):
		return

	var victory_panel: Control = game.get_node("HUD/VictoryPanel")
	while not victory_panel.visible and level.run_state == &"RUNNING" and guard < 1700:
		await physics_frame
		guard += 1
	if not _expect(victory_panel.visible, "Player could not reach the Bazaar finish gate"):
		return
	if not _expect(not game.get_node("HUD/ResultPanel").visible, "Run failed before reaching the finish gate"):
		return

	print("PASS: full Bazaar stage completed; hero animations, coins, crates, three gaps, two hazards and finish gate verified.")
	game.queue_free()
	quit(0)
