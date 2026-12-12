extends Node3D

# Locally authored, batched geometry. The rack and chest share a small material palette.
const OAK := Color("#594134")
const BOARD := Color("#88634e")
const EDGE := Color("#a37c59")
const IRON := Color("#3e4241")
const BRASS := Color("#c1a16a")
const STONE := Color("#77766b")
const SLATE := Color("#505c56")
const WEATHER_EDGE := Color("#92917b")
const WOOD_GRAIN := preload("res://assets/environment/warden_cache_wood.png")
const STONE_ALBEDO := preload("res://assets/environment/polyhaven/rocky_terrain_02_Diffuse.jpg")
const ROOF_LIFT := .25
const PAPER := Color("#d4bc89")

var lid: Node3D
var key: Node3D
var index: Node3D
var key_target: Marker3D
var lock_target: Marker3D
var _batches: Dictionary = {}
var _motion: Tween

func _ready() -> void:
	var body := StaticBody3D.new()
	body.name = "RackCollision"
	body.collision_layer = 4 | 8
	body.collision_mask = 0
	add_child(body)
	_collider(body, Vector3(0, .13, 0), Vector3(2.54, .26, 1.01))
	for x in [-1.12, 1.12]:
		_collider(body, Vector3(x, .75, -.45), Vector3(.30, 1.50, .26))
	_collider(body, Vector3(0, 1.45 + ROOF_LIFT, -.06), Vector3(2.45, .18, .89))
	_collider(body, Vector3(-.43, .51, .015), Vector3(1.1, .42, .70))
	_build_rack()
	_build_chest()
	_build_key()
	_build_index()
	key_target = _at(self, Vector3(1.0, .47, .63))
	lock_target = _at(self, Vector3(-.42, .58, .64))

func show_stage(value: int, animate: bool) -> void:
	key.visible = value == 0
	index.visible = value >= 2
	var angle := -1.22 if value >= 2 else 0.0
	if is_instance_valid(_motion):
		_motion.kill()
	if animate and not is_equal_approx(lid.rotation.x, angle):
		_motion = create_tween()
		_motion.tween_property(lid, "rotation:x", angle, .34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		lid.rotation.x = angle

func _build_rack() -> void:
	_beveled(SLATE, Vector3(0, .066, 0), Vector3(2.55, .18, 1.02), .075)
	_beveled(STONE, Vector3(0, .215, -.01), Vector3(2.51, .173, .96), .038)
	for side in [-1., 1.]:
		var x: float = 1.11 * side
		_beveled(WEATHER_EDGE, Vector3(x, .329, -.445), Vector3(.37, .105, .33), .035)
		for row in 6:
			var tilt := -.045 if row % 2 else .035
			_beveled(STONE if row % 2 else SLATE, Vector3(x + tilt, .451 + .175 * row, -.45), Vector3(.27 + tilt, .174, .25), .022, Vector3(0, tilt, 0))
		_beveled(WEATHER_EDGE, Vector3(x, 1.29 + .175, -.445), Vector3(.38, .143, .33), .025)
		_beveled(STONE, Vector3(x * .88, 1.258 + ROOF_LIFT, -.05), Vector3(.29, .145, .74), .038, Vector3(.16, 0, 0))
		_beveled(SLATE, Vector3(x, .03, .53), Vector3(.20, .08, .18), .028, Vector3(.07, side * .17, 0))
	_beveled(SLATE, Vector3(0, 1.43 + ROOF_LIFT, -.11), Vector3(2.68, .195, 1.13), .07, Vector3(.18, 0, 0))
	for i in 5:
		var x := -1.02 + i * .51
		_beveled(STONE if i == 1 or i == 4 else SLATE, Vector3(x, 1.52 + ROOF_LIFT + i % 2 * .012, -.14), Vector3(.532, .127, 1.08), .047, Vector3(.18, .012 * (i - 2), 0))
	_beveled(WEATHER_EDGE, Vector3(0, 1.405 + ROOF_LIFT, .409), Vector3(2.32, .055, .065), .017)
	_emblem(Vector3(0, 1.42 + ROOF_LIFT, .464), .082)
	_beveled(BOARD, Vector3(.97, .316, .28), Vector3(.44, .05, .35), .022, Vector3(0, -.09, 0))
	_flush(self)

func _build_chest() -> void:
	var chest := Node3D.new()
	chest.position = Vector3(-.43, .30, .015)
	add_child(chest)
	_beveled(IRON, Vector3(0, .045, 0), Vector3(1.18, .091, .73), .038)
	_box(OAK, Vector3(0, .093, 0), Vector3(1.1, .07, .68))
	for x in [-.52, .52]:
		_box(BOARD, Vector3(x, .23, 0), Vector3(.08, .35, .69))
	for z in [-.31, .31]:
		for i in 3:
			_box(BOARD if i != 1 else OAK, Vector3(0, .122 + i * .109, z), Vector3(1.02, .105, .085))
	for x in [-.43, .43]:
		_box(IRON, Vector3(x, .219, .365), Vector3(.10, .37, .025))
		_box(IRON, Vector3(x, .219, -.364), Vector3(.10, .37, .025))
		for y in [.093, .343]:
			_box(BRASS, Vector3(x, y, .384), Vector3(.036, .036, .018), Vector3(0, 0, .785))
	for y in [.10, .385]:
		_beveled(EDGE, Vector3(0, y, .354), Vector3(1.17, .043, .068), .012)
	for x in [-.314, .314]:
		for y in [.148, .329]:
			_box(BRASS, Vector3(x, y, .355), Vector3(.177, .013, .011))
		_box(EDGE, Vector3(x, .231, .359), Vector3(.091, .091, .017), Vector3(0, 0, .785))
	_beveled(IRON, Vector3(0, .269, .381), Vector3(.226, .226, .066), .027, Vector3(0, 0, .785))
	_emblem(Vector3(0, .278, .426), .073)
	_box(OAK, Vector3(0, .279, .422), Vector3(.022, .061, .017))
	_flush(chest)
	lid = Node3D.new()
	lid.position = Vector3(0, .414, -.34)
	chest.add_child(lid)
	for i in 9:
		var angle := (float(i) - 4.) * .20
		var z := .34 + sin(angle) * .455
		var y := (cos(angle) - .69) * .37
		_box(BOARD if i % 3 else EDGE, Vector3(0, y, z), Vector3(1.145, .067, .104), Vector3(angle, 0, 0))
		for x in [-.52, -.36, .36, .52]:
			_box(IRON, Vector3(x, y + .038, z), Vector3(.076, .026, .106), Vector3(angle, 0, 0))
		if i % 2 == 0:
			for x in [-.36, .36]:
				_box(BRASS, Vector3(x, y + .056, z), Vector3(.023, .012, .023), Vector3(angle, 0, .785))
	_box(IRON, Vector3(0, .035, .674), Vector3(.079, .15, .065))
	_flush(lid)

func _emblem(center: Vector3, radius: float) -> void:
	for corner in 4:
		var angle := PI * .25 + PI * .5 * corner
		var point := center + Vector3(cos(angle), sin(angle), 0) * radius
		_box(BRASS, point, Vector3(radius * 2.0, .016, .014), Vector3(0, 0, angle + PI * .5))

func _build_key() -> void:
	key = Node3D.new()
	key.position = Vector3(.99, .337, .31)
	key.rotation.y = .28
	add_child(key)
	_box(OAK, Vector3.ZERO, Vector3(.32, .024, .218))
	_box(EDGE, Vector3(0, .011, .081), Vector3(.31, .019, .028))
	_box(BRASS, Vector3(-.01, .036, 0), Vector3(.182, .025, .032))
	for z in [-.042, .042]:
		_box(BRASS, Vector3(-.095, .035, z), Vector3(.069, .024, .019))
	_box(BRASS, Vector3(-.129, .035, 0), Vector3(.024, .024, .080))
	for x in [.052, .075]:
		_box(BRASS, Vector3(x, .036, .03), Vector3(.018, .024, .049))
	_flush(key)

func _build_index() -> void:
	index = Node3D.new()
	index.position = Vector3(-.43, .61, .105)
	index.rotation.y = -.15
	add_child(index)
	_box(PAPER, Vector3.ZERO, Vector3(.45, .019, .27))
	for i in 5:
		_box(OAK, Vector3(0, .012, -.094 + .043 * i), Vector3(.35 - .034 * (i % 3), .003, .012))
	_box(BRASS, Vector3(.161, .016, .074), Vector3(.053, .01, .053), Vector3(0, .78, 0))
	_flush(index)

func _box(color: Color, center: Vector3, size: Vector3, rotation := Vector3.ZERO) -> void:
	var box := BoxMesh.new()
	box.size = size
	_append(color, box, center, rotation)

func _beveled(color: Color, center: Vector3, size: Vector3, bevel: float, rotation := Vector3.ZERO) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	var half := size * .5
	for level in 4:
		var inner := bevel * .5 if level == 0 or level == 3 else 0.0
		var x := half.x - inner
		var z := half.z - inner
		var y: float = [-half.y, -half.y + bevel, half.y - bevel, half.y][level]
		rings.append(PackedVector3Array([
			Vector3(-x + bevel, y, -z), Vector3(x - bevel, y, -z),
			Vector3(x, y, -z + bevel), Vector3(x, y, z - bevel),
			Vector3(x - bevel, y, z), Vector3(-x + bevel, y, z),
			Vector3(-x, y, z - bevel), Vector3(-x, y, -z + bevel)]))
	for level in 3:
		for i in 8:
			var j := (i + 1) % 8
			var a := rings[level][i]
			var b := rings[level][j]
			var c := rings[level + 1][j]
			var d := rings[level + 1][i]
			_tri(surface, a, b, c)
			_tri(surface, a, c, d)
	for i in range(1, 7):
		_tri(surface, rings[0][0], rings[0][i + 1], rings[0][i])
		_tri(surface, rings[3][0], rings[3][i], rings[3][i + 1])
	_append(color, surface.commit(), center, rotation)

func _tri(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	if normal.dot(a + b + c) < 0.0:
		var swap := b
		b = c
		c = swap
		normal = -normal
	for point in [a, b, c]:
		surface.set_normal(normal)
		surface.set_uv(Vector2(point.x, point.z if absf(normal.y) > .7 else point.y) + Vector2.ONE * .5)
		surface.add_vertex(point)

func _append(color: Color, mesh: Mesh, center: Vector3, rotation: Vector3) -> void:
	if not _batches.has(color):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[color] = surface
	_batches[color].append_from(mesh, 0, Transform3D(Basis.from_euler(rotation), center))

func _flush(parent: Node3D) -> void:
	var mesh: ArrayMesh
	for shade: Color in _batches:
		mesh = _batches[shade].commit(mesh)
		var material := StandardMaterial3D.new()
		material.albedo_color = shade
		material.metallic = .68 if shade in [IRON, BRASS] else 0.0
		material.roughness = .46 if shade == BRASS else .83
		if shade in [OAK, BOARD, EDGE]:
			material.albedo_texture = WOOD_GRAIN
		elif shade in [STONE, SLATE, WEATHER_EDGE]:
			material.albedo_texture = STONE_ALBEDO
			material.uv1_triplanar = true
			material.uv1_scale = Vector3.ONE * 1.6
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.visibility_range_end = 42.0
	parent.add_child(part)
	_batches.clear()

func _at(parent: Node3D, point: Vector3) -> Marker3D:
	var marker := Marker3D.new()
	marker.position = point
	parent.add_child(marker)
	return marker

func _collider(body: StaticBody3D, center: Vector3, size: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	collider.position = center
	body.add_child(collider)
