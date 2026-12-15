extends Node2D
## Presentation-only 2D rig. Physics and collision remain owned by PlayerController.
## The rig uses independent limb pivots so motion stays fluid without moving the collider.

const TORSO := preload("res://assets/characters/hero_torso.svg")
const LEG := preload("res://assets/characters/hero_leg.svg")
const ARM := preload("res://assets/characters/hero_arm.svg")
const SCARF := preload("res://assets/characters/hero_scarf.svg")

var _player: CharacterBody2D
var _torso: Sprite2D
var _scarf: Sprite2D
var _front_leg: Node2D
var _rear_leg: Node2D
var _front_arm: Node2D
var _rear_arm: Node2D
var _clock := 0.0
var _airborne := false
var _squash_tween: Tween

func _ready() -> void:
	_player = get_parent() as CharacterBody2D
	_scarf = _make_sprite(SCARF, Vector2(-29.0, -126.0), Vector2(0.66, 0.66))
	_rear_leg = _make_limb(LEG, Vector2(-9.0, -55.0), 0.68, Vector2(0.0, 38.0))
	_rear_arm = _make_limb(ARM, Vector2(-21.0, -119.0), 0.62, Vector2(0.0, 30.0))
	_torso = _make_sprite(TORSO, Vector2(0.0, -108.0), Vector2(0.72, 0.72))
	_front_leg = _make_limb(LEG, Vector2(9.0, -55.0), 0.68, Vector2(0.0, 38.0))
	_front_arm = _make_limb(ARM, Vector2(22.0, -119.0), 0.62, Vector2(0.0, 30.0))
	if _player != null:
		_player.jumped.connect(_on_jumped)
		_player.landed.connect(_on_landed)

func _make_sprite(texture: Texture2D, at: Vector2, sprite_scale: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.scale = sprite_scale
	add_child(sprite)
	return sprite

func _make_limb(texture: Texture2D, pivot_at: Vector2, limb_scale: float, child_at: Vector2) -> Node2D:
	var pivot := Node2D.new()
	pivot.position = pivot_at
	add_child(pivot)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = child_at
	sprite.scale = Vector2.ONE * limb_scale
	pivot.add_child(sprite)
	return pivot

func _process(delta: float) -> void:
	if _player == null:
		return
	_clock += delta
	var active := _player.motion_state == 1
	var grounded := _player.is_on_floor() and active and not _airborne
	if grounded:
		var phase := _clock * 14.0
		_front_leg.rotation = sin(phase) * 0.58
		_rear_leg.rotation = sin(phase + PI) * 0.58
		_front_arm.rotation = sin(phase + PI) * 0.38 - 0.08
		_rear_arm.rotation = sin(phase) * 0.38 + 0.08
		_torso.position.y = -108.0 + absf(sin(phase * 2.0)) * 2.2
		_scarf.rotation = sin(phase * 0.5) * 0.055
	else:
		_torso.position.y = -108.0 + sin(_clock * 2.2) * 0.7
		if _airborne:
			_front_leg.rotation = 0.42
			_rear_leg.rotation = -0.35
			_front_arm.rotation = -0.62
			_rear_arm.rotation = 0.45
			_scarf.rotation = -0.12
		else:
			_front_leg.rotation = move_toward(_front_leg.rotation, 0.0, delta * 4.0)
			_rear_leg.rotation = move_toward(_rear_leg.rotation, 0.0, delta * 4.0)
			_front_arm.rotation = move_toward(_front_arm.rotation, 0.0, delta * 4.0)
			_rear_arm.rotation = move_toward(_rear_arm.rotation, 0.0, delta * 4.0)

func _on_jumped() -> void:
	_airborne = true
	_tween_squash(Vector2(0.96, 1.07), 0.10)

func _on_landed() -> void:
	_airborne = false
	_tween_squash(Vector2(1.07, 0.91), 0.075)

func _tween_squash(target: Vector2, duration: float) -> void:
	if _squash_tween != null and _squash_tween.is_running():
		_squash_tween.kill()
	_squash_tween = create_tween()
	_squash_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(self, "scale", target, duration)
	_squash_tween.tween_property(self, "scale", Vector2.ONE, duration * 1.7)
