extends Node2D
## Presentation-only animated sprite. Physics and collision remain owned by PlayerController.

const HERO_ATLAS: Texture2D = preload("res://assets/characters/hero_atlas.webp")
const FRAME_SIZE := Vector2i(64, 80)

var _player: Variant
var _sprite: AnimatedSprite2D
var _airborne := false
var _landing_animation := false
var _squash_tween: Tween

func _ready() -> void:
	_player = get_parent() as CharacterBody2D
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = _build_sprite_frames()
	_sprite.position = Vector2(0.0, -53.0)
	_sprite.scale = Vector2.ONE * 1.35
	_sprite.animation_finished.connect(_on_animation_finished)
	add_child(_sprite)
	_sprite.play(&"run")
	if _player != null:
		_player.jumped.connect(_on_jumped)
		_player.landed.connect(_on_landed)

func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation(&"run")
	frames.set_animation_speed(&"run", 12.0)
	frames.set_animation_loop(&"run", true)
	for frame_index in range(4):
		frames.add_frame(&"run", _atlas_frame(frame_index))
	frames.add_animation(&"land")
	frames.set_animation_speed(&"land", 8.0)
	frames.set_animation_loop(&"land", false)
	frames.add_frame(&"land", _atlas_frame(4))
	frames.add_animation(&"jump")
	frames.set_animation_speed(&"jump", 1.0)
	frames.set_animation_loop(&"jump", false)
	frames.add_frame(&"jump", _atlas_frame(5))
	return frames

func _atlas_frame(frame_index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = HERO_ATLAS
	frame.region = Rect2(Vector2(frame_index * FRAME_SIZE.x, 0), Vector2(FRAME_SIZE))
	return frame

func _process(_delta: float) -> void:
	if _player == null:
		return
	var active: bool = _player.motion_state == 1
	_sprite.speed_scale = 1.0 if active else 0.0
	_sprite.rotation = clampf(_player.velocity.y*0.00032,-0.16,0.2) if _airborne else 0.0
	var grounded: bool = _player.is_on_floor() and active and not _airborne
	if grounded and not _landing_animation and _sprite.animation != &"run":
		_sprite.play(&"run")

func _on_jumped() -> void:
	_airborne = true
	_landing_animation = false
	_sprite.play(&"jump")
	_tween_squash(Vector2(0.96, 1.07), 0.10)

func _on_landed() -> void:
	_airborne = false
	_landing_animation = true
	_sprite.play(&"land")
	_tween_squash(Vector2(1.07, 0.91), 0.075)

func _on_animation_finished() -> void:
	if _sprite.animation == &"land":
		_landing_animation = false
		if _player != null and _player.motion_state == 1 and _player.is_on_floor():
			_sprite.play(&"run")

func _tween_squash(target: Vector2, duration: float) -> void:
	if _squash_tween != null and _squash_tween.is_running():
		_squash_tween.kill()
	_squash_tween = create_tween()
	_squash_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_squash_tween.tween_property(self, "scale", target, duration)
	_squash_tween.tween_property(self, "scale", Vector2.ONE, duration * 1.7)
