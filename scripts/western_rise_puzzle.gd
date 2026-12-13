extends Node3D

const SAVE_KEY := "western_rise"
const DISPATCH_ID := "E09"
const NICHE_ID := "H07"
const SKETCH_ID := "X01"
const DISPATCH_TEXT := "Covered rack, under the paired cuts on the landward beam."
const SKETCH_TEXT := "Paired marks point to a route the bearers could walk with full packs."
const WRONG_HINT := "This beam has a single cut. The niche beneath it is empty."
const CLEAR_HINT := "Look across the trail, away from the coast. The other beam has two cuts."
const REACH := 1.7
const HAND_HEIGHT := 0.95
const TAP_FRAMES := 10
const REGION := preload("res://scripts/chapter_one_region.gd")
const PROPS := preload("res://scripts/western_rise_props.gd")
const DISPATCH_SITE: Vector3 = REGION.WAYMARKS[0].position + Vector3(-.75, 0, .42)
const FORK: Vector3 = REGION.WAYMARKS[1].position
const LANDWARD_SITE := FORK + Vector3(5.82, 0, -.8)
const SEAWARD_SITE := FORK + Vector3(-.28, 0, -1.11)

var game
var targets: Dictionary = {}
var normals: Dictionary = {}
var landward_rack: PROPS
var notice: Dictionary = {}
var _notice_until := 0
var _next_interact_frame := 0
var _wrong_seen := false
var _reach_frame := -1
var _reach_origin := Vector3.ZERO
var _reachable := String()

static func valid(record: Variant) -> bool:
	if not record is Dictionary:
		return false
	for id in record:
		var value: Variant = record[id]
		if id not in [DISPATCH_ID, NICHE_ID, SKETCH_ID] or not value is bool or not value:
			return false
	return record.has(NICHE_ID) == record.has(SKETCH_ID)

func _ready() -> void:
	name = "WesternRisePuzzle"
	var dispatch := _add_prop("WardenDispatch", DISPATCH_SITE, -PI / 2)
	dispatch.build_dispatch(DISPATCH_TEXT)
	_register("dispatch", dispatch, Vector3(0, 1.02, .15))

	var seaward := _add_prop("SeawardRack", SEAWARD_SITE, PI / 2)
	seaward.build_rack(false)
	_register("seaward", seaward, Vector3(0, .88, .46))

	landward_rack = _add_prop("LandwardRack", LANDWARD_SITE, -PI / 2)
	landward_rack.build_rack(true)
	landward_rack.show_niche(discovered(), false)
	_register("landward", landward_rack, Vector3(0, .88, .46))

func _add_prop(prop_name: String, site: Vector3, yaw: float) -> PROPS:
	var prop := PROPS.new()
	prop.name = prop_name
	prop.position = game.landscape.ground_point(site)
	prop.rotation.y = yaw
	add_child(prop)
	return prop

func _register(action: String, prop: PROPS, local_target: Vector3) -> void:
	targets[action] = prop.to_global(local_target)
	normals[action] = prop.global_basis.z

func state() -> Dictionary:
	return game.world_data.get(SAVE_KEY, {})

func discovered() -> bool:
	return state().has(NICHE_ID)

func _available() -> bool:
	return game.started and not game.game_finished and not get_tree().paused and game.player.health > 0 and not game.awakening.active

func nearby_action() -> String:
	if not _available():
		return ""
	var hand: Vector3 = game.player.global_position + Vector3.UP * HAND_HEIGHT
	var frame := Engine.get_physics_frames()
	# The Interact button and HUD can both query the same physics state.
	if frame != _reach_frame or hand != _reach_origin:
		_reach_frame = frame
		_reach_origin = hand
		_reachable = _find_action(hand)
	return _reachable

func _find_action(hand: Vector3) -> String:
	var hero: CharacterBody3D = game.player
	var action := ""
	var closest := REACH * REACH
	for id: String in targets:
		var target: Vector3 = targets[id]
		var offset := hand - target
		var distance := offset.length_squared()
		if distance > closest or offset.dot(normals[id]) < .16:
			continue
		var query := PhysicsRayQueryParameters3D.create(hand, target, 4 | 16, [hero.get_rid()])
		query.hit_from_inside = true
		if get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			action = id
			closest = distance
	return action

func caption(action: String) -> String:
	match action:
		"dispatch": return "Read warden dispatch"
		"seaward": return "Inspect single-cut beam"
		"landward": return "Read supply-route sketch" if discovered() else "Inspect paired-cut beam"
	return ""

func hint() -> Dictionary:
	if not _available():
		return {}
	if Time.get_ticks_msec() < _notice_until:
		return notice
	var action := nearby_action()
	if action.is_empty():
		return {}
	return {"title": "WOODLAND TRAIL" if action == "dispatch" else "WESTERN RISE",
		"message": caption(action), "progress": "Tap Interact"}

func marker() -> Dictionary:
	if not discovered():
		return {}
	return {"id": NICHE_ID, "point": targets["landward"], "badge": "◇", "radius": 2.5,
		"color": Color("e6c58e"), "tracked": false}

func interact(action: String) -> void:
	if Engine.get_physics_frames() < _next_interact_frame or action.is_empty() or not _available():
		return
	var hand: Vector3 = game.player.global_position + Vector3.UP * HAND_HEIGHT
	if action != _find_action(hand):
		return
	_next_interact_frame = Engine.get_physics_frames() + TAP_FRAMES
	match action:
		"dispatch":
			if state().has(DISPATCH_ID) or _commit({DISPATCH_ID: true}):
				_show("WARDEN DISPATCH", DISPATCH_TEXT, "Recorded in the Quest Journal")
		"seaward":
			_show("SEAWARD BEAM", CLEAR_HINT if _wrong_seen else WRONG_HINT,
				"Check the landward beam" if _wrong_seen else "Inspect again for a hint")
			_wrong_seen = true
		"landward":
			if not discovered():
				if not _commit({NICHE_ID: true, SKETCH_ID: true}):
					return
				landward_rack.show_niche(true, true)
				game._redraw_tracking()
			_show("SUPPLY-ROUTE SKETCH", SKETCH_TEXT, "Recorded in the Quest Journal")

func _commit(additions: Dictionary) -> bool:
	var had_record: bool = game.world_data.has(SAVE_KEY)
	var previous := state()
	game.world_data[SAVE_KEY] = previous.merged(additions)
	var investigation = game.investigation
	var saved: bool = investigation.save_changes(true) if additions.has(DISPATCH_ID) and is_instance_valid(investigation) else game._save_progress()
	if saved:
		return true
	if had_record:
		game.world_data[SAVE_KEY] = previous
	else:
		game.world_data.erase(SAVE_KEY)
	_next_interact_frame = 0
	_show("WARDEN RECORD", "Progress could not be saved. Tap Interact to try again.", "Save failed")
	return false

func _show(title: String, message: String, progress: String) -> void:
	notice = {"title": title, "message": message, "progress": progress}
	_notice_until = Time.get_ticks_msec() + 6500
