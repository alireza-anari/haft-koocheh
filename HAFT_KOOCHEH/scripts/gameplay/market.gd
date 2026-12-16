extends Node2D

const SKY = preload("res://assets/bazaar/sunset.jpg")
const SECTIONS = [160, 3700, 7550]
const END = 11400
const GAPS = [[850,950],[1950,2000],[3000,3100],[4580,4700],[5810,5900],[6880,7010],[8440,8570],[9470,9590],[10700,10840]]
const CRATES = [580,2350,4160,5480,6300,7950,8870,10000,11090]
const TRAPS = [1710,3370,5100,6590,7330,8230,9170,10380]
const LOOT = [510,600,900,1440,1710,1975,2350,3050,4160,4640,5100,5480,5855,6300,6945,7330,7950,8230,8505,8870,9530,10000,10770,11090]
var elapsed := 0.0
var sparks: Array = []
var camera_x := 0.0
var previous_player_x := 160.0
var current_player_x := 160.0
var render_player_x := 160.0
var checkpoint := 0

func _ready():
	process_physics_priority = 1
	checkpoint = get_parent().get_meta("checkpoint",0)
	$Start.position.x = SECTIONS[checkpoint]
	$Finish.position.x = END
	for n in get_children():
		if n.name.begins_with("Background") or n.name.begins_with("Gap"):
			n.hide()
	var left := -150
	for i in range(GAPS.size()+1):
		var right:int = GAPS[i][0] if i<GAPS.size() else END+1250
		var ground = get_node("Ground0%d"%(i+1)) if i<4 else $Ground01.duplicate()
		if i>=4: add_child(ground)
		var shape = RectangleShape2D.new()
		shape.size = Vector2(right-left,120)
		ground.get_node("CollisionShape2D").shape = shape
		ground.position = Vector2((left+right)*0.5,660)
		if i<GAPS.size(): left = GAPS[i][1]
	for i in range(2,CRATES.size()):
		var crate = $Crate01.duplicate()
		crate.position.x = CRATES[i]
		add_child(crate)
	$Hazard02.position.x = TRAPS[1]
	for i in range(2,TRAPS.size()):
		var trap = preload("res://scenes/obstacles/market_hazard.tscn").instantiate()
		trap.position = Vector2(TRAPS[i],576)
		trap.hazard_id = "spikes_%d"%i
		add_child(trap)
	for i in LOOT.size():
		var coin = get_node("Coin%02d"%(i+1)) if i<8 else preload("res://scenes/collectibles/coin.tscn").instantiate()
		if i>=8: add_child(coin)
		coin.coin_id = "market_coin_%02d"%(i+1)
		coin.position = Vector2(LOOT[i],500 if i==0 else (568 if i==3 else 474))
		if i<8*checkpoint:
			coin.free()
		else:
			coin.collected.connect(func(_id): burst(coin.position,16))
	$Player.z_index = 4
	$Player.position = $Start.position
	reset_render_follow()
	$Player/Camera2D.position_smoothing_enabled = false
	$Player/Camera2D.limit_top = 0
	$Player/Camera2D.limit_bottom = 720
	$Player.landed.connect(func(): burst($Player.position,7))
	$Player.jumped.connect(func(): burst($Player.position,5))

func burst(at:Vector2,count:int):
	for i in count:
		sparks.append([at,Vector2(randf_range(-120,95),randf_range(-165,-36)),0.38,randf_range(1.3,4)])

func _physics_process(_delta: float) -> void:
	# Run after PlayerController (priority 0) to capture the completed physics tick.
	previous_player_x = current_player_x
	current_player_x = $Player.position.x

func _process(dt):
	elapsed += dt
	_update_render_follow(Engine.get_physics_interpolation_fraction())
	for p in sparks:
		p[0] += p[1]*dt
		p[1].y += dt*440
		p[2] -= dt
	while sparks.size() and sparks[0][2]<=0: sparks.pop_front()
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

func _draw():
	var x = camera_x
	var tint = Color.WHITE.lerp(Color("ffb08d"),smoothstep(3250,4500,x)).lerp(Color("9096e9"),smoothstep(6950,8150,x))
	var scroll = x*0.32+150
	var tile = floori(scroll/1440)
	for i in range(tile,tile+2):
		var start = x+i*1440-scroll
		if i%2==0: draw_texture_rect(SKY,Rect2(start,-15,1441,720),false,tint)
		if i%2!=0: draw_texture_rect(SKY,Rect2(start,-15,-1441,720),false,tint)
	draw_rect(Rect2(x-8,0,1300,720),Color(0.06,0.035,0.12,0.21))
	for i in 48:
		var pos = Vector2(x+fposmod(i*119.3-x*0.65+elapsed*11,1290),fposmod(i*231-elapsed*18,580))
		draw_circle(pos,1.8,Color(1,0.8,0.4,0.48+0.38*sin(elapsed*3+i)))
	draw_rect(Rect2(x-8,600,1300,122),Color("140f21"))
	for i in range(floori(x/84)-1,floori(x/84)+17):
		var a = i*84
		draw_rect(Rect2(a,600,83,23),Color("ad6440") if i%3 else Color("c9804b"))
		draw_rect(Rect2(a,600,83,5),Color("ffce83"))
		draw_rect(Rect2(a,624,83,8),Color("473040"))
		for j in 2:
			draw_rect(Rect2(a+42*j,634+42*j,82,40),Color("422938") if (i+j)%3 else Color("513039"))
	for g in GAPS:
		if g[0]>x+1320 or g[1]<x: continue
		var w = g[1]-g[0]
		draw_rect(Rect2(g[0],600,w,121),Color("100e1d"))
		for a in [g[0]-6,g[1]]:
			draw_rect(Rect2(a,600,6,78),Color("f38e48"))
		for a in range(g[0]+10,g[1],20):
			draw_colored_polygon(PackedVector2Array([Vector2(a-10,720),Vector2(a,665),Vector2(a+9,720)]),Color("9c7071"))
			draw_line(Vector2(a-9,720),Vector2(a,665),Color("ffc393"),2,true)
	# Gold inlays mark the take-off window, following the fixed jump arc.
	for center in CRATES + TRAPS + [900,1975,3050,4640,5855,6945,8505,9530,10770]:
		var mark = center-110
		if abs(mark-x-640)>700: continue
		for dx in [-17,0,17]:
			var pos = Vector2(mark+dx,613)
			draw_colored_polygon(PackedVector2Array([pos+Vector2(-7,0),pos+Vector2(0,-7),pos+Vector2(7,0),pos+Vector2(0,7)]),Color("ffeb99"))
	for a in TRAPS:
		if abs(a-x-640)<720: draw_circle(Vector2(a,580),42+3*sin(elapsed*6),Color(1,0.18,0.06,0.24))
	for a in SECTIONS.slice(1):
		if abs(a-x-640)<730:
			draw_line(Vector2(a,0),Vector2(a,235),Color("352033"),4)
			for r in [80,48,30]: draw_circle(Vector2(a,248),r,Color(1,0.72,0.15,0.15))
			draw_colored_polygon(PackedVector2Array([Vector2(a,212),Vector2(a+24,248),Vector2(a,284),Vector2(a-24,248)]),Color("ffdc84"))
	if $Player.is_on_floor():
		draw_set_transform(Vector2(render_player_x,599),0,Vector2(1,0.16))
		draw_circle(Vector2.ZERO,39,Color(0.1,0.04,0.08,0.6))
		draw_set_transform(Vector2.ZERO)
	for p in sparks: draw_circle(p[0],p[3],Color(1,0.79,0.42,p[2]*2.6))
