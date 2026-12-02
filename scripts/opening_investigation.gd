extends Node3D

const DATA := preload("res://scripts/chapter_investigation.gd")
const SHORE_STONE := preload("res://scripts/chapter_opening_clues.gd").SHORE_STONE
const BELL_POST := Vector3(-16, 0, 16)
const REACH_SQUARED := 2.05 * 2.05

var game
var targets: Dictionary = {}
var notice := {}
var _notice_until := 0
var _batches: Dictionary = {}
var _structure: StaticBody3D

func _ready() -> void:
	name = "OpeningInvestigation"
	var shore: Vector3 = game.landscape.ground_point(SHORE_STONE)
	var post: Vector3 = game.landscape.ground_point(BELL_POST)
	targets[DATA.ASH] = shore + Vector3.UP * .45
	targets[DATA.ROPE] = post + Vector3(-1.18, .65, .24)
	targets[DATA.WARNING] = post + Vector3(1.20, .90, .24)
	targets[DATA.FOOTING] = game.landscape.ground_point(post + Vector3(0, 0, 2.10)) + Vector3.UP * .13
	_build_post(post)
	_structure = StaticBody3D.new()
	_structure.name = "ShoreClueStone"
	_structure.collision_layer = 4 | 8
	_structure.collision_mask = 0
	add_child(_structure)
	_box_shape(shore + Vector3.UP * .53, Vector3(.93, 1.23, .52), Vector3(-.09, -.32, .09))
	_box_shape(shore + Vector3(.71, .11, .27), Vector3(.45, .24, .52), Vector3(.12, .77, .18))

func state() -> Dictionary:
	return game.world_data[DATA.KEY]

func nearby() -> String:
	if not game.started or game.game_finished or get_tree().paused or game.player.health <= 0:
		return ""
	var id := ""
	var distance := REACH_SQUARED
	for clue: String in targets:
		var next: float = game.player.global_position.distance_squared_to(targets[clue])
		if next < distance:
			id = clue
			distance = next
	return id

func observe(id: String) -> void:
	if id.is_empty() or id != nearby():
		return
	var clue: Dictionary = DATA.EVIDENCE[id]
	var first: bool = id not in state().observed
	if first:
		state().observed.append(id)
	if first or game._save_failed:
		save_changes()
	if first and game.has_method("guide_event"):
		game.guide_event("clue_read")
	notice = {"title": clue.name.to_upper(), "message": clue.text, "progress": "Observation pending save" if game._save_failed else "Recorded in the Quest Journal"}
	_notice_until = Time.get_ticks_msec() + 8000

func save_changes() -> bool:
	for reward in DATA.reconcile(state()):
		game._queue_character_xp(reward)
	return game._save_progress()

func compare(theory: String, clues: Array, case_id: String = DATA.CASE) -> String:
	if not game.journal_open or not game.started or game.player.health <= 0:
		return "Open the Quest Journal to compare the observations."
	if state().supported.has(case_id):
		return ""
	var result := DATA.compare(state(), case_id, theory, clues)
	if not result.is_empty():
		return result
	if not save_changes():
		return "Conclusion supported. Saving is pending. Tap Retry save to commit the finding and XP."
	return ""

func guiding() -> bool:
	return game.tracked_quest in ["", "main"] and not game.completed and not game.lantern_lit and not game.guardians.revealed() and DATA.BELL not in state().completed

func guidance() -> Dictionary:
	if Time.get_ticks_msec() < _notice_until:
		return notice
	var id := nearby()
	if not id.is_empty():
		return {"title": DATA.EVIDENCE[id].name.to_upper(), "message": DATA.EVIDENCE[id].prompt, "progress": "Tap Interact"}
	if not guiding():
		return {}
	if DATA.SHORE not in state().completed:
		return {"title": "THE SILENT SHORE", "message": "Examine the ash-stained stone by the beach.", "progress": "Shore investigation"}
	var count := bell_observations()
	return {"title": "THE SEVERED BELL", "message": "Search the bell post just inland." if count < 3 else "Compare the observations in the Journal.", "progress": "%d / 3 observations" % count}

func bell_observations() -> int:
	var count := 0
	for id in DATA.CASES[DATA.CASE].evidence:
		count += int(id in state().observed)
	return count

func marker() -> Dictionary:
	if not guiding():
		return {}
	if DATA.SHORE not in state().completed:
		return {"id": "opening", "point": targets[DATA.ASH], "badge": "?", "radius": 3.0, "color": Color("e6c55f"), "tracked": true}
	if bell_observations() < 3:
		return {"id": "opening", "point": targets[DATA.FOOTING], "badge": "?", "radius": 7.0, "color": Color("e6c55f"), "tracked": true}
	return {}

func _build_post(origin: Vector3) -> void:
	_structure = StaticBody3D.new()
	_structure.name = "BellStructure"
	_structure.collision_layer = 4 | 8
	_structure.collision_mask = 0
	add_child(_structure)
	var wood := _material(Color("473323"))
	var grain := _material(Color("68503a"))
	var iron := _material(Color("403b34"), .62)
	var stone := preload("res://scripts/environment_materials.gd").surface("rocky_terrain_02", .75)
	var bronze := _material(Color("866647"), .48)
	var flax := _material(Color("b18f59"))
	var parchment := _material(Color("c5a478"))
	var ink := _material(Color("3c2b20"))
	_solid_box(origin + Vector3(0, .13, 0), Vector3(2.94, .26, .92), stone)
	for x in [-1.02, 1.02]:
		_solid_box(origin + Vector3(x, 1.15, 0), Vector3(.22, 2.3, .25), wood)
		for y in [.39, 2.03]:
			_solid_box(origin + Vector3(x, y, 0), Vector3(.25, .09, .28), iron)
		for index in 4:
			var offset := (index - 1.5) * .044
			_box(origin + Vector3(x + offset, 1.02 + index * .16, .127), Vector3(.008, .72 + index * .16, .003), grain, Vector3(0, 0, .009))
	_solid_box(origin + Vector3(0, 2.29, 0), Vector3(2.62, .21, .27), wood, Vector3(0, 0, -.035))
	_box(origin + Vector3(0, 2.30, .138), Vector3(2.24, .015, .006), grain, Vector3(0, 0, -.038))
	var rim := _material(Color("a2814d"), .62)
	_bell_band(origin, 2.07, .16, .23, .20, bronze)
	_bell_band(origin, 1.85, .23, .33, .24, bronze)
	_bell_band(origin, 1.65, .33, .44, .16, bronze)
	_bell_band(origin, 1.55, .44, .47, .06, rim)
	_bell_band(origin, 1.48, .084, .099, .12, iron)
	var rope := CylinderMesh.new()
	rope.top_radius = .046
	rope.bottom_radius = .047
	rope.height = 1.28
	rope.radial_segments = 6
	var rope_center := origin + Vector3(-.97, 1.28, .23)
	_piece(rope, rope_center, flax, Vector3(.08, 0, -.12))
	for index in 9:
		var height := (index - 4) * .124
		_box(rope_center + Vector3(height * .12, height, .043), Vector3(.081, .013, .01), grain, Vector3(0, 0, -.35))
	_box(origin + Vector3(-1.06, .62, .29), Vector3(.096, .068, .09), flax, Vector3(0, 0, -.52))
	for index in 3:
		_box(origin + Vector3(-1.10 + index * .025, .58 - index * .011, .31), Vector3(.015, .089, .024), flax, Vector3(0, 0, index * .38 - .30))
	var paper := SurfaceTool.new()
	paper.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector3(-.27, .26, 0), Vector3(.24, .22, 0), Vector3(.23, -.17, 0), Vector3(.08, -.24, 0), Vector3(-.25, -.18, 0)]
	for index in range(1, 4):
		for corner in [0, index, index + 1]:
			paper.add_vertex(corners[corner])
	paper.generate_normals()
	parchment.cull_mode = BaseMaterial3D.CULL_DISABLED
	var board := origin + Vector3(1.07, .96, .19)
	_piece(paper.commit(), board, parchment)
	for index in 4:
		_box(board + Vector3(-.042, .103 - index * .06, .009), Vector3(.26 - .014 * index, .014, .008), ink)
	for index in 7:
		var foot: Vector3 = game.landscape.ground_point(origin + Vector3((-.20 if index % 2 == 0 else .18) - index * .12, 0, 1.45 + index * .27))
		_box(foot + Vector3.UP * .027, Vector3(.11, .025, .24), ink, Vector3(0, -.43, 0))
	for material in _batches:
		var mesh := MeshInstance3D.new()
		mesh.mesh = _batches[material].commit()
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.visibility_range_end = 50
		add_child(mesh)
	_batches.clear()

func _bell_band(origin: Vector3, y: float, top: float, bottom: float, height: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 0
	var point := origin + Vector3.UP * y
	_piece(mesh, point, material)
	_shape(mesh.create_convex_shape(), point)

func _solid_box(point: Vector3, size: Vector3, material: Material, angle := Vector3.ZERO) -> void:
	_box(point, size, material, angle)
	_box_shape(point, size, angle)

func _box_shape(point: Vector3, size: Vector3, angle: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_shape(shape, point, angle)

func _shape(shape: Shape3D, point: Vector3, angle := Vector3.ZERO) -> void:
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = point
	collision.rotation = angle
	_structure.add_child(collision)

func _material(color: Color, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = .84
	return material

func _box(point: Vector3, dimensions: Vector3, material: Material, angle := Vector3.ZERO) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	_piece(mesh, point, material, angle)

func _piece(mesh: Mesh, point: Vector3, material: Material, angle := Vector3.ZERO) -> void:
	if not _batches.has(material):
		_batches[material] = SurfaceTool.new()
		_batches[material].begin(Mesh.PRIMITIVE_TRIANGLES)
	_batches[material].append_from(mesh, 0, Transform3D(Basis.from_euler(angle), point))

