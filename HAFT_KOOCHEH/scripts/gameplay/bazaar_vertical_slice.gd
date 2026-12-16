extends Node2D
## Presentation shell for the first integrated Bazaar slice.
## The canonical LevelController still owns attempts, hazards, failure and restart.

@onready var level: Variant = $Level
@onready var score_label: Label = $HUD/ScoreLabel
@onready var hint_label: Label = $HUD/HintLabel
@onready var pause_panel: Control = $HUD/PausePanel
@onready var result_panel: Control = $HUD/ResultPanel
@onready var victory_panel: Control = $HUD/VictoryPanel

var _observed_world: Node2D
var _score := 0
var _completed := false
var _paused := false

const Style = preload("res://scripts/app/style.gd")
const Route = preload("res://scripts/gameplay/market.gd")
const NAMES = ["دروازهٔ مسگرها","تیمچهٔ فرش","کتابخانهٔ قصه‌ها"]
var checkpoint := 0
var bank := 0
var music:AudioStreamPlayer
var progress:ProgressBar
var hint_time := 0.0
var _ceiling_hints_seen: Dictionary = {}

func _ready() -> void:
	music = Style.music(self)
	var plate = Panel.new()
	plate.position = Vector2(25,17)
	plate.size = Vector2(318,96)
	plate.add_theme_stylebox_override("panel",Style.box("10172ce8","deae6f"))
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(plate)
	$HUD.move_child(plate,0)
	for l in [$HUD/AreaLabel,score_label]:
		l.position.x = 30
		l.size.x = 308
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress = ProgressBar.new()
	progress.position = Vector2(385,47)
	progress.size = Vector2(485,15)
	progress.show_percentage = false
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.add_theme_stylebox_override("background",Style.box("171a35","8d6654",6))
	progress.add_theme_stylebox_override("fill",Style.box("16b4a1","ffe0a2",6))
	$HUD.add_child(progress)
	$HUD.move_child(progress,1)
	Style.sound_button(pause_panel,Vector2(561,532))
	Style.decorate($HUD)
	level.run_failed.connect(_on_run_failed)
	$HUD/PauseButton.pressed.connect(_pause_run)
	$HUD/PausePanel/ResumeButton.pressed.connect(_resume_run)
	$HUD/PausePanel/RetryButton.pressed.connect(_restart_run)
	$HUD/PausePanel/MenuButton.pressed.connect(_return_to_menu)
	$HUD/ResultPanel/RetryButton.pressed.connect(_restart_run)
	$HUD/ResultPanel/MenuButton.pressed.connect(_return_to_menu)
	$HUD/VictoryPanel/MenuButton.pressed.connect(_return_to_menu)
	_update_score()

func _process(_delta: float) -> void:
	if level.world != _observed_world and is_instance_valid(level.world):
		_observed_world = level.world
		_bind_world_objects()
	if not is_instance_valid(level.active_player) or _completed or result_panel.visible: return
	var physics_x: float = level.active_player.position.x
	var render_x: float = physics_x
	if is_instance_valid(_observed_world) and _observed_world.has_method("get_render_player_x"):
		render_x = float(_observed_world.call("get_render_player_x"))
	progress.value = 100.0 * (render_x - 160.0) / (Route.END - 210.0)
	# Checkpoint decisions remain on authoritative physics coordinates.
	if checkpoint < 2 and physics_x >= Route.SECTIONS[checkpoint + 1]:
		checkpoint += 1
		bank = _score
		level.set_meta("checkpoint", checkpoint)
		$HUD/AreaLabel.text = NAMES[checkpoint]
		_hint("فانوس مسیر روشن شد")
		_sound("coin", 0.76)
	for ceiling_x: float in Route.CEILINGS:
		if physics_x >= ceiling_x - 250.0 and physics_x < ceiling_x - 150.0 and not _ceiling_hints_seen.has(ceiling_x):
			_ceiling_hints_seen[ceiling_x] = true
			_hint("زیر طاق کوتاه، روی زمین بمان")
	hint_time -= _delta
	if hint_time<=0: hint_label.hide()

func _bind_world_objects() -> void:
	_score = bank
	$HUD/AreaLabel.text = NAMES[checkpoint]
	$HUD/ResultPanel/RetryButton.text = "ادامه از آخرین فانوس" if checkpoint else "تلاش دوباره"
	$HUD/PausePanel/RetryButton.text = "شروع از ابتدا"
	level.active_player.set_meta("pause_rect",$HUD/PauseButton.get_global_rect())
	level.active_player.jumped.connect(func(): _sound("jump"))
	_hint("روی نشان طلایی بپر  •  لمس صفحه" if checkpoint==0 else NAMES[checkpoint])
	music.stream_paused = false
	_completed = false
	_ceiling_hints_seen.clear()
	_update_score()
	for node: Node in _observed_world.find_children("*", "Area2D", true, false):
		if node.has_signal("collected"):
			var callback := Callable(self, "_on_coin_collected")
			if not node.is_connected("collected", callback):
				node.connect("collected", callback)
		elif node.name == "Finish":
			var finish_callback := Callable(self, "_on_finish_body_entered")
			if not node.is_connected("body_entered", finish_callback):
				node.connect("body_entered", finish_callback)

func _on_coin_collected(_coin_id: StringName) -> void:
	if _completed:
		return
	_score += 10
	_sound("coin",1.0+0.045*(_score/10%4))
	_update_score()

func _update_score() -> void:
	if is_instance_valid(score_label):
		score_label.text = "سکه %02d   •   امتیاز %04d" % [int(_score / 10), _score]

func _on_finish_body_entered(body: Node2D) -> void:
	if _completed or body != level.active_player:
		return
	_completed = true
	music.stream_paused = true
	progress.value = 100
	_sound("win")
	if _score>Style.read("best",0): Style.save("best",_score)
	level.active_player.set_gameplay_enabled(false)
	hint_label.visible = false
	$HUD/VictoryPanel/ScoreLabel.text = "سکه %d از ۳۶    •    رکورد %d" % [_score/10,Style.read("best",0)]
	victory_panel.visible = true

func _on_run_failed(reason: StringName) -> void:
	music.stream_paused = true
	_sound("lost")
	var message := "این بار نشد"
	match reason:
		&"wall":
			message = "مسیر بسته بود؛ دوباره امتحان کن."
		&"hazard":
			message = "دام بازار غافلگیرت کرد."
		&"fall":
			message = "سکو را از دست دادی."
	$HUD/ResultPanel/ReasonLabel.text = message
	result_panel.visible = true
	hint_label.visible = false

func _pause_run() -> void:
	if _completed or result_panel.visible:
		return
	_paused = true
	music.stream_paused = true
	_clear_input()
	get_tree().paused = true
	pause_panel.visible = true

func _resume_run() -> void:
	music.stream_paused = false
	_paused = false
	pause_panel.visible = false
	get_tree().paused = false

func _restart_run() -> void:
	if pause_panel.visible:
		checkpoint = 0
		bank = 0
		level.set_meta("checkpoint",0)
	_paused = false
	get_tree().paused = false
	pause_panel.visible = false
	result_panel.visible = false
	victory_panel.visible = false
	hint_label.visible = true
	level.restart_run()

func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/app/main.tscn")

func _clear_input():
	if is_instance_valid(level.active_player):
		level.active_player.clear_input()

func _hint(message:String):
	hint_time = 3.2
	hint_label.text = message
	hint_label.show()

func _sound(id:String,pitch:float=1.0):
	if AudioServer.get_driver_name() == "Dummy": return
	var fx = AudioStreamPlayer.new()
	fx.stream = load("res://assets/bazaar/"+id+".wav")
	fx.volume_db = -6
	fx.pitch_scale = pitch
	add_child(fx)
	fx.finished.connect(fx.queue_free)
	fx.play()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_GO_BACK_REQUEST] and is_node_ready() and not _paused:
		_pause_run()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"): _pause_run()
	if event is InputEventMouseButton and event.device != -1 and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and is_instance_valid(level.active_player):
		level.active_player.request_jump()
