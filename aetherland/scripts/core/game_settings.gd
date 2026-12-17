class_name GameSettings
extends RefCounted
const PATH := "user://settings.cfg"
const RESOLUTIONS := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
static var data := {"resolution": 1, "window_mode": 0, "vsync": true, "fps": 0, "quality": 2, "textures": 2,
	"shadows": 2, "view": 8, "msaa": 1, "render_scale": 1.0, "volume": 0.8, "music": 0.7, "sfx": 0.8,
	"ambient": 0.6, "sensitivity": 1.0}

static func load_file() -> void:
	var c := ConfigFile.new()
	c.load(PATH)
	for k in data:
		data[k] = c.get_value("main", k, data[k])
	InputBindings.load_from(c)
	for bus in ["Music", "SFX", "Ambient"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)

static func preset(q: int) -> void:
	data.merge({"quality": q, "textures": q, "shadows": q, "view": [5, 6, 8, 10][q],
		"msaa": [0, 0, 1, 2][q], "render_scale": [0.7, 0.85, 1.0, 1.0][q]}, true)

static func apply(tree: SceneTree) -> void:
	var buses := {"Master": "volume", "Music": "music", "SFX": "sfx", "Ambient": "ambient"}
	for bus in buses:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(data[buses[bus]]))
	var root := tree.root
	root.scaling_3d_scale = data.render_scale
	root.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][data.msaa]
	root.texture_mipmap_bias = [2.0, 1.0, 0.0, -0.5][data.textures]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096, 8192][data.shadows], true)
	Engine.max_fps = data.fps
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if data.vsync else DisplayServer.VSYNC_DISABLED)
	var mode: int = [DisplayServer.WINDOW_MODE_WINDOWED, DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN][data.window_mode]
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	var size: Vector2i = RESOLUTIONS[data.resolution]
	if data.window_mode == 0 and DisplayServer.window_get_size() != size:
		DisplayServer.window_set_size(size)
		root.move_to_center()

static func store() -> void:
	var c := ConfigFile.new()
	for k in data:
		c.set_value("main", k, data[k])
	for k in InputBindings.codes:
		c.set_value("keys", k, InputBindings.codes[k])
	c.save(PATH)
