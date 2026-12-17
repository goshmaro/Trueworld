class_name MeshLib
extends RefCounted
## Prozedurale Low-Poly-Assets aus Grundkörpern mit Vertexfarben.

static func build(parts: Array, wind := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in parts:
		var a: Array = p[0].get_mesh_arrays()
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var t: Transform3D = p[1]
		var nb := t.basis.inverse().transposed()
		for i in a[Mesh.ARRAY_INDEX]:
			st.set_color(p[2])
			st.set_normal((nb * norms[i]).normalized())
			st.add_vertex(t * verts[i])
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/foliage.gdshader")
	mat.set_shader_parameter("wind", wind)
	st.set_material(mat)
	return st.commit()

static func cone(bottom: float, top: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = bottom
	m.top_radius = top
	m.height = h
	m.radial_segments = 7
	m.rings = 1
	return m

static func ball(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 8
	m.rings = 4
	return m

static func at(x: float, y: float, z: float, s := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_scale(s), Vector3(x, y, z))

static func all() -> Dictionary:
	var trunk := Color(0.38, 0.24, 0.14)
	var pine := Color(0.11, 0.36, 0.24)
	var leaf := Color(0.34, 0.62, 0.20)
	var grass := []
	for i in 5:
		var b := Basis(Vector3.UP, i * 1.3) * Basis(Vector3.RIGHT, 0.35)
		grass.append([cone(0.09, 0.0, 0.9), Transform3D(b, b.y * 0.4), Color(0.42, 0.68, 0.2)])
	var arch := []
	for i in 9:
		var ang := PI * i / 8.0
		arch.append([ball(3.2), at(cos(ang) * 10.0, sin(ang) * 10.0, 0), Color(0.55, 0.47, 0.40)])
	return {
		"pine": build([[cone(0.5, 0.35, 3), at(0, 1.5, 0), trunk], [cone(3, 0, 4), at(0, 4, 0), pine],
			[cone(2.3, 0, 3.5), at(0, 6, 0), pine], [cone(1.6, 0, 3), at(0, 8, 0), pine]], 0.012),
		"oak": build([[cone(0.6, 0.35, 4), at(0, 2, 0), trunk], [ball(2.8), at(0, 5.5, 0), leaf],
			[ball(2.0), at(2, 4.6, 0.5), leaf.darkened(0.12)], [ball(1.9), at(-1.6, 4.8, -0.8), leaf.lightened(0.1)]], 0.014),
		"autumn": build([[cone(0.5, 0.3, 4), at(0, 2, 0), trunk], [ball(2.6), at(0, 5.4, 0), Color(0.90, 0.52, 0.12)],
			[ball(1.9), at(1.7, 4.6, 0.4), Color(0.80, 0.30, 0.10)], [ball(1.7), at(-1.4, 5.0, -0.6), Color(0.95, 0.70, 0.18)]], 0.014),
		"mushroom": build([[cone(1.0, 0.6, 7), at(0, 3.5, 0), Color(0.9, 0.86, 0.76)],
			[ball(4.0), at(0, 7.2, 0, Vector3(1, 0.45, 1)), Color(0.93, 0.34, 0.55)]]),
		"crystal": build([[cone(1.0, 0, 6), at(0, 3, 0), Color(0.35, 0.9, 0.95)],
			[cone(0.6, 0, 3.5), at(1.2, 1.6, 0.3), Color(0.6, 0.65, 1.0)]]),
		"rock": build([[ball(1.4), at(0, 0.4, 0, Vector3(1.3, 0.8, 1)), Color(0.52, 0.50, 0.47)],
			[ball(0.8), at(1.5, 0.2, 0.6), Color(0.45, 0.43, 0.41)]]),
		"arch": build(arch),
		"grass": build(grass, 0.14),
		"flower": build([[cone(0.03, 0.03, 0.6), at(0, 0.3, 0), leaf], [ball(0.16), at(0, 0.65, 0), Color(1.0, 0.82, 0.25)]], 0.12),
	}
