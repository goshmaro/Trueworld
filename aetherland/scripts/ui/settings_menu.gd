class_name SettingsMenu
extends VBoxContainer
var tabs := TabContainer.new()
var waiting := ""
var key_buttons := {}

func _ready() -> void:
	tabs.custom_minimum_size = Vector2(560, 430)
	add_child(tabs)
	_build()

func _build() -> void:
	for c in tabs.get_children():
		tabs.remove_child(c)
		c.queue_free()
	var levels := ["Niedrig", "Mittel", "Hoch", "Ultra"]
	var g := _page("Grafik")
	_option(g, "Grafikqualität", "quality", levels, [0, 1, 2, 3])
	_option(g, "Auflösung (Fenster)", "resolution", ["1280×720", "1600×900", "1920×1080", "2560×1440"], [0, 1, 2, 3])
	_option(g, "Anzeigemodus", "window_mode", ["Fenster", "Vollbild (randlos)", "Vollbild (exklusiv)"], [0, 1, 2])
	_option(g, "V-Sync", "vsync", ["Aus", "Ein"], [false, true])
	_option(g, "FPS-Limit", "fps", ["Unbegrenzt", "30", "60", "120", "144"], [0, 30, 60, 120, 144])
	_option(g, "Texturqualität", "textures", levels, [0, 1, 2, 3])
	_option(g, "Schatten", "shadows", levels, [0, 1, 2, 3])
	_option(g, "Sichtweite", "view", levels, [5, 6, 8, 10])
	_option(g, "Anti-Aliasing", "msaa", ["Aus", "MSAA 2×", "MSAA 4×"], [0, 1, 2])
	var a := _page("Audio")
	for s in [["Gesamtlautstärke", "volume"], ["Musik", "music"], ["Soundeffekte", "sfx"], ["Umgebung", "ambient"]]:
		_slider(a, s[0], s[1], 0.0, 1.0)
	var k := _page("Steuerung")
	_slider(k, "Mausempfindlichkeit", "sensitivity", 0.3, 2.0)
	for group in InputBindings.LIST:
		var head := Label.new()
		head.text = "— %s —" % group
		k.add_child(head)
		for action in InputBindings.LIST[group]:
			var b := Button.new()
			b.text = InputBindings.text(action[0])
			b.custom_minimum_size.x = 220
			b.pressed.connect(func():
				waiting = action[0]
				b.text = "Taste drücken …")
			key_buttons[action[0]] = b
			_row(k, action[1], b)
	var reset := Button.new()
	reset.text = "Standardbelegung"
	reset.pressed.connect(func():
		for action in InputBindings.all():
			InputBindings.set_code(action[0], action[2])
		_refresh_keys())
	k.add_child(reset)

func _page(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	tabs.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	return box

func _row(parent: Control, text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	row.add_child(control)
	parent.add_child(row)

func _option(parent: Control, text: String, key: String, names: Array, values: Array) -> void:
	var o := OptionButton.new()
	for n in names:
		o.add_item(n)
	o.select(values.find(GameSettings.data[key]))
	o.item_selected.connect(func(i):
		if key == "quality":
			GameSettings.preset(i)
			_save()
			_build.call_deferred()
		else:
			GameSettings.data[key] = values[i]
			_save())
	_row(parent, text, o)

func _slider(parent: Control, text: String, key: String, low: float, high: float) -> void:
	var box := HBoxContainer.new()
	var s := HSlider.new()
	s.custom_minimum_size.x = 220
	s.min_value = low
	s.max_value = high
	s.step = 0.05
	s.value = GameSettings.data[key]
	var value := Label.new()
	value.text = "%d %%" % roundi(s.value * 100)
	value.custom_minimum_size.x = 70
	s.value_changed.connect(func(v):
		value.text = "%d %%" % roundi(v * 100)
		GameSettings.data[key] = v
		_save())
	box.add_child(s)
	box.add_child(value)
	_row(parent, text, box)

func _save() -> void:
	GameSettings.apply(get_tree())
	GameSettings.store()

func _input(e: InputEvent) -> void:
	if waiting == "" or not e.is_pressed():
		return
	var code := 0
	if e is InputEventKey:
		code = e.physical_keycode
	elif e is InputEventMouseButton:
		code = -e.button_index
	else:
		return
	if code != KEY_ESCAPE or waiting == "pause":
		InputBindings.rebind(waiting, code)
	waiting = ""
	get_viewport().set_input_as_handled()
	_refresh_keys()

func _refresh_keys() -> void:
	for id in key_buttons:
		key_buttons[id].text = InputBindings.text(id)
	GameSettings.store()
