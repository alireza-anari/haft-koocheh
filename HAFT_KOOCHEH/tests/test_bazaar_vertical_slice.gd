extends SceneTree
## Full-route integration test for the handcrafted flagship Bazaar level.
## Every mandatory jump is executed through the real PlayerController.

const SLICE := preload("res://scenes/gameplay/bazaar_vertical_slice.tscn")
const Route := preload("res://scripts/gameplay/market.gd")

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true

func _run() -> void:
	if not _expect(Route.GAPS.size() == 12, "Flagship route must contain 12 authored gaps"):
		return
	if not _expect(Route.CRATES.size() == 12, "Flagship route must contain 12 authored crate beats"):
		return
	if not _expect(Route.TRAPS.size() == 10, "Flagship route must contain 10 authored floor-hazard beats"):
		return
	if not _expect(Route.CEILINGS.size() == 6, "Flagship route must contain 6 no-jump ceiling beats"):
		return
	if not _expect(Route.JUMP_CUES.size() == 34, "Every mandatory obstacle must have one authored take-off cue"):
		return
	if not _expect(Route.COIN_POSITIONS.size() == 36, "Flagship route must contain 36 optional coins"):
		return

	var game := SLICE.instantiate()
	root.add_child(game)
	await process_frame
	var level: Variant = game.get_node("Level")
	var guard := 0
	while (not is_instance_valid(level.active_player) or level.run_state != &"RUNNING") and guard < 180:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING", "Flagship level did not enter RUNNING"):
		return

	var player: CharacterBody2D = level.active_player
	if not _expect(player.is_on_floor(), "Player did not settle on the start platform"):
		return

	var rig: Node = player.get_node("VisualRig")
	var animated := rig.get_child(0) as AnimatedSprite2D
	if not _expect(animated != null, "Hero AnimatedSprite2D is missing"):
		return
	if not _expect(animated.sprite_frames.get_frame_count(&"run") == 4, "Expected four authored run frames"):
		return

	var previous_cue := -INF
	for cue: float in Route.JUMP_CUES:
		if not _expect(cue > previous_cue, "Jump cues must be strictly increasing"):
			return
		previous_cue = cue
		while player.global_position.x < cue and level.run_state == &"RUNNING" and guard < 5200:
			await physics_frame
			guard += 1
		if not _expect(level.run_state == &"RUNNING", "Unexpected failure before jump cue x=%.1f" % cue):
			return
		if not _expect(player.is_on_floor(), "Jump cue arrived before landing at x=%.1f" % cue):
			return
		player.request_jump()
		await physics_frame
		if not _expect(player.velocity.y < 0.0, "Jump input was not accepted at x=%.1f" % cue):
			return

	while not game.victory_panel.visible and level.run_state == &"RUNNING" and guard < 5600:
		await physics_frame
		guard += 1
	if not _expect(game.victory_panel.visible, "Flagship route did not reach its finish gate"):
		return
	if not _expect(game._score == 360, "Expected all 36 optional coins to be collectible"):
		return
	if not _expect(game.checkpoint == 2 and game.bank == 240, "Act checkpoints did not bank the correct score"):
		return
	if not _expect(game.progress.value == 100.0, "Progress bar did not reach 100 percent"):
		return

	print("PASS: flagship Bazaar route — 34 authored jumps, 6 grounded ceiling passages, 36 coins, 3 acts, 2 checkpoints and finish")
	game.queue_free()
	await process_frame

	# Negative control: skipping the first authored cue must fail at the first crate.
	game = SLICE.instantiate()
	root.add_child(game)
	await process_frame
	level = game.get_node("Level")
	guard = 0
	while level.run_state != &"RUNNING" and guard < 180:
		await physics_frame
		guard += 1
	player = level.active_player
	while player.global_position.x < 720.0 and level.run_state == &"RUNNING" and guard < 360:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"FAILED" and level.failure_reason == &"wall", "Skipping the first jump cue must fail at the first crate"):
		return
	if not _expect(game.result_panel.visible, "Failure feedback must be visible after a missed mandatory cue"):
		return
	game.queue_free()
	await process_frame

	# Negative control: jumping into a low arch must fail; the authored route passes it grounded.
	game = SLICE.instantiate()
	root.add_child(game)
	await process_frame
	level = game.get_node("Level")
	guard = 0
	while level.run_state != &"RUNNING" and guard < 180:
		await physics_frame
		guard += 1
	player = level.active_player
	player.global_position = Vector2(2050.0, 550.0)
	player.reset_physics_interpolation()
	level.world.call("reset_render_follow")
	player.request_jump()
	await physics_frame
	if not _expect(player.velocity.y < 0.0, "Low-arch negative test jump did not launch"):
		return
	guard = 0
	while level.run_state == &"RUNNING" and guard < 45:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"FAILED" and level.failure_reason == &"hazard", "Jumping into the low arch must be lethal"):
		return
	print("PASS: missed jump cue and low-arch counter-beat are enforced by live collision")
	game.queue_free()
	await process_frame

	# Checkpoint resume must bank the completed act and rebuild only the remaining coins.
	game = SLICE.instantiate()
	root.add_child(game)
	await process_frame
	level = game.get_node("Level")
	guard = 0
	while level.run_state != &"RUNNING" and guard < 180:
		await physics_frame
		guard += 1
	var old_attempt: int = level.attempt_id
	game.checkpoint = 1
	game.bank = 120
	level.set_meta("checkpoint", 1)
	level.restart_run()
	guard = 0
	while level.attempt_id == old_attempt and guard < 120:
		await process_frame
		guard += 1
	while level.run_state != &"RUNNING" and guard < 240:
		await physics_frame
		guard += 1
	await process_frame
	player = level.active_player
	if not _expect(level.run_state == &"RUNNING" and player.global_position.x >= 6100.0 and player.global_position.x < 6120.0, "Checkpoint restart must begin at Act II"):
		return
	if not _expect(game.checkpoint == 1 and game._score == 120, "Checkpoint restart must preserve the first act score"):
		return
	var remaining_coins: Array = level.world.find_children("*", "Area2D", true, false).filter(func(node: Node) -> bool: return node.has_signal("collected"))
	if not _expect(remaining_coins.size() == 24, "Checkpoint restart must rebuild exactly the remaining 24 coins"):
		return
	while player.global_position.x < 6340.0 and level.run_state == &"RUNNING" and guard < 420:
		await physics_frame
		guard += 1
	if not _expect(player.is_on_floor(), "Act II first jump cue must be grounded after checkpoint restart"):
		return
	player.request_jump()
	await physics_frame
	if not _expect(player.velocity.y < 0.0 and level.run_state == &"RUNNING", "Act II first obstacle must remain playable after checkpoint restart"):
		return
	while player.global_position.x < 6500.0 and level.run_state == &"RUNNING" and guard < 480:
		await physics_frame
		guard += 1
	if not _expect(level.run_state == &"RUNNING" and game._score >= 130, "Checkpoint restart must collect the first new-act coin without losing banked score"):
		return
	print("PASS: checkpoint restart banks 12 coins and rebuilds the remaining route")
	game.queue_free()
	await process_frame
	quit(0)
