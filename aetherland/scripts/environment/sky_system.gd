class_name SkySystem
extends Node3D
## Sonne, Tageszeit, Himmel mit Wolken, Nebel. T = Zeit anhalten.
var sun := DirectionalLight3D.new()
var env := Environment.new()
var hour := 10.0
var running := true

func _ready() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.48, 0.88)
	sky_mat.sky_horizon_color = Color(0.72, 0.84, 0.95)
	sky_mat.ground_horizon_color = Color(0.72, 0.84, 0.95)
	var noise := NoiseTexture2D.new()
	noise.width = 1024
	noise.height = 512
	noise.seamless = true
	noise.noise = FastNoiseLite.new()
	noise.noise.frequency = 0.008
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.5, 0.8])
	ramp.colors = PackedColorArray([Color.BLACK, Color.WHITE])
	noise.color_ramp = ramp
	sky_mat.sky_cover = noise
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.glow_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color(0.68, 0.80, 0.94)
	env.fog_density = 0.0009
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 400.0
	add_child(sun)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.physical_keycode == KEY_T:
		running = not running

func _process(dt: float) -> void:
	if running:
		hour = fmod(hour + dt / 60.0, 24.0)
	var elev := sin((hour - 6.0) / 24.0 * TAU)
	sun.rotation = Vector3(-elev * 1.1, (hour - 12.0) * 0.2, 0)
	var day := smoothstep(-0.05, 0.25, elev)
	sun.shadow_enabled = GameSettings.data.shadows > 0
	sun.light_energy = day * 1.3
	sun.light_color = Color(1.0, 0.55, 0.30).lerp(Color(1.0, 0.95, 0.86), smoothstep(0.1, 0.6, elev))
	env.background_energy_multiplier = lerpf(0.08, 1.0, day)
	env.fog_light_energy = lerpf(0.08, 1.0, day)
