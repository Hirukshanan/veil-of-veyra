extends "res://scripts/previews/chapter_one_tidewarden_visual_review.gd"

const SPOOR := preload("res://scripts/previews/spoor_shrine.gd")
const BANK := preload("res://scripts/previews/spoor_grove.gd")
const GUIDE := preload("res://scripts/chapter_tutorial.gd")
const FEATURES := preload("res://scripts/feature_onboarding.gd")
var _tutorial: Control
var feature_guide: FEATURES

func _ready() -> void:
	await super._ready()
	if enable_opening_investigation:
		var layer := CanvasLayer.new()
		layer.layer = 36
		layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(layer)
		feature_guide = FEATURES.new()
		feature_guide.game = self
		layer.add_child(feature_guide)
	if world_data.has(GUIDE.SAVE_KEY):
		_create_core_tutorial()

func _create_core_tutorial() -> void:
	_tutorial = GUIDE.new()
	_tutorial.name = "ChapterTutorial"
	_tutorial.game = self
	mobile_hud.chrome.add_child(_tutorial)
	player.tutorial_action.connect(_tutorial.note)
	player.tutorial_camera_drag.connect(_tutorial.camera_turned)
	player.camera_zoom_finished.connect(func(_distance: float): _tutorial.note("zoom"))
	var joystick: Control = mobile_hud.control("MovementJoystick")
	joystick.auto_sprint_activated.connect(_tutorial.note.bind("auto"))
	if started:
		_tutorial.resume()

func _new_world() -> Dictionary:
	var world := super._new_world()
	world[GUIDE.SAVE_KEY] = {}
	return world

func tutorial_state() -> Control:
	return _tutorial

func guide_event(id: String) -> void:
	if is_instance_valid(feature_guide):
		feature_guide.record(id)

func feature_arrow_active() -> bool:
	return is_instance_valid(feature_guide) and feature_guide.gameplay_active

func replay_guidance(group: String) -> bool:
	if group != "core":
		return is_instance_valid(feature_guide) and feature_guide.replay(group)
	var previous: Variant = world_data.get(GUIDE.SAVE_KEY)
	world_data[GUIDE.SAVE_KEY] = {}
	if not _save_progress(started):
		if previous == null:
			world_data.erase(GUIDE.SAVE_KEY)
		else:
			world_data[GUIDE.SAVE_KEY] = previous
		return false
	if not is_instance_valid(_tutorial):
		_create_core_tutorial()
	else:
		_tutorial._offered.clear()
		_tutorial._clear()
	return true

func _resume() -> void:
	super._resume()
	if is_instance_valid(_tutorial):
		_tutorial.resume()

func _clear_menu(title: String, message: String, save_world := true) -> void:
	if is_instance_valid(_tutorial):
		_tutorial.suspend()
	super._clear_menu(title, message, save_world)

func _show_title() -> void:
	if is_instance_valid(_tutorial):
		_tutorial.suspend()
	super._show_title()

func _show_journal() -> void:
	super._show_journal()
	if journal_open:
		guide_event("journal_open")
		if is_instance_valid(_tutorial):
			_tutorial.note("journal")

func set_tracked_quest(id: String):
	var previous := tracked_quest
	super.set_tracked_quest(id)
	if journal_open and tracked_quest != previous:
		guide_event("quest_track")
		if is_instance_valid(_tutorial):
			_tutorial.note("track")

func _heal() -> void:
	var previous := potions
	super._heal()
	if is_instance_valid(_tutorial) and potions < previous:
		_tutorial.note("heal")

func buy_store_item(index: int) -> String:
	var result := super.buy_store_item(index)
	if is_instance_valid(_tutorial) and result == "Purchase Successful":
		_tutorial.note("gems" if STORE_ITEMS[index].category == 2 else "shards")
	return result

func _open_armory() -> void:
	super._open_armory()
	if is_instance_valid(_tutorial) and has_node("Armory"):
		_tutorial.note("armory")

func _create_tidewarden() -> Tidewarden:
	return SPOOR.new()

func _create_grove() -> Investigation:
	return BANK.new()

func _build_lantern() -> void:
	# The existing Chapter I light interaction now belongs to the shrine beacon.
	lantern = Marker3D.new()
	lantern.name = "BeaconLanternAnchor"
	lantern.position = Tidewarden.CENTER
	add_child(lantern)
	_bind_keys(&"interact",[KEY_E])

func _ground_gameplay() -> void:
	super._ground_gameplay()
	lantern.global_position = landscape.ground_point(Tidewarden.CENTER)

func _update_objective() -> void:
	super._update_objective()
	if is_instance_valid(tidewarden) and tidewarden.tree_in_reach():
		interact_button.visible = true
		interact_button.disabled = false
		interact_button.icon = preload("res://assets/ui/controls/collect.svg")
		interact_button.accessibility_name = SPOOR.PROMPT

func _interact_world() -> void:
	var can_teach: bool = is_instance_valid(_tutorial) and _tutorial.enabled() and started and not get_tree().paused
	var previous := _interaction_state() if can_teach else []
	if is_instance_valid(tidewarden) and tidewarden.tree_in_reach():
		tidewarden.inspect_tree()
		_update_objective()
	else:
		super._interact_world()
	if can_teach:
		var updated := _interaction_state()
		if previous != updated:
			_tutorial.note("interact")
		if updated[1] > previous[1] or updated[2] > previous[2]:
			_tutorial.note("collect")
		if updated[3] > previous[3]:
			_tutorial.note("shrine")

func _interaction_state() -> Array:
	return [guardians.revealed(), herbs.collected_ids.size(), seal_fragments.collected_ids.size(),
		tidewarden.count(), opening.has_beat(opening.CAMP), tidewarden.read_claws(), grove.stage(),
		lantern_lit, awakening.active, investigation.state().observed.size() if is_instance_valid(investigation) else 0]

func _follow_tracks() -> bool:
	return is_instance_valid(tidewarden) and tidewarden.complete() and not tidewarden.read_claws() and grove and grove.stage()==0 and not completed and lantern_lit

func guardian_journal(id: String) -> Dictionary:
	var row := super.guardian_journal(id)
	if row.is_empty():
		return row
	if id == CHAPTER_GUARDIANS.LANTERN:
		row.description = "The forest shrine's beacon carries the Northern Lantern's flame. Bring the three guardian fragments to the beacon."
	if id == "main" and grove and lantern_lit and not completed:
		if world_data.get(SPOOR.READ,false):
			row.description = "Riverbank finding · " + SPOOR.FINDING + "\n" + row.description
		if _follow_tracks():
			row.next = tidewarden.next_step()
		elif grove.stage() < 3:
			row.next = ["Follow the west bank to the tangled roots at Ancient Grove.","Trace the old seal on the broken bedrock beside the roots.","Read the heavy tracks on the lower bank."][grove.stage()]
	return row

func tracked_hint(base: Dictionary) -> Dictionary:
	if is_instance_valid(western_rise):
		var rise_hint := western_rise.hint()
		if not rise_hint.is_empty():
			return rise_hint
	var hud := super.tracked_hint(base)
	if is_instance_valid(tidewarden) and tidewarden.tree_in_reach():
		return {"title":"THE BEAST'S TRAIL","progress":"Riverside investigation","message":SPOOR.PROMPT}
	if grove and grove.notice_time > 0 and grove.notice == SPOOR.FINDING and not shrine.in_cell:
		return {"title":"CLUE RECORDED","progress":"The scarred river tree","message":grove.notice}
	if tracked_quest in ["","main"] and lantern_lit and grove and grove.stage()<3 and not shrine.in_cell and not (is_instance_valid(tidewarden) and tidewarden.guides_main()):
		var row := guardian_journal("main")
		if not row.is_empty() and grove.notice_time <= 0 and not _can_investigate_grove():
			hud.message = row.next
	return hud

func guardian_map_markers() -> Array[Dictionary]:
	var pins := super.guardian_map_markers()
	for pin in pins:
		if pin.id != "main":
			continue
		if _follow_tracks():
			pin.point = SPOOR.TREE
			pin.radius = 7.
		elif grove and grove.stage()==0 and is_instance_valid(tidewarden) and tidewarden.read_claws():
			pin.point = grove.clues[0].global_position
			pin.radius = 3.0
		elif grove and grove.stage()==1:
			pin.point = BANK.INLAY
			pin.radius = 4.
	return pins
