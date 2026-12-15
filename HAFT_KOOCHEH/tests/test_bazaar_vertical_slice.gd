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
	var press = InputEventScreenTouch.new()
	press.position = Vector2(640,350)
	press.pressed = true
	root.push_input(press,true)
	var release = press.duplicate()
	release.pressed = false
	root.push_input(release,true)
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

	var jumps = [3260,4050,4530,4990,5370,5740,6190,6480,6830,7220,7840,8120,8390,8760,9060,9420,9890,10270,10660,10980]
	for target in jumps:
		while player.position.x<target and level.run_state==&"RUNNING" and guard<2700:
			await physics_frame
			guard+=1
		if not _expect(player.is_on_floor() and level.run_state==&"RUNNING","Failed before %d"%target):return
		player.request_jump()
	while not game.victory_panel.visible and level.run_state==&"RUNNING" and guard<2800:
		await physics_frame
		guard+=1
	if not _expect(game.victory_panel.visible and game._score==240 and not game.result_panel.visible,"Finish or coins missing"):return
	if not _expect(game.checkpoint==2 and game.bank==160,"Incorrect checkpoint score"): return
	print("PASS: all 24 coins and finish")
	game.queue_free()
	await process_frame
	await process_frame
	game = SLICE.instantiate()
	root.add_child(game)
	level = game.level
	level.set_meta("checkpoint",1)
	game.checkpoint = 1
	game.bank = 60
	for tick in 15: await physics_frame
	game._pause_run()
	var stopped:float = level.active_player.position.x
	for tick in 5: await process_frame
	if not _expect(paused and level.active_player.position.x==stopped,"Pause drift"):return
	game._resume_run()
	for tick in 135: await physics_frame
	if not _expect(game.result_panel.visible and level.failure_reason==&"wall","Expected crate failure"):return
	game._restart_run()
	for tick in 9: await physics_frame
	if not _expect(level.active_player.position.x>=3700 and game._score==60 and not game.result_panel.visible,"Checkpoint retry failed"):return
	game._pause_run()
	game._restart_run()
	for tick in 9: await physics_frame
	if not _expect(level.active_player.position.x<300 and game._score==0 and not paused,"Full restart failed"):return
	print("PASS: pause, failure, banked score, checkpoint retry and full restart")
	game.queue_free()
	await process_frame
	quit(0)
