extends Node3D

const GOLD := Color(1.0, 0.84, 0.45)
var gen := TerrainGen.new(1337)
var cam := Camera3D.new()
var sky := SkySystem.new()
var focus := Vector3.ZERO
var angle := 0.6
var ui := Control.new()
var panel := PanelContainer.new()
var content := VBoxContainer.new()
var fade := ColorRect.new()
var beep := AudioStreamPlayer.new()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameSettings.load_file()
	GameSettings.apply(get_tree())
	_world()
	_interface()
	create_tween().tween_property(fade, "color:a", 0.0, 1.8)

func _world() -> void:
	for i in 400:
		var p := Vector2.from_angle(i * 0.5) * i * 3.0
		if gen.height(p.x, p.y) < -3.0:
			focus = Vector3(p.x, 6, p.y)
			break
	add_child(cam)
	cam.far = 3000.0
	cam.fov = 65.0
	_move_camera()
	add_child(sky)
	sky.running = false
	sky.hour = 9.0
	var world := WorldStreamer.new()
	world.gen = gen
	world.target = cam
	add_child(world)

func _move_camera() -> void:
	var p := focus + Vector3(cos(angle), 0, sin(angle)) * 75.0
	p.y = maxf(gen.height(p.x, p.z), 0.0) + 24.0
	cam.position = p
	cam.look_at(focus)

func _process(dt: float) -> void:
	angle += dt * 0.015
	_move_camera()
	sky.env.sky_rotation.y += dt * 0.006

func _interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Cinzel", "Palatino Linotype", "Georgia", "serif"])
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = 22
	for state in ["normal", "hover", "pressed", "focus"]:
		var on: bool = state != "normal"
		theme.set_stylebox(state, "Button", _box(Color(0.10, 0.30, 0.28, 0.95) if on else Color(0.04, 0.09, 0.14, 0.82), GOLD if on else Color(GOLD, 0.35)))
	theme.set_color("font_hover_color", "Button", GOLD)
	theme.set_color("font_focus_color", "Button", GOLD)
	theme.set_stylebox("panel", "PanelContainer", _box(Color(0.03, 0.07, 0.11, 0.92), Color(GOLD, 0.6)))
	ui.theme = theme
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)
	var title := Label.new()
	title.text = "TRUEWORLD"
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.15))
	title.add_theme_constant_override("outline_size", 18)
	title.position = Vector2(90, 60)
	ui.add_child(title)
	var menu := VBoxContainer.new()
	menu.position = Vector2(100, 250)
	menu.add_theme_constant_override("separation", 14)
	ui.add_child(menu)
	_button(menu, "Neues Spiel", func():
		SaveManager.new_game()
		_start())
	var saves := SaveManager.list()
	var cont := _button(menu, "Spiel fortsetzen", func():
		SaveManager.select(saves[0])
		_start())
	cont.disabled = saves.is_empty()
	_button(menu, "Spiel laden", _show_load)
	_button(menu, "Einstellungen", _show_settings)
	_button(menu, "Credits", _show_credits)
	_button(menu, "Spiel beenden", func(): get_tree().quit())
	panel.position = Vector2(560, 250)
	panel.custom_minimum_size = Vector2(520, 0)
	panel.visible = false
	ui.add_child(panel)
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(3000)
	for i in 1500:
		bytes.encode_s16(i * 2, int(sin(i * 0.25) * 3500.0 * (1.0 - i / 1500.0)))
	wav.data = bytes
	beep.stream = wav
	beep.bus = "SFX"
	add_child(beep)

func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(12)
	s.set_content_margin_all(14)
	return s

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(340, 58)
	b.mouse_entered.connect(func():
		if b.disabled: return
		beep.play()
		b.pivot_offset = b.size / 2
		b.create_tween().tween_property(b, "scale", Vector2.ONE * 1.06, 0.12))
	b.mouse_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.12))
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _start() -> void:
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.6)
	t.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/main.tscn"))

func _open(heading: String) -> void:
	for c in content.get_children():
		c.queue_free()
	panel.visible = true
	panel.modulate.a = 0.0
	panel.create_tween().tween_property(panel, "modulate:a", 1.0, 0.25)
	_label(heading).add_theme_color_override("font_color", GOLD)

func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	content.add_child(l)
	return l

func _close_button() -> void:
	_button(content, "Zurück", func(): panel.visible = false)

func _show_load() -> void:
	_open("Spiel laden")
	var saves := SaveManager.list()
	if saves.is_empty():
		_label("Noch keine Spielstände vorhanden.")
	for d in saves.slice(0, 5):
		_button(content, d.date, func():
			SaveManager.select(d)
			_start())
	_close_button()

func _show_settings() -> void:
	_open("Einstellungen")
	content.add_child(SettingsMenu.new())
	_close_button()

func _show_credits() -> void:
	_open("Credits")
	_label("Idee und Entwicklung: goshmaro\nProgrammierhilfe: Claude (Anthropic)\nEngine: Godot")
	_close_button()
