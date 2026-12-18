class_name TerrainMesher
extends RefCounted
## Generates organic, chamfered, rocky-faceted 3D ArrayMesh slabs with flat walkable tops and sculpted craggy undersides.

static var _cache: Dictionary = {}


static func build_cliff_mesh(size: Vector3, seed_val: int = 1) -> ArrayMesh:
	var key := "cliff_%.1f_%.1f_%.1f_%d" % [size.x, size.y, size.z, seed_val % 5]
	if _cache.has(key):
		return _cache[key]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5

	var seg_x := clampi(int(roundf(size.x / 2.0)), 3, 18)
	var rings := 5 # Top inner, Top lip overhang, Mid upper, Mid lower, Bottom tapered crag
	var ring_y := [hy, hy - minf(0.22, hy * 0.28), hy * 0.15, -hy * 0.52, -hy]
	var ring_sx := [1.0, 1.03, 0.98, 0.92, 0.78]
	var ring_sz := [1.0, 1.04, 0.98, 0.90, 0.74]

	# Build perimeter ring vertices along top->bottom
	var perim_rings: Array = []
	for r in range(rings):
		var pts: Array[Vector3] = []
		var py: float = ring_y[r]
		var sx: float = ring_sx[r]
		var sz: float = ring_sz[r]
		var amp := 0.0 if r == 0 else (0.14 if r == 1 else 0.28)
		# Front edge (-X -> +X at +hz), Right, Back (+X -> -X at -hz), Left
		for i in range(seg_x):
			var t := float(i) / float(seg_x)
			var px := lerpf(-hx * sx, hx * sx, t)
			var nz := sin(px * 0.9 + float(seed_val) + float(r) * 1.7) * amp
			pts.append(Vector3(px, py, hz * sz + nz))
		for i in range(2):
			var t := float(i) / 2.0
			var pz := lerpf(hz * sz, -hz * sz, t)
			var nx := cos(pz * 1.4 + float(seed_val) + float(r)) * amp
			pts.append(Vector3(hx * sx + nx, py, pz))
		for i in range(seg_x):
			var t := float(i) / float(seg_x)
			var px := lerpf(hx * sx, -hx * sx, t)
			var nz := sin(px * 0.9 - float(seed_val) + float(r) * 1.3) * amp
			pts.append(Vector3(px, py, -hz * sz - nz))
		for i in range(2):
			var t := float(i) / 2.0
			var pz := lerpf(-hz * sz, hz * sz, t)
			var nx := cos(pz * 1.4 - float(seed_val) + float(r)) * amp
			pts.append(Vector3(-hx * sx - nx, py, pz))
		perim_rings.append(pts)

	var p_count: int = perim_rings[0].size()
	for r in range(rings - 1):
		var r0: Array = perim_rings[r]
		var r1: Array = perim_rings[r + 1]
		for i in range(p_count):
			var ni := (i + 1) % p_count
			var a: Vector3 = r0[i]
			var b: Vector3 = r0[ni]
			var c: Vector3 = r1[ni]
			var d: Vector3 = r1[i]
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(b)
			st.add_vertex(a)
			st.add_vertex(d)
			st.add_vertex(c)

	# Flat walkable top cap
	var top_ring: Array = perim_rings[0]
	var top_center := Vector3(0, hy, 0)
	for i in range(p_count):
		var ni := (i + 1) % p_count
		st.add_vertex(top_center)
		st.add_vertex(top_ring[i])
		st.add_vertex(top_ring[ni])

	# Tapered underside cap
	var bot_ring: Array = perim_rings[rings - 1]
	var bot_center := Vector3(0, -hy * 1.05, 0)
	for i in range(p_count):
		var ni := (i + 1) % p_count
		st.add_vertex(bot_center)
		st.add_vertex(bot_ring[ni])
		st.add_vertex(bot_ring[i])

	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh
