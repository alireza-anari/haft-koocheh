extends Node2D
## Hand-authored flagship level: Bazaar of Seven Colors.
## Physics remains authoritative; this script owns route assembly and render-only atmosphere.

const SKY = preload("res://assets/bazaar/sunset.jpg")
const HANGING_HAZARD = preload("res://scenes/obstacles/hanging_hazard.tscn")

const SECTIONS := [160.0, 6100.0, 12100.0]
const END := 18000.0
const ACT_LENGTH := 3

# Gaps are authored in world coordinates and validated against the fixed jump arc.
const GAPS := [
	[1220, 1310], [2760, 2820], [4340, 4440], [5700, 5820],
	[7280, 7350], [8840, 8960], [10400, 10500], [11800, 11910],
	[13400, 13520], [14980, 15060], [16400, 16520], [17520, 17610]
]
const CRATES := [650, 1860, 3420, 4960, 6450, 8020, 9600, 11100, 12650, 14200, 15750, 17050]
const TRAPS := [2430, 3930, 5400, 6900, 8460, 10050, 11500, 13000, 14600, 16100]
# A low arch is a deliberate no-jump beat. The player passes underneath while grounded.
const CEILINGS := [2100, 4700, 7600, 10800, 13900, 17300]
const JUMP_CUES := [
	540.0, 1155.0, 1750.0, 2320.0, 2680.0, 3310.0, 3820.0, 4280.0,
	4850.0, 5290.0, 5650.0, 6340.0, 6790.0, 7205.0, 7910.0, 8350.0,
	8790.0, 9490.0, 9940.0, 10340.0, 10990.0, 11390.0, 11745.0,
	12540.0, 12890.0, 13350.0, 14090.0, 14490.0, 14910.0, 15640.0,
	15990.0, 16350.0, 16940.0, 17455.0
]
const COIN_POSITIONS := [
	Vector2(680, 460), Vector2(900, 540), Vector2(1295, 460), Vector2(1890, 460),
	Vector2(2460, 460), Vector2(2820, 460), Vector2(3450, 460), Vector2(3960, 460),
	Vector2(4420, 460), Vector2(4990, 460), Vector2(5430, 460), Vector2(5790, 460),
	Vector2(6480, 460), Vector2(6930, 460), Vector2(7345, 460), Vector2(8050, 460),
	Vector2(8490, 460), Vector2(8930, 460), Vector2(9630, 460), Vector2(10080, 460),
	Vector2(10480, 460), Vector2(11130, 460), Vector2(11530, 460), Vector2(11885, 460),
	Vector2(12680, 460), Vector2(13030, 460), Vector2(13490, 460), Vector2(14230, 460),
	Vector2(14630, 460), Vector2(15050, 460), Vector2(15780, 460), Vector2(16130, 460),
	Vector2(16490, 460), Vector2(17080, 460), Vector2(17595, 460), Vector2(17800, 540)
]

var elapsed := 0.0
var sparks: Array = []
var camera_x := 0.0
var previous_player_x := 160.0
var current_player_x := 160.0
var render_player_x := 160.0
var checkpoint := 0

func _ready() -> void:
	process_physics_priority = 1
	checkpoint = clampi(int(get_parent().get_meta("checkpoint", 0)), 0, ACT_LENGTH - 1)
	$Start.position.x = SECTIONS[checkpoint]
	$Finish.position.x = END

	for node in get_children():
		if node.name.begins_with("Background") or node.name.begins_with("Gap"):
			node.hide()

	_build_ground_runs()
	_build_crates()
	_build_floor_hazards()
	_build_hanging_hazards()
	_build_coins()

	$Player.z_index = 4
	$Player.position = $Start.position
	reset_render_follow()
	$Player/Camera2D.position_smoothing_enabled = false
	$Player/Camera2D.limit_top = 0
	$Player/Camera2D.limit_bottom = 720
	$Player.landed.connect(func(): burst($Player.position, 7))
	$Player.jumped.connect(func(): burst($Player.position, 5))

func _build_ground_runs() -> void:
	var left := -150.0
	for i in range(GAPS.size() + 1):
		var right: float = float(GAPS[i][0]) if i < GAPS.size() else END + 1250.0
		var ground := (get_node("Ground0%d" % (i + 1)) if i < 4 else $Ground01.duplicate()) as StaticBody2D
		if i >= 4:
			add_child(ground)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(right - left, 120.0)
		ground.get_node("CollisionShape2D").shape = shape
		ground.position = Vector2((left + right) * 0.5, 660.0)
		if i < GAPS.size():
			left = float(GAPS[i][1])

func _build_crates() -> void:
	for i in range(CRATES.size()):
		var crate := ($Crate01 if i == 0 else ($Crate02 if i == 1 else $Crate01.duplicate())) as StaticBody2D
		if i >= 2:
			add_child(crate)
		crate.position.x = float(CRATES[i])
		# A small set of wider crates changes the silhouette without changing the jump contract.
		var wide := i in [5, 10]
		crate.scale = Vector2(1.22, 1.0) if wide else Vector2.ONE

func _build_floor_hazards() -> void:
	for i in range(TRAPS.size()):
		var trap := ($Hazard01 if i == 0 else ($Hazard02 if i == 1 else preload("res://scenes/obstacles/market_hazard.tscn").instantiate())) as Area2D
		if i >= 2:
			add_child(trap)
		trap.position = Vector2(float(TRAPS[i]), 576.0)
		trap.set("hazard_id", StringName("bazaar_floor_spikes_%02d" % i))

func _build_hanging_hazards() -> void:
	for i in range(CEILINGS.size()):
		var hazard := HANGING_HAZARD.instantiate() as Area2D
		hazard.position = Vector2(float(CEILINGS[i]), 460.0)
		hazard.set("hazard_id", StringName("bazaar_low_arch_%02d" % i))
		add_child(hazard)

func _build_coins() -> void:
	for i in range(COIN_POSITIONS.size()):
		var coin := (get_node("Coin%02d" % (i + 1)) if i < 8 else preload("res://scenes/collectibles/coin.tscn").instantiate()) as Area2D
		if i >= 8:
			add_child(coin)
		coin.set("coin_id", StringName("bazaar_story_coin_%02d" % i))
		coin.position = COIN_POSITIONS[i]
		if i < 12 * checkpoint:
			coin.free()
		else:
			coin.collected.connect(func(_id: StringName) -> void: burst(coin.position, 12))

func burst(at: Vector2, count: int) -> void:
	for i in count:
		sparks.append([at, Vector2(randf_range(-120, 95), randf_range(-165, -36)), 0.38, randf_range(1.3, 4.0)])

func _physics_process(_delta: float) -> void:
	previous_player_x = current_player_x
	current_player_x = $Player.position.x

func _process(delta: float) -> void:
	elapsed += delta
	_update_render_follow(Engine.get_physics_interpolation_fraction())
	for particle in sparks:
		particle[0] += particle[1] * delta
		particle[1].y += delta * 440.0
		particle[2] -= delta
	while not sparks.is_empty() and sparks[0][2] <= 0.0:
		sparks.pop_front()
	queue_redraw()

func _update_render_follow(fraction: float) -> void:
	var alpha := clampf(fraction, 0.0, 1.0)
	render_player_x = lerpf(previous_player_x, current_player_x, alpha)
	camera_x = render_player_x - 280.0

func reset_render_follow() -> void:
	var player_x: float = $Player.position.x
	previous_player_x = player_x
	current_player_x = player_x
	render_player_x = player_x
	camera_x = player_x - 280.0

func get_render_player_x() -> float:
	return render_player_x

func _draw() -> void:
	var x := camera_x
	var act := 0 if x < SECTIONS[1] else (1 if x < SECTIONS[2] else 2)
	var sky_tint := Color.WHITE
	if act == 1:
		sky_tint = Color.WHITE.lerp(Color("ffb08d"), clampf((x - SECTIONS[1]) / 1500.0, 0.0, 0.48))
	elif act == 2:
		sky_tint = Color("a6bde2").lerp(Color("fff0c4"), clampf((x - SECTIONS[2]) / 5200.0, 0.0, 0.68))

	var scroll := x * 0.32 + 150.0
	var tile := floori(scroll / 1440.0)
	for i in range(tile, tile + 2):
		var start := x + i * 1440.0 - scroll
		if i % 2 == 0:
			draw_texture_rect(SKY, Rect2(start, -15, 1441, 720), false, sky_tint)
		else:
			draw_texture_rect(SKY, Rect2(start, -15, -1441, 720), false, sky_tint)

	_draw_far_city(x, act)
	_draw_mid_bazaar(x, act)
	_draw_story_landmarks(x, act)

	draw_rect(Rect2(x - 8, 0, 1300, 720), Color(0.06, 0.035, 0.12, 0.12))
	for i in 48:
		var pos := Vector2(x + fposmod(i * 119.3 - x * 0.65 + elapsed * 11.0, 1290.0), fposmod(i * 231.0 - elapsed * 18.0, 580.0))
		draw_circle(pos, 1.8, Color(1.0, 0.8, 0.4, 0.35 + 0.3 * sin(elapsed * 3.0 + i)))

	draw_rect(Rect2(x - 8, 600, 1300, 122), Color("140f21"))
	for i in range(floori(x / 84.0) - 1, floori(x / 84.0) + 17):
		var a := i * 84.0
		draw_rect(Rect2(a, 600, 83, 23), Color("ad6440") if i % 3 else Color("c9804b"))
		draw_rect(Rect2(a, 600, 83, 5), Color("ffce83"))
		draw_rect(Rect2(a, 624, 83, 8), Color("473040"))
		for j in 2:
			draw_rect(Rect2(a + 42 * j, 634 + 42 * j, 82, 40), Color("422938") if (i + j) % 3 else Color("513039"))

	for gap in GAPS:
		if gap[0] > x + 1320.0 or gap[1] < x:
			continue
		var width := float(gap[1] - gap[0])
		draw_rect(Rect2(gap[0], 600, width, 121), Color("100e1d"))
		for edge in [float(gap[0]) - 6.0, float(gap[1])]:
			draw_rect(Rect2(edge, 600, 6, 78), Color("f38e48"))
		for spike_x in range(gap[0] + 10, gap[1], 20):
			draw_colored_polygon(PackedVector2Array([Vector2(spike_x - 10, 720), Vector2(spike_x, 665), Vector2(spike_x + 9, 720)]), Color("9c7071"))
			draw_line(Vector2(spike_x - 9, 720), Vector2(spike_x, 665), Color("ffc393"), 2.0, true)

	# Low-arch passages are visually coded as "stay grounded" beats, never as jump cues.
	for center in CEILINGS:
		if absf(float(center) - x - 640.0) < 720.0:
			var pulse := 0.5 + 0.5 * sin(elapsed * 2.8 + float(center) * 0.01)
			draw_line(Vector2(center - 58, 584), Vector2(center + 58, 584), Color(0.25, 0.88, 0.82, 0.35 + pulse * 0.3), 4.0, true)
			for dx in [-18.0, 0.0, 18.0]:
				draw_circle(Vector2(center + dx, 584), 3.0, Color("9ff4dc"))

	# Authored take-off cues are consistent and visible before every mandatory jump.
	for cue in JUMP_CUES:
		if absf(cue - x - 640.0) > 700.0:
			continue
		for dx in [-18.0, 0.0, 18.0]:
			var point := Vector2(cue + dx, 613.0)
			draw_colored_polygon(PackedVector2Array([point + Vector2(-7, 0), point + Vector2(0, -8), point + Vector2(7, 0), point + Vector2(0, 7)]), Color("ffe6a0"))

	for center in TRAPS:
		if absf(float(center) - x - 640.0) < 720.0:
			draw_circle(Vector2(center, 580), 42.0 + 3.0 * sin(elapsed * 6.0), Color(1.0, 0.18, 0.06, 0.20))

	if $Player.is_on_floor():
		draw_set_transform(Vector2(render_player_x, 599), 0.0, Vector2(1, 0.16))
		draw_circle(Vector2.ZERO, 39, Color(0.1, 0.04, 0.08, 0.6))
		draw_set_transform(Vector2.ZERO)

	for particle in sparks:
		draw_circle(particle[0], particle[3], Color(1.0, 0.79, 0.42, particle[2] * 2.6))

func _draw_far_city(view_left: float, act: int) -> void:
	var parallax := view_left * 0.16
	var base_color: Color = [Color("35435b"), Color("3b4059"), Color("343a5a")][act]
	for tile_index in range(floori(parallax / 1500.0) - 1, floori(parallax / 1500.0) + 3):
		var start := view_left - parallax + tile_index * 1500.0
		for item in 3:
			var cx := start + 210.0 + item * 470.0
			var width := 170.0 if item != 1 else 220.0
			var dome := PackedVector2Array([
				Vector2(cx - width * 0.5, 520), Vector2(cx - width * 0.42, 470),
				Vector2(cx - width * 0.25, 430), Vector2(cx, 410),
				Vector2(cx + width * 0.25, 430), Vector2(cx + width * 0.42, 470),
				Vector2(cx + width * 0.5, 520)
			])
			draw_colored_polygon(dome, base_color)
			draw_line(Vector2(cx - width * 0.5, 520), Vector2(cx + width * 0.5, 520), Color("d3b17d", 0.42), 4.0, true)
			draw_rect(Rect2(cx - 8, 360, 16, 62), base_color)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 18, 365), Vector2(cx, 330), Vector2(cx + 18, 365)]), base_color)
		draw_rect(Rect2(start - 20, 500, 1480, 105), base_color)

func _draw_mid_bazaar(view_left: float, act: int) -> void:
	var parallax := view_left * 0.42
	var stone: Color = [Color("765347"), Color("62505a"), Color("51445e")][act]
	var tile_color: Color = [Color("1c8587"), Color("287e8c"), Color("345d88")][act]
	for tile_index in range(floori(parallax / 1800.0) - 1, floori(parallax / 1800.0) + 3):
		var start := view_left - parallax + tile_index * 1800.0
		for arch_index in 3:
			var cx := start + 300.0 + arch_index * 570.0
			draw_rect(Rect2(cx - 150, 360, 300, 240), stone)
			draw_arc(Vector2(cx, 390), 150, PI, TAU, 36, Color("d9b47e"), 16.0, true)
			draw_arc(Vector2(cx, 390), 126, PI, TAU, 36, tile_color, 7.0, true)
			draw_rect(Rect2(cx - 126, 390, 252, 210), Color("152b43", 0.78))
			draw_rect(Rect2(cx - 8, 430, 16, 170), Color("d7b27c", 0.28))
			for side in [-1.0, 1.0]:
				draw_rect(Rect2(cx + side * 142.0 - 12, 380, 24, 220), tile_color)
				draw_line(Vector2(cx + side * 142.0 - 10, 402), Vector2(cx + side * 142.0 + 10, 402), Color("f0d39a"), 3.0)
		# Shop awnings and suspended rugs animate subtly, but stay above the play lane.
		var sway := sin(elapsed * 1.25 + float(tile_index)) * 5.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(start + 90, 350 + sway), Vector2(start + 410, 350 - sway),
			Vector2(start + 385, 390), Vector2(start + 115, 390)
		]), Color("a74843"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(start + 620, 320 - sway), Vector2(start + 750, 320 + sway),
			Vector2(start + 742, 470), Vector2(start + 628, 470)
		]), Color("9c3e42"))
		draw_line(Vector2(start + 685, 320), Vector2(start + 685, 470), Color("e6c27f"), 3.0, true)
		# Warm copper lanterns swing gently; their light stays above the hazard preview lane.
		for lantern_index in 3:
			var lantern_x: float = start + 210.0 + lantern_index * 560.0
			var lantern_y: float = 205.0 + float(lantern_index % 2) * 38.0
			var lantern_sway: float = sin(elapsed * 1.55 + float(tile_index) * 0.7 + float(lantern_index)) * 7.0
			var lantern_pos := Vector2(lantern_x + lantern_sway, lantern_y)
			var lantern_glow := 0.08 + 0.035 * (0.5 + 0.5 * sin(elapsed * 2.2 + float(lantern_index)))
			draw_line(Vector2(lantern_x, 72), lantern_pos + Vector2(0, -18), Color("d9b879", 0.82), 3.0, true)
			draw_circle(lantern_pos, 34.0, Color(1.0, 0.67, 0.29, lantern_glow))
			draw_colored_polygon(PackedVector2Array([
				lantern_pos + Vector2(-16, -18), lantern_pos + Vector2(16, -18),
				lantern_pos + Vector2(12, 18), lantern_pos + Vector2(0, 28),
				lantern_pos + Vector2(-12, 18)
			]), Color("bd7a3d"))
			draw_rect(Rect2(lantern_pos.x - 9, lantern_pos.y - 11, 18, 24), Color("ffe6a5", 0.86))

func _draw_story_landmarks(view_left: float, act: int) -> void:
	var landmarks := [5700.0, 11700.0, 17650.0]
	for i in range(landmarks.size()):
		var world_x: float = landmarks[i]
		if absf(world_x - view_left - 640.0) > 900.0:
			continue
		var glow := 0.55 + 0.25 * sin(elapsed * 2.0 + i)
		draw_circle(Vector2(world_x, 300), 86, Color(1.0, 0.73, 0.35, 0.08 + glow * 0.06))
		draw_colored_polygon(PackedVector2Array([
			Vector2(world_x - 42, 260), Vector2(world_x + 42, 260),
			Vector2(world_x + 34, 340), Vector2(world_x, 366), Vector2(world_x - 34, 340)
		]), Color("f1d7a1", 0.86))
		draw_rect(Rect2(world_x - 27, 278, 54, 45), Color("24475b"))
		for line_index in 3:
			draw_line(Vector2(world_x - 16, 289 + line_index * 10), Vector2(world_x + 16, 289 + line_index * 10), Color("f4d18c", glow), 2.0)
		draw_circle(Vector2(world_x, 248), 10, Color("ffe4a3", glow))
		# A distant story landmark is a visual beat, not a gameplay collectible.
		if i <= act:
			draw_circle(Vector2(world_x, 300), 104, Color("f4c77c", 0.05))

