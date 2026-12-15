extends Node2D
## Presentation shell for the first integrated Bazaar slice.
## The canonical LevelController still owns attempts, hazards, failure and restart.

@onready var level: Node2D = $Level
@onready var score_label: Label = $HUD/ScoreLabel
@onready var hint_label: Label = $HUD/HintLabel
@onready var pause_panel: Control = $HUD/PausePanel
@onready var result_panel: Control = $HUD/ResultPanel
@onready var victory_panel: Control = $HUD/VictoryPanel

var _observed_world: Node2D
var _score := 0
var _completed := false
var _paused := false

func _ready() -> void:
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

func _bind_world_objects() -> void:
	_score = 0
	_completed = false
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
	_update_score()

func _update_score() -> void:
	if is_instance_valid(score_label):
		score_label.text = "COINS  %02d   •   SCORE  %04d" % [int(_score / 10), _score]

func _on_finish_body_entered(body: Node2D) -> void:
	if _completed or body != level.active_player:
		return
	_completed = true
	level.active_player.set_gameplay_enabled(false)
	hint_label.visible = false
	$HUD/VictoryPanel/ScoreLabel.text = "FINAL SCORE   %04d" % _score
	victory_panel.visible = true

func _on_run_failed(reason: StringName) -> void:
	var message := "THE STORY ENDS HERE"
	match reason:
		&"wall":
			message = "A blocked path stopped the run."
		&"hazard":
			message = "A market trap caught you."
		&"fall":
			message = "You missed the next platform."
	$HUD/ResultPanel/ReasonLabel.text = message
	result_panel.visible = true
	hint_label.visible = false

func _pause_run() -> void:
	if _completed or result_panel.visible:
		return
	_paused = true
	get_tree().paused = true
	pause_panel.visible = true

func _resume_run() -> void:
	_paused = false
	pause_panel.visible = false
	get_tree().paused = false

func _restart_run() -> void:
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
