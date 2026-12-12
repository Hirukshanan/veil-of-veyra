extends "res://tests/treasure_cache_check.gd"

const KEY := "western_rise"
const DISPATCH := "Covered rack, under the paired cuts on the landward beam."
const SEAWARD := "seaward"
const LANDWARD := "landward"

var original_rewards: Array
var original_eligibility: Array

func wait_frames(count: int) -> void:
	for frame in count:
		await physics_frame
	await process_frame

func arrive(point: Vector3, yaw := 0.0) -> void:
	var hero = game.player
	hero.global_position = game.landscape.ground_point(point) + Vector3.UP * .08
	hero.velocity = Vector3.ZERO
	hero._camera_pivot.global_position = hero.global_position + Vector3.UP * 1.2
	hero._camera_pivot.rotation = Vector3(-.10, yaw, 0)
	await wait_frames(2)
	game._update_objective()

func walk_path(points: Array[Vector3]) -> void:
	var hero = game.player
	for point in points:
		for frame in 420:
			var offset := Vector2(point.x - hero.global_position.x, point.z - hero.global_position.z)
			if offset.length() < .22:
				break
			hero.set_move_input(offset.normalized().rotated(hero._camera_pivot.global_rotation.y))
			await physics_frame
		assert(Vector2(point.x - hero.global_position.x, point.z - hero.global_position.z).length() < .22,
			"Western Rise route blocked at %s toward %s" % [hero.global_position, point])
	hero.set_move_input(Vector2.ZERO)
	await wait_frames(2)
	assert(hero.is_on_floor())
	game._update_objective()

func approach_rise(action: String) -> void:
	var site: Vector3 = game.western_rise.targets[action]
	var offset: Vector3 = game.western_rise.normals[action]
	await arrive(site + offset * .75, Vector3.BACK.signed_angle_to(offset, Vector3.UP))
	assert(game.western_rise.nearby_action() == action, "Cannot reach %s from %s" % [action, game.player.global_position])

func inspect_rise(action: String) -> void:
	assert(game.western_rise.nearby_action() == action)
	assert(game.interact_button.accessibility_name == game.western_rise.caption(action))
	await tap(game.interact_button)

func touch_at(position: Vector2, repetitions := 1) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = position
	for count in repetitions:
		for down in [true, false]:
			var event := touch.duplicate() as InputEventScreenTouch
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
	await process_frame

func reward_state() -> Array:
	return [game.shards, game.veil_gems, game.potions, game.player.character_xp,
		game.blade_level, game.armor_level, saved_world()[XP.KEY].duplicate(true)]

func eligibility_state() -> Array:
	return [game.investigation.state().duplicate(true), game.guardians.revealed(),
		game.awakening.eligible(), game.lantern_lit, game.completed]

func remember_progression() -> void:
	original_rewards = reward_state()
	original_eligibility = eligibility_state()

func assert_progress(dispatch: bool, sketch: bool, h01: int) -> void:
	var expected := {}
	if dispatch:
		expected.E09 = true
	if sketch:
		expected.H07 = true
		expected.X01 = true
	var stored := saved_world()
	assert(stored.get(KEY, {}) == expected, "Saved Western Rise state differs from %s" % expected)
	assert(game.western_rise.state() == expected and game.western_rise.discovered() == sketch)
	assert(game.western_rise.landward_rack.niche_open == sketch and game.western_rise.landward_rack.sketch.visible == sketch,
		"Physical niche did not match durable discovery state")
	var marker: Dictionary = game.western_rise.marker()
	assert(marker.is_empty() if not sketch else marker.id == "H07")
	var map_markers: Array = game.guardian_map_markers().filter(func(item: Dictionary) -> bool: return item.get("id") == "H07")
	assert(map_markers.size() == int(sketch), "H07's minimap marker did not match its discovery state")
	assert_stage(h01)
	assert(reward_state() == original_rewards, "Western Rise or H01 changed balances, equipment, or XP")
	assert(eligibility_state() == original_eligibility, "Western Rise or H01 changed case or guardian eligibility")

func reload_check(dispatch: bool, sketch: bool, h01: int) -> void:
	await resume_cache()
	assert_progress(dispatch, sketch, h01)

func hud_hint() -> String:
	var chrome: Control = game.mobile_hud.chrome
	assert(chrome.get_global_rect().encloses(chrome.quest_panel_rect()), "Hint extends beyond the HUD safe area")
	var content: Dictionary = chrome.quest_content()
	return content.message

func recover_after_defeat() -> void:
	game.player.take_damage(game.player.max_health)
	assert(game.game_finished and game.player.health == 0)
	var recovery: Button
	for candidate in game.menu_box.get_children():
		if candidate is Button and candidate.text == "Recover at the beach":
			recovery = candidate
			break
	assert(is_instance_valid(recovery))
	var defeated_scene := game.get_instance_id() as int
	await tap(recovery)
	while not is_instance_valid(current_scene) or current_scene.get_instance_id() == defeated_scene or not current_scene.placement_ready:
		await process_frame
	game = current_scene
	game.continue_button.pressed.emit()
	await process_frame
	assert(game.player.health > 0)

func check_archive(dispatch: bool, sketch: bool, index: bool, screenshot := false) -> void:
	var panel := await open_case()
	assert(is_instance_valid(panel))
	check_layout(panel)
	for entry in [["WardenDispatch", dispatch, DISPATCH], ["SupplyRouteSketch", sketch, game.western_rise.SKETCH_TEXT],
			["OutpostIndex", index, TREASURE.INDEX_TEXT]]:
		var cards := panel.find_children(entry[0], "Control", true, false)
		assert(cards.size() == int(entry[1]), "Unexpected Journal card count for %s" % entry[0])
		if cards.is_empty():
			continue
		var text := ""
		for label in cards[0].find_children("*", "Label", true, false):
			text += label.text.to_lower() + "\n"
		assert(entry[2].to_lower() in text, "Journal card %s is missing its reading" % entry[0])
		if screenshot and entry[0] == "SupplyRouteSketch":
			panel.scroll.ensure_control_visible(cards[0])
			await capture("journal-sketch.png")
	game._close_journal_animated()
	for frame in 24:
		await process_frame

func check_reach() -> void:
	await approach_rise("dispatch")
	var button_position: Vector2 = root.get_final_transform() * game.interact_button.get_global_rect().get_center()
	var target: Vector3 = game.western_rise.targets.dispatch
	var start: Vector3 = game.player.global_position
	await arrive(start + (start - target).slide(Vector3.UP).normalized() * 3.0)
	assert(game.western_rise.nearby_action().is_empty(), "Dispatch reach accepted a distant attempt")
	await touch_at(button_position)
	assert_progress(false, false, TREASURE.Stage.LOCKED)
	await approach_rise("dispatch")
	var barrier := StaticBody3D.new()
	barrier.collision_layer = 4
	barrier.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(.35, 2.0, .35)
	collider.shape = shape
	barrier.add_child(collider)
	game.add_child(barrier)
	barrier.global_position = (target + game.player.global_position + Vector3.UP) * .5
	await wait_frames(3)
	game._update_objective()
	var hand: Vector3 = game.player.global_position + Vector3.UP * game.western_rise.HAND_HEIGHT
	assert(hand.distance_to(target) < game.western_rise.REACH, "Obstructed attempt must stay within touch reach")
	assert(game.western_rise.nearby_action().is_empty(), "Dispatch reach accepted an obstructed attempt")
	await touch_at(button_position)
	assert_progress(false, false, TREASURE.Stage.LOCKED)
	barrier.queue_free()
	await wait_frames(3)
	game._update_objective()
	assert(game.western_rise.nearby_action() == "dispatch")

func check_h01(dispatch: bool, sketch: bool, verify_failures: bool) -> void:
	await walk_mountain_approach()
	await approach_cache()
	await check_touch("locked")
	assert_progress(dispatch, sketch, TREASURE.Stage.LOCKED)
	assert(game.warden_cache.notice.progress == "Key required")
	for entry in [["key", TREASURE.Stage.KEY_TAKEN], ["open", TREASURE.Stage.OPENED],
			["read", TREASURE.Stage.INDEX_READ]]:
		await approach_cache(entry[0] == "key")
		if verify_failures:
			block_write()
			await check_touch(entry[0])
			assert_progress(dispatch, sketch, entry[1] - 1)
			assert(game.warden_cache.notice.progress == "Save failed")
			unblock_write()
		await check_touch(entry[0])
		await reload_check(dispatch, sketch, entry[1])
		await check_archive(dispatch, sketch, entry[1] == TREASURE.Stage.INDEX_READ)

func write_schema_eight() -> void:
	var config := ConfigFile.new()
	var world := STORE.fresh_world()
	world.erase(KEY)
	world.erase(TREASURE.SAVE_KEY)
	config.set_value("campaign", "version", 8)
	for key in STORE.DEFAULTS:
		config.set_value("campaign", key, STORE.DEFAULTS[key])
	config.set_value("campaign", "world", world)
	assert(config.save(STORE.PATH) == OK)
	assert(STORE.read_file(STORE.PATH).source_version == 8)
	assert(not saved_world().has(KEY))

func check_invalid_records() -> void:
	var valid: Dictionary = STORE.load_progress().data
	for record in [{"H07": true}, {"X01": true}, {"E09": 1}, {"H07": true, "X01": true, "H99": true}]:
		var bad := valid.duplicate(true)
		bad.world_data[KEY] = record
		assert(STORE.save_progress(bad) == ERR_INVALID_DATA)
	assert(STORE.load_progress().data == valid)

func finish(result: String) -> void:
	await TEARDOWN.free_scene_and_drain_audio(self, current_scene)
	assert(Node.get_orphan_node_ids().is_empty())
	print(result)
	quit()

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	var isolated := OS.get_environment("APPDATA").replace("\\", "/").to_lower().trim_suffix("/")
	var user_path := OS.get_user_data_dir().replace("\\", "/").to_lower()
	assert(not isolated.is_empty() and user_path.begins_with(isolated + "/"), user_path)
	for path in [STORE.PATH, STORE.BACKUP, STORE.TEMP]:
		assert(not FileAccess.file_exists(path) and not DirAccess.dir_exists_absolute(path), "Fresh profile required")
	if OS.get_cmdline_user_args().size() == 1:
		output = OS.get_cmdline_user_args()[0]
		assert(DisplayServer.get_name() != "headless" and DirAccess.dir_exists_absolute(output))

	await open_game()
	game.new_game_button.pressed.emit()
	await scene_changed
	game = current_scene
	while not game.placement_ready or not game.started or not is_instance_valid(game.western_rise):
		await physics_frame
	await wait_frames(55)
	remember_progression()
	await check_reach()
	block_write()
	await inspect_rise("dispatch")
	assert_progress(false, false, TREASURE.Stage.LOCKED)
	assert(game._save_failed)
	unblock_write()
	await wait_frames(12)
	await inspect_rise("dispatch")
	assert(DISPATCH in hud_hint())
	await capture("woodland-dispatch.png")
	await reload_check(true, false, TREASURE.Stage.LOCKED)
	await approach_rise("dispatch")
	await inspect_rise("dispatch")
	assert_progress(true, false, TREASURE.Stage.LOCKED)
	await walk_path([Vector3(-39, 0, 24), Vector3(-40, 0, 17), Vector3(-40, 0, 9)])
	game.player._camera_pivot.rotation = Vector3(-.10, 0.0, 0.0)
	await capture("fork-before-discovery.png")
	await approach_rise(SEAWARD)
	await inspect_rise(SEAWARD)
	var physical_hint := hud_hint()
	assert(not physical_hint.is_empty(), "Wrong beam gave no physical hint")
	await wait_frames(15)
	await inspect_rise(SEAWARD)
	var direction := hud_hint()
	assert(direction != physical_hint and "away from the coast" in direction.to_lower(), "Second attempt must clarify direction")
	assert_progress(true, false, TREASURE.Stage.LOCKED)
	await capture("fork-wrong-beam-hint.png")
	await wait_frames(12)
	await approach_rise(LANDWARD)
	block_write()
	await inspect_rise(LANDWARD)
	assert_progress(true, false, TREASURE.Stage.LOCKED)
	assert(game._save_failed)
	unblock_write()
	await wait_frames(12)
	await inspect_rise(LANDWARD)
	await touch_at(root.get_final_transform() * game.interact_button.get_global_rect().get_center(), 6)
	assert_progress(true, true, TREASURE.Stage.LOCKED)
	await capture("fork-paired-cuts.png")
	await reload_check(true, true, TREASURE.Stage.LOCKED)
	await check_archive(true, true, false, true)
	await arrive(Vector3(-40, 0, 9))
	await walk_path([Vector3(-40, 0, 4), Vector3(-40, 0, 1), Vector3(-40, 0, 9)])
	await capture("fork-after-discovery.png")
	await approach_rise(LANDWARD)
	await inspect_rise(LANDWARD)
	assert_progress(true, true, TREASURE.Stage.LOCKED)
	if not output.is_empty():
		await finish("CAPTURED Western Rise fork, hint, and Journal")
		return
	await recover_after_defeat()
	assert_progress(true, true, TREASURE.Stage.LOCKED)
	await check_h01(true, true, true)
	check_invalid_records()

	game._finish_autosave(true)
	write_schema_eight()
	await resume_cache()
	remember_progression()
	assert_progress(false, false, TREASURE.Stage.LOCKED)
	await check_h01(false, false, false)
	await approach_rise(SEAWARD)
	await inspect_rise(SEAWARD)
	assert_progress(false, false, TREASURE.Stage.INDEX_READ)
	await wait_frames(12)
	await approach_rise(LANDWARD)
	await inspect_rise(LANDWARD)
	await reload_check(false, true, TREASURE.Stage.INDEX_READ)
	await check_archive(false, true, true)
	await approach_rise("dispatch")
	await inspect_rise("dispatch")
	await reload_check(true, true, TREASURE.Stage.INDEX_READ)
	await check_archive(true, true, true)

	game._finish_autosave(true)
	write_legacy()
	await resume_cache()
	assert(game.completed and game.awakening.finished() and game.shards == 88 and game.veil_gems == 4)
	assert(game.blade_level == 2 and game.player.character_xp == 875)
	assert(STORE.read_file(STORE.PATH).source_version == STORE.VERSION)
	remember_progression()
	assert_progress(false, false, TREASURE.Stage.LOCKED)
	await approach_rise(LANDWARD)
	await inspect_rise(LANDWARD)
	await reload_check(false, true, TREASURE.Stage.LOCKED)
	await check_archive(false, true, false)
	await finish("PASS Western Rise puzzle: clue-first, secret-first, H01 coexistence, rollback and legacy journeys")
