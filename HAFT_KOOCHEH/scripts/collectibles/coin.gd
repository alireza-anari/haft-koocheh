extends Area2D

signal collected(coin_id: StringName)

@export var coin_id: StringName = &"coin"

var _taken := false
var _phase := 0.0
@onready var _visual: Sprite2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_phase = float(get_instance_id() % 100) * 0.07

func _process(delta: float) -> void:
	_phase += delta
	_visual.position.y = sin(_phase * 3.2) * 5.0
	_visual.rotation = sin(_phase * 1.6) * 0.06

func _on_body_entered(body: Node2D) -> void:
	if _taken or not body is CharacterBody2D:
		return
	if not body.is_in_group("player"):
		return
	_taken = true
	set_deferred("monitoring", false)
	collected.emit(coin_id)
	queue_free()
