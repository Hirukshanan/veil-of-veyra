extends Node3D

# H01 is the first physical cache. Later quests can consume this record independently.
const SAVE_KEY := "chapter_treasure"
const CACHE_ID := "H01"
const EVIDENCE_ID := "E10"
const INDEX_TEXT := "Root watched the northern cairn, Tide watched the eastern bank, Beacon watched the low shelf."
const SITE := Vector3(-27, 0, -85)
const REACH := 1.45
const HANDOFF_FRAMES := 10
const MODEL := preload("res://scripts/warden_cache_model.gd")

enum Stage { LOCKED, KEY_TAKEN, OPENED, INDEX_READ }

var game
var model: MODEL
var notice: Dictionary = {}
var notice_until := 0
var _next_interact_frame := 0

static func valid(state: Variant) -> bool:
	if not state is Dictionary or state.size() > 1:
		return false
	return state.is_empty() or (state.get(CACHE_ID) is int and state[CACHE_ID] >= Stage.KEY_TAKEN and state[CACHE_ID] <= Stage.INDEX_READ)

func _ready() -> void:
	name = "WardenCache"
	global_position = game.landscape.ground_point(SITE)
	rotation.y = deg_to_rad(-122.0) # The opening faces the walkable rear shelf.
	model = MODEL.new()
	add_child(model)
	model.show_stage(stage(), false)

func stage() -> int:
	return game.world_data.get(SAVE_KEY, {}).get(CACHE_ID, Stage.LOCKED)

func _in_reach(target: Node3D) -> bool:
	var hero: CharacterBody3D = game.player
	if hero.global_position.distance_squared_to(target.global_position) > REACH * REACH:
		return false
	# A short physical sight check prevents selecting the rack through its back or a tree.
	var query := PhysicsRayQueryParameters3D.create(hero.global_position + Vector3.UP * .9, target.global_position, 4, [hero.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func nearby_action() -> String:
	if not game.started or game.game_finished or get_tree().paused or game.player.health <= 0 or game.awakening.active:
		return ""
	match stage():
		Stage.LOCKED:
			var chest := _in_reach(model.lock_target)
			if _in_reach(model.key_target) and (not chest or game.player.global_position.distance_squared_to(model.key_target.global_position) < game.player.global_position.distance_squared_to(model.lock_target.global_position)):
				return "key"
			return "locked" if chest else ""
		Stage.KEY_TAKEN:
			return "open" if _in_reach(model.lock_target) else ""
		Stage.OPENED, Stage.INDEX_READ:
			return "read" if _in_reach(model.lock_target) else ""
	return ""

func caption(action: String) -> String:
	match action:
		"key": return "Take warden key"
		"locked": return "Inspect locked cache"
		"open": return "Unlock warden cache"
		"read": return "Read outpost index"
	return ""

func hint() -> Dictionary:
	if Time.get_ticks_msec() < notice_until:
		return notice
	var action := nearby_action()
	return {} if action.is_empty() else {"title": "WARDEN CACHE", "message": caption(action), "progress": "Tap Interact"}

func interact(action: String) -> void:
	if Engine.get_physics_frames() < _next_interact_frame or action.is_empty() or action != nearby_action():
		return
	var before := stage()
	match action:
		"locked":
			_show("WARDEN CACHE", "The lock is intact. Check the shelf beside the chest.", "Key required")
		"key":
			if _commit(Stage.KEY_TAKEN):
				_show("WARDEN KEY", "The brass key fits the cache beside the rack.", "Key recorded")
		"open":
			if _commit(Stage.OPENED):
				_show("WARDEN CACHE", "An outpost index lies inside the chest.", "Cache opened")
		"read":
			if before == Stage.INDEX_READ or _commit(Stage.INDEX_READ):
				_show("OUTPOST INDEX", INDEX_TEXT, "Recorded in the Quest Journal")

func _commit(next: int) -> bool:
	var had_record: bool = game.world_data.has(SAVE_KEY)
	var previous: Dictionary = game.world_data.get(SAVE_KEY, {})
	game.world_data[SAVE_KEY] = {CACHE_ID: next}
	var investigation = game.investigation
	var saved: bool = investigation.save_changes(true) if is_instance_valid(investigation) and next == Stage.INDEX_READ else game._save_progress()
	if not saved:
		if had_record:
			game.world_data[SAVE_KEY] = previous
		else:
			game.world_data.erase(SAVE_KEY)
		_show("WARDEN CACHE", "Progress could not be saved. Tap Interact to try again.", "Save failed")
		return false
	# Mobile input can emit another interaction while the button changes meaning.
	_next_interact_frame = Engine.get_physics_frames() + HANDOFF_FRAMES
	model.show_stage(next, true)
	return true

func _show(title: String, message: String, progress: String) -> void:
	notice = {"title": title, "message": message, "progress": progress}
	notice_until = Time.get_ticks_msec() + 6500
