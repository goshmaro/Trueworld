class_name WorldStreamer
extends Node3D
## Lädt Chunks rund um die Kamera, mit 3 LOD-Stufen.
const MAX_JOBS := 4
var gen: TerrainGen
var target: Node3D
var meshes := MeshLib.all()
var chunks := {}  # coord -> {node, lod}
var jobs := {}    # coord -> {task, lod, data}
var terrain_mat := ShaderMaterial.new()
var water: MeshInstance3D

func _ready() -> void:
	terrain_mat.shader = load("res://shaders/terrain.gdshader")
	var tex := NoiseTexture2D.new()
	tex.seamless = true
	tex.noise = FastNoiseLite.new()
	tex.noise.frequency = 0.02
	terrain_mat.set_shader_parameter("noise_tex", tex)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 4000.0
	plane.subdivide_width = 400
	plane.subdivide_depth = 400
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader")
	plane.material = mat
	water = MeshInstance3D.new()
	water.mesh = plane
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

func _process(_dt: float) -> void:
	var p := target.global_position
	water.position = Vector3(snappedf(p.x, 10.0), 0, snappedf(p.z, 10.0))
	var center := Vector2i(floori(p.x / ChunkBuilder.SIZE), floori(p.z / ChunkBuilder.SIZE))
	for coord in jobs.keys():
		var job: Dictionary = jobs[coord]
		if WorkerThreadPool.is_task_completed(job.task):
			WorkerThreadPool.wait_for_task_completion(job.task)
			_spawn(coord, job.lod, job.data)
			jobs.erase(coord)
	var wanted := {}
	var RADIUS: int = GameSettings.data.view
	for z in range(-RADIUS, RADIUS + 1):
		for x in range(-RADIUS, RADIUS + 1):
			var d := maxi(absi(x), absi(z))
			wanted[center + Vector2i(x, z)] = 0 if d <= 1 else (1 if d <= 3 else 2)
	for coord in chunks.keys():
		if not wanted.has(coord):
			chunks[coord].node.queue_free()
			chunks.erase(coord)
	var keys := wanted.keys()
	keys.sort_custom(func(a, b): return Vector2(a - center).length_squared() < Vector2(b - center).length_squared())
	for coord in keys:
		if jobs.size() >= MAX_JOBS:
			break
		var lod: int = wanted[coord]
		if jobs.has(coord) or (chunks.has(coord) and chunks[coord].lod == lod):
			continue
		var job := {"lod": lod, "data": {}}
		job.task = WorkerThreadPool.add_task(_work.bind(job.data, coord, lod))
		jobs[coord] = job

func _work(data: Dictionary, coord: Vector2i, lod: int) -> void:
	data.merge(ChunkBuilder.build(gen, coord, [64, 32, 16][lod], lod))

func _spawn(coord: Vector2i, lod: int, data: Dictionary) -> void:
	if chunks.has(coord):
		chunks[coord].node.queue_free()
	var node := Node3D.new()
	node.position = Vector3(coord.x, 0, coord.y) * ChunkBuilder.SIZE
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data.arrays)
	mesh.surface_set_material(0, terrain_mat)
	var ground := MeshInstance3D.new()
	ground.mesh = mesh
	node.add_child(ground)
	for kind in data.veg:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[kind]
		var list: Array = data.veg[kind]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		if kind == "grass" or kind == "flower":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 220.0
		node.add_child(mi)
	add_child(node)
	chunks[coord] = {"node": node, "lod": lod}

func _exit_tree() -> void:
	for job in jobs.values():
		WorkerThreadPool.wait_for_task_completion(job.task)
