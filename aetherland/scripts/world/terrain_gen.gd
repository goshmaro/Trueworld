class_name TerrainGen
extends RefCounted
## Höhen und Biome. Wasserspiegel liegt bei y = 0.
var base := FastNoiseLite.new()
var hill := FastNoiseLite.new()
var ridge := FastNoiseLite.new()
var river := FastNoiseLite.new()
var forest := FastNoiseLite.new()
var magic := FastNoiseLite.new()

func _init(s: int) -> void:
	_setup(base, s, 0.0006, 4)
	_setup(hill, s + 1, 0.004, 4)
	_setup(ridge, s + 2, 0.0018, 5)
	ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_setup(river, s + 3, 0.0011, 2)
	_setup(forest, s + 4, 0.003, 3)
	_setup(magic, s + 5, 0.0009, 2)

func _setup(n: FastNoiseLite, s: int, f: float, o: int) -> void:
	n.seed = s
	n.frequency = f
	n.fractal_octaves = o

func height(x: float, z: float) -> float:
	# Flache Ebenen, Berge nur in eigenen Gebirgszonen
	var h := 9.0 + base.get_noise_2d(x, z) * 32.0 + hill.get_noise_2d(x, z) * 3.5
	var m := smoothstep(0.12, 0.45, base.get_noise_2d(x + 5000.0, z))
	var peak := maxf(ridge.get_noise_2d(x, z) * 0.5 + 0.5, 0.0)
	h += m * (pow(peak, 3.0) * 290.0 + 12.0)
	var low := 1.0 - smoothstep(20.0, 40.0, h)
	var lake := smoothstep(0.28, 0.46, forest.get_noise_2d(x * 0.6 + 900.0, z * 0.6))
	h = lerpf(h, -7.0, lake * low)
	var d := absf(river.get_noise_2d(x, z))
	h = lerpf(h, 2.0, (1.0 - smoothstep(0.03, 0.16, d)) * low)
	return lerpf(h, -5.0, (1.0 - smoothstep(0.025, 0.06, d)) * low)

func magic_at(x: float, z: float) -> float:
	return smoothstep(0.2, 0.35, magic.get_noise_2d(x, z))

func color(x: float, z: float, h: float, ny: float) -> Color:
	var v := hill.get_noise_2d(x * 5.0, z * 5.0)
	var warm := magic.get_noise_2d(x + 3000.0, z)
	var c := Color(0.33, 0.56, 0.17).lerp(Color(0.48, 0.66, 0.20), v + 0.5)
	c = c.lerp(Color(0.72, 0.62, 0.26), smoothstep(0.12, 0.3, warm))
	c = c.lerp(Color(0.18, 0.38, 0.15), smoothstep(-0.02, 0.2, forest.get_noise_2d(x, z)))
	c = c.lerp(Color(0.46, 0.30, 0.62), magic_at(x, z))
	c = c.lerp(Color(0.86, 0.76, 0.52), 1.0 - smoothstep(0.8, 2.6, h + v))
	c = c.lerp(Color(0.46, 0.43, 0.41), 1.0 - smoothstep(0.70, 0.86, ny))
	return c.lerp(Color(0.95, 0.97, 1.0), smoothstep(105.0, 135.0, h + v * 25.0) * smoothstep(0.5, 0.72, ny))
