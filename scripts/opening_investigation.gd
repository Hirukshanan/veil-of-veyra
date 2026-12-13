extends Node3D

const DATA := preload("res://scripts/chapter_investigation.gd")
const CLUES := preload("res://scripts/chapter_opening_clues.gd")
const SHORE_STONE := CLUES.SHORE_STONE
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
	targets[DATA.SEAL_ASH] = game.seal_fragments.get_node("Scenery").global_position
	targets[DATA.WATER_TALLY] = game.landscape.ground_point(CLUES.WATER_RACK) + Vector3(.08, .89, .22)
	targets[DATA.FIRE] = game.landscape.ground_point(CLUES.CAMP_SITE) + Vector3.UP * .12
	targets[DATA.DEPARTURE] = game.landscape.ground_point(CLUES.DEPARTURE_BOARD) + Vector3(.02, 1.04, .17)
	_build_post(post)
	_structure = StaticBody3D.new()
	_structure.name = "ShoreClueStone"
	_structure.collision_layer = 4 | 8
	_structure.collision_mask = 0
	add_child(_structure)
	_box_shape(shore + Vector3.UP * .53, Vector3(.93, 1.23, .52), Vector3(-.09, -.32, .09))
	_box_shape(shore + Vector3(.71, .11, .27), Vector3(.45, .24, .52), Vector3(.12, .77, .18))
	_build_camp_props()

func state() -> Dictionary:
	return game.world_data[DATA.KEY]

func observed(id: String) -> bool:
	return DATA.observed(state(), id, game.world_data)

func nearby() -> String:
	if not game.started or game.game_finished or get_tree().paused or game.player.health <= 0 or game.awakening.active:
		return ""
	var id := ""
	var distance := REACH_SQUARED
	for clue: String in targets:
		if clue == DATA.SEAL_ASH:
			continue
		var next: float = game.player.global_position.distance_squared_to(targets[clue])
		if next < distance:
			id = clue
			distance = next
	return id

func observe(id: String) -> void:
	if id.is_empty() or id != nearby():
		return
	var first: bool = id not in state().observed
	var previous := state().duplicate(true)
	if first:
		state().observed.append(id)
	if id in [DATA.WATER_TALLY, DATA.FIRE, DATA.DEPARTURE]:
		if (first or game._save_failed) and not _save_claims(previous, true):
			_show_failed(id)
			return
		if id == DATA.FIRE:
			game.opening.camp_observed()
		if first and game.has_method("guide_event"):
			game.guide_event("clue_read")
		_show_observation(id, "Recorded in the Quest Journal")
		return
	if first or game._save_failed:
		_save_claims(previous)
	if first and game.has_method("guide_event"):
		game.guide_event("clue_read")
	_show_observation(id, "Observation pending save" if game._save_failed else "Recorded in the Quest Journal")

func record_seal() -> bool:
	var previous := state().duplicate(true)
	if not observed(DATA.SEAL_ASH):
		state().observed.append(DATA.SEAL_ASH)
	if not _save_claims(previous, true):
		_show_failed(DATA.SEAL_ASH)
		return false
	_show_observation(DATA.SEAL_ASH, "Recorded in the Quest Journal")
	return true

func _show_observation(id: String, progress: String) -> void:
	var clue: Dictionary = DATA.EVIDENCE[id]
	notice = {"title": clue.name.to_upper(), "message": clue.text, "progress": progress}
	_notice_until = Time.get_ticks_msec() + 8000

func _show_failed(id: String) -> void:
	notice = {"title": DATA.EVIDENCE[id].name.to_upper(),
		"message": "Progress could not be saved. Tap Interact to try again.", "progress": "Save failed"}
	_notice_until = Time.get_ticks_msec() + 6500

func save_changes(atomic := false) -> bool:
	return _save_claims(state().duplicate(true), atomic)

func _save_claims(previous: Dictionary, atomic := false) -> bool:
	game._finish_autosave(true)
	var pending: Array = game._pending_xp.duplicate()
	var rewards := DATA.reconcile(state(), game.world_data)
	for reward in rewards:
		atomic = atomic or reward not in ["ch1.q01", "ch1.q02"]
		game._queue_character_xp(reward)
	if not game._save_progress():
		if atomic:
			game.world_data[DATA.KEY] = previous
			game._pending_xp.assign(pending)
		return false
	var tracked: String = game.tracked_quest
	if DATA.QUESTS.has(tracked) and tracked in state().completed:
		var next := current_quest()
		game.set_tracked_quest("main" if next.is_empty() else next)
	if DATA.CACHE in state().completed and DATA.CACHE not in previous.completed:
		game.guardians.refresh_tracking(true)
	return true

func compare(theory: String, clues: Array, case_id: String = DATA.CASE) -> String:
	if not game.journal_open or not game.started or game.player.health <= 0:
		return "Open the Quest Journal to compare the observations."
	if state().supported.has(case_id):
		return ""
	var previous := state().duplicate(true)
	var result := DATA.compare(state(), case_id, theory, clues, game.world_data)
	if not result.is_empty():
		return result
	if not _save_claims(previous, case_id == DATA.EVACUATION):
		if not state().supported.has(case_id):
			return "Progress could not be saved. Tap Confirm Deduction to try again."
		return "Conclusion supported. Saving is pending. Tap Retry save to commit the finding and XP."
	return ""

func guiding() -> bool:
	if DATA.CACHE in state().completed:
		return false
	if DATA.QUESTS.has(game.tracked_quest):
		return true
	return (game.tracked_quest in ["", "main"] and not game.completed and not game.lantern_lit
		and (not game.guardians.revealed() or observed(DATA.SEAL_ASH)))

func current_quest() -> String:
	for id: String in DATA.QUESTS:
		if id not in state().completed:
			return id
	return ""

func guidance() -> Dictionary:
	if Time.get_ticks_msec() < _notice_until:
		return notice
	var id := nearby()
	if id.is_empty() and game._can_investigate_seal() and not observed(DATA.SEAL_ASH):
		id = DATA.SEAL_ASH
	if not id.is_empty():
		return {"title": DATA.EVIDENCE[id].name.to_upper(), "message": DATA.EVIDENCE[id].prompt, "progress": "Tap Interact"}
	if not guiding():
		return {}
	return quest_guidance(current_quest())

func quest_guidance(id: String) -> Dictionary:
	var message := ""
	var progress := ""
	match id:
		DATA.SHORE:
			message = "Examine the ash-stained stone by the beach."
			progress = "Shore investigation"
		DATA.BELL:
			var count := bell_observations()
			message = "Search the bell post just inland." if count < 3 else "Compare the observations in the Journal."
			progress = "%d / 3 observations" % count
		DATA.BREACH:
			message = "Follow the ash to the broken seal in Tideseal Ruins."
			progress = "Investigate the breach"
		DATA.ECHOES:
			if observed(DATA.FIRE):
				message = "Read the tally on the empty water rack."
			elif observed(DATA.WATER_TALLY):
				message = "Inspect the cold fire beside the water rack."
			else:
				message = "Find the old camp north of the ruins. Check the fire and water tally."
			progress = "%d / 2 observations" % (int(observed(DATA.FIRE)) + int(observed(DATA.WATER_TALLY)))
		DATA.CAMP:
			if not observed(DATA.DEPARTURE):
				message = "Read the departure board beside the camp fire."
			elif not observed(DATA.DISPATCH):
				message = "Follow the trail east to the woodland waymark. Read the dispatch."
			else:
				message = "Open Cases in the Journal and compare the camp observations."
			progress = "%d / 4 observations" % observation_count(DATA.EVACUATION)
		DATA.CACHE:
			var cache = game.warden_cache
			var stage: int = cache.stage() if is_instance_valid(cache) else DATA.TREASURE.Stage.LOCKED
			match stage:
				DATA.TREASURE.Stage.LOCKED: message = "Find the covered rack behind Waterfall Mountain. Take the key from the shelf."
				DATA.TREASURE.Stage.KEY_TAKEN: message = "Use the warden key to open the cache beside the rack."
				DATA.TREASURE.Stage.OPENED: message = "Read the outpost index inside the open cache."
			progress = "Warden cache"
		_:
			return {}
	return {"title": DATA.QUESTS[id].title.to_upper(), "message": message, "progress": progress}

func bell_observations() -> int:
	return observation_count(DATA.CASE)

func observation_count(case_id: String) -> int:
	var count := 0
	for id in DATA.CASES[case_id].evidence:
		count += int(observed(id))
	return count

func marker() -> Dictionary:
	if not guiding():
		return {}
	var point: Vector3
	var radius := 4.0
	match current_quest():
		DATA.SHORE:
			point = targets[DATA.ASH]
			radius = 3.0
		DATA.BELL:
			if bell_observations() == 3:
				return {}
			point = targets[DATA.FOOTING]
			radius = 7.0
		DATA.BREACH:
			point = targets[DATA.SEAL_ASH]
		DATA.ECHOES:
			point = targets[DATA.WATER_TALLY if observed(DATA.FIRE) else DATA.FIRE]
			radius = 6.0
		DATA.CAMP:
			if not observed(DATA.DEPARTURE):
				point = targets[DATA.DEPARTURE]
			elif not observed(DATA.DISPATCH) and is_instance_valid(game.western_rise):
				point = game.western_rise.targets["dispatch"]
			else:
				return {}
		DATA.CACHE:
			if not is_instance_valid(game.warden_cache):
				return {}
			point = game.warden_cache.global_position
		_:
			return {}
	return {"id": "opening", "point": point, "badge": "?", "radius": radius, "color": Color("e6c55f"), "tracked": true}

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
	_flush_batches("BellDetails")

func _build_camp_props() -> void:
	_structure = StaticBody3D.new()
	_structure.name = "CampEvidence"
	_structure.collision_layer = 4 | 8
	_structure.collision_mask = 0
	add_child(_structure)
	var wood := _material(Color("826347"))
	wood.albedo_texture = preload("res://assets/environment/warden_cache_wood.png")
	var board := _material(Color("635039"))
	var leather := _material(Color("745945"))
	var parchment := _material(Color("bda67c"))
	var ink := _material(Color("493321"))
	var rack: Vector3 = game.landscape.ground_point(CLUES.WATER_RACK)
	for x in [-.66, .66]:
		for z in [-.29, .29]:
			var foot: Vector3 = game.landscape.ground_point(rack + Vector3(x, 0, z))
			var height := maxf(.40, rack.y + .75 - foot.y)
			_solid_box(foot + Vector3.UP * (height * .5), Vector3(.11, height, .11), wood)
	_solid_box(rack + Vector3(0, .72, 0), Vector3(1.54, .10, .75), wood)
	_solid_box(rack + Vector3(0, .91, -.32), Vector3(1.54, .30, .09), wood)
	for index in 3:
		var x := (index - 1) * .47
		var ring := TorusMesh.new()
		ring.inner_radius = .135
		ring.outer_radius = .158
		ring.rings = 12
		ring.ring_segments = 5
		_piece(ring, rack + Vector3(x, .78, -.05), leather)
	_box(rack + Vector3(.08, .91, -.264), Vector3(.34, .22, .012), parchment, Vector3(0, 0, -.08))
	for row in 3:
		for mark in row + 2:
			_box(rack + Vector3(-.015 + mark * .044, .97 - row * .054, -.256), Vector3(.009, .030, .005), ink)
	var order: Vector3 = game.landscape.ground_point(CLUES.DEPARTURE_BOARD)
	for x in [-.39, .39]:
		var foot: Vector3 = game.landscape.ground_point(order + Vector3(x, 0, -.06))
		var height := maxf(.60, order.y + 1.36 - foot.y)
		_solid_box(foot + Vector3.UP * (.5 * height), Vector3(.13, height, .14), wood, Vector3(.07, 0, -.05 * signf(x)))
	for plank in 3:
		_solid_box(order + Vector3(0, .81 + .186 * plank, .03), Vector3(1.08, .174, .12), board, Vector3(0, 0, .012 * (plank - 1)))
	_box(order + Vector3(.02, 1.02, .100), Vector3(.54, .42, .020), parchment, Vector3(0, 0, -.06))
	_box(order + Vector3(.02, 1.196, .118), Vector3(.041, .045, .023), leather)
	for index in 5:
		var width := .33 - index * .025
		_box(order + Vector3(-.017, 1.12 - index * .058, .114), Vector3(width, .012, .008), ink, Vector3(0, 0, -.06))
	var stash: Vector3 = game.landscape.ground_point(CLUES.CAMP_SITE + Vector3(-1.70, 0, .55))
	for index in 2:
		_box(stash + Vector3(.04 * index, .15 + .22 * index, 0), Vector3(.86, .25, .53),
			wood, Vector3(0, .28 - index * .16, .04))
	_box(stash + Vector3(.04, .5, .04), Vector3(.45, .12, .42), leather, Vector3(0, -.11, .12))
	_flush_batches("CampDetails")

func _flush_batches(prefix: String) -> void:
	var index := 0
	for material in _batches:
		var mesh := MeshInstance3D.new()
		mesh.name = prefix + str(index)
		mesh.mesh = _batches[material].commit()
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.visibility_range_end = 50
		add_child(mesh)
		index += 1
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

