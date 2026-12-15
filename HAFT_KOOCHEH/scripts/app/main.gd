extends Node2D
const Style = preload("res://scripts/app/style.gd")
var clock := 0.0
func _ready():
	$Background.texture = preload("res://assets/bazaar/sunset.jpg")
	$Background.scale = Vector2.ONE*0.98
	$Shade.color = Color("0d0a202b")
	var plaque = Panel.new()
	plaque.position = Vector2(701,73)
	plaque.size = Vector2(493,572)
	plaque.add_theme_stylebox_override("panel",Style.box("14142de6","e9ae69",32))
	$UI.add_child(plaque)
	$UI.move_child(plaque,0)
	$UI/Subtitle.text = "راز بازار هزاررنگ"
	$UI/Tagline.text = "۲۴ سکه  •  بهترین امتیاز  %d" % Style.read("best",0)
	$UI/PlayButton.text = "شروع بازی"
	$UI/QuitButton.text = "خروج"
	for node in [$UI/Title,$UI/Subtitle,$UI/Tagline,$UI/PlayButton,$UI/QuitButton]:
		node.position.x = 947-node.size.x/2
	$UI/Title.position.y = 136
	$UI/Title.size.y = 100
	$UI/Tagline.position.y = 315
	Style.music(self)
	Style.sound_button($UI,Vector2(45,34))
	Style.decorate($UI)
	$UI/PlayButton.pressed.connect(_start_game)
	$UI/QuitButton.pressed.connect(get_tree().quit)
	var hero = Sprite2D.new()
	hero.texture = preload("res://assets/characters/hero_atlas.webp")
	hero.hframes = 6
	hero.frame = 5
	hero.scale = Vector2.ONE*2.7
	hero.position = Vector2(335,420)
	add_child(hero)
	var tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(hero,"position:y",406.0,1.3)
	tween.tween_property(hero,"position:y",420.0,1.3)

func _process(dt):
	clock += dt
	$Background.position.x = 640+26*sin(clock*0.4)

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept"): _start_game()

func _start_game():
	get_tree().change_scene_to_file("res://scenes/gameplay/bazaar_vertical_slice.tscn")
