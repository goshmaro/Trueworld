class_name ChunkBuilder
extends RefCounted
## Läuft im Worker-Thread: nur Daten erzeugen, keine Nodes.
const SIZE := 128.0

static func build(gen: TerrainGen, coord: Vector2i, res: int, detail: int) -> Dictionary:
	var step := SIZE / res
	var org := Vector2(coord) * SIZE
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	var w := res + 3
	for j in w:
		for i in w:
			# Äußerer Ring = Schürze gegen Lücken zwischen LOD-Stufen
			var lx := clampf((i - 1) * step, 0.0, SIZE)
			var lz := clampf((j - 1) * step, 0.0, SIZE)
			var x := org.x + lx
			var z := org.y + lz
			var h := gen.height(x, z)
			var nor := Vector3(gen.height(x - 2, z) - gen.height(x + 2, z), 4.0,
				gen.height(x, z - 2) - gen.height(x, z + 2)).normalized()
			var skirt := i == 0 or j == 0 or i == w - 1 or j == w - 1
			v.append(Vector3(lx, h - (8.0 if skirt else 0.0), lz))
			n.append(nor)
			c.append(gen.color(x, z, h, nor.y))
	for j in w - 1:
		for i in w - 1:
			var a := j * w + i
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = idx
	return {"arrays": arrays, "veg": scatter(gen, coord, detail)}

static func scatter(gen: TerrainGen, coord: Vector2i, detail: int) -> Dictionary:
	var out := {}
	var rng := RandomNumberGenerator.new()
	var org := Vector2(coord) * SIZE
	# [Anzahl, Zufalls-Offset]; detail 0 = nah, 1 = mittel
	var layers := [[650, 1]]
	if detail == 0:
		layers.append([2600, 2])
	for layer in layers:
		rng.seed = hash(Vector3i(coord.x, coord.y, layer[1]))
		for k in layer[0]:
			var lx := rng.randf() * SIZE
			var lz := rng.randf() * SIZE
			var x := org.x + lx
			var z := org.y + lz
			var h := gen.height(x, z)
			if h < 2.5 or h > 110.0:
				continue
			var steep := absf(gen.height(x + 2, z) - h) + absf(gen.height(x, z + 2) - h) > 1.8
			var magic := gen.magic_at(x, z) > 0.5
			var wood := gen.forest.get_noise_2d(x, z)
			var kind := ""
			if layer[1] == 2:
				if steep: continue
				kind = "flower" if rng.randf() < 0.07 else "grass"
			elif (steep and h > 8.0 and rng.randf() < 0.4) or rng.randf() < 0.006:
				kind = "rock"
			elif magic:
				if rng.randf() < 0.25: kind = "mushroom" if rng.randf() < 0.6 else "crystal"
			elif rng.randf() < 0.002 * 3:
				kind = "arch"
			elif not steep and (wood > 0.05 or rng.randf() < 0.015):
				kind = "pine" if h > 28.0 or rng.randf() < 0.35 else "oak"
				if kind == "oak" and gen.magic.get_noise_2d(x + 3000.0, z) > 0.2:
					kind = "autumn"
			if kind == "":
				continue
			var s := rng.randf_range(0.7, 1.5)
			var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(lx, h - 0.2, lz))
			if not out.has(kind):
				out[kind] = []
			out[kind].append(t)
	return out
