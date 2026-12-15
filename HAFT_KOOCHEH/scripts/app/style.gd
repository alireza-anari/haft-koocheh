extends RefCounted

const FONT = preload("res://assets/bazaar/font.ttf")
const SAVE = "user://bazaar.cfg"

static func read(key:String, fallback):
	var cfg = ConfigFile.new()
	cfg.load(SAVE)
	return cfg.get_value("game",key,fallback)

static func save(key:String,value):
	var cfg = ConfigFile.new()
	cfg.load(SAVE)
	cfg.set_value("game",key,value)
	if cfg.save(SAVE)!=OK: push_warning("Could not save Bazaar preferences")

static func box(fill:String,edge:String,radius:int=16):
	var s = StyleBoxFlat.new()
	s.bg_color = Color(fill)
	s.border_color = Color(edge)
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color("100b2066")
	s.shadow_size = 8
	return s

static func decorate(parent):
	for child in parent.get_children():
		if child is Label:
			child.add_theme_font_override("font",FONT)
			child.add_theme_constant_override("outline_size",6)
			child.add_theme_color_override("font_outline_color",Color("151527"))
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if child is Button:
			child.focus_mode = Control.FOCUS_NONE
			child.add_theme_font_override("font",FONT)
			child.add_theme_font_size_override("font_size",23)
			var primary = child.name in ["PlayButton","RetryButton","ResumeButton"]
			child.add_theme_stylebox_override("normal",box("066864" if primary else "181932ef","ffcd82" if primary else "be9062"))
			child.add_theme_stylebox_override("hover",box("14877a","ffe09f"))
			child.add_theme_stylebox_override("pressed",box("784136","ffc979"))
			child.add_theme_color_override("font_color",Color("fff1d2"))
		decorate(child)

static func music(parent):
	AudioServer.set_bus_mute(0,read("mute",false))
	var m = AudioStreamPlayer.new()
	parent.add_child(m)
	m.stream = preload("res://assets/bazaar/theme.ogg")
	m.stream.loop = true
	m.volume_db = -12
	if AudioServer.get_driver_name() != "Dummy": m.play()
	return m

static func sound_button(parent,pos):
	var button = Button.new()
	button.name = "Sound"
	button.position = pos
	button.size = Vector2(158,55)
	parent.add_child(button)
	var refresh = func(): button.text = "صدا خاموش" if AudioServer.is_bus_mute(0) else "صدا روشن"
	refresh.call()
	button.pressed.connect(func():
		AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
		save("mute",AudioServer.is_bus_mute(0))
		refresh.call())
