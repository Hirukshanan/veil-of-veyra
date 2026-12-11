extends "res://tests/investigation_check.gd"

const TREASURE := preload("res://scripts/chapter_treasure.gd")

func approach_cache(key_side := false) -> void:
	var cache = game.warden_cache
	var marker: Node3D = cache.model.key_target if key_side else cache.model.lock_target
	game.player.global_position = game.landscape.ground_point(marker.global_position + cache.global_basis.z * .60) + Vector3.UP * .05
	game.player.velocity = Vector3.ZERO
	game.player._camera_pivot.global_position = game.player.global_position + Vector3.UP * 1.2
	game.player._camera_pivot.rotation = Vector3(-.10, cache.rotation.y, 0)
	await physics_frame
	await process_frame
	game._update_objective()

func walk_mountain_approach() -> void:
	var hero = game.player
	hero.global_position = game.landscape.ground_point(Vector3(-36, 0, -55)) + Vector3.UP * .08
	hero.velocity = Vector3.ZERO
	var cache = game.warden_cache
	var finish: Vector3 = cache.model.lock_target.global_position + cache.global_basis.z * .65
	for point: Vector3 in [Vector3(-36, 0, -78), Vector3(-34, 0, -87), finish]:
		for frame in 600:
			var offset := Vector2(point.x - hero.global_position.x, point.z - hero.global_position.z)
			if offset.length() < .18:
				break
			hero.set_move_input(offset.normalized().rotated(hero._camera_pivot.global_rotation.y))
			await physics_frame
		var remaining := Vector2(point.x - hero.global_position.x, point.z - hero.global_position.z)
		assert(remaining.length() < .18, "Mountain route blocked at %s toward %s" % [hero.global_position, point])
	hero.set_move_input(Vector2.ZERO)
	await physics_frame
	assert(hero.is_on_floor() and cache.nearby_action() == "locked")
	print("PASS Mountain route: Aru walked around the west flank to the locked cache")

func assert_stage(value: int) -> void:
	var cache = game.warden_cache
	assert(cache.stage() == value, "Expected saved cache stage %s, got %s" % [value, cache.stage()])
	assert(saved_world().get(TREASURE.SAVE_KEY, {}).get(TREASURE.CACHE_ID, 0) == value)
	assert(cache.model.key.visible == (value == TREASURE.Stage.LOCKED))
	assert(cache.model.index.visible == (value >= TREASURE.Stage.OPENED))

func check_touch(action: String) -> void:
	assert(game.warden_cache.nearby_action() == action, "Expected %s, got %s" % [action, game.warden_cache.nearby_action()])
	assert(game.interact_button.accessibility_name == game.warden_cache.caption(action))
	await tap(game.interact_button)

func block_write() -> void:
	assert(DirAccess.make_dir_absolute(STORE.TEMP) == OK)

func unblock_write() -> void:
	assert(DirAccess.remove_absolute(STORE.TEMP) == OK)

func resume_cache() -> void:
	await open_game()
	game.continue_button.pressed.emit()
	await process_frame
	assert(game.started and is_instance_valid(game.warden_cache))

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	if OS.get_cmdline_user_args().size() == 1:
		output = OS.get_cmdline_user_args()[0]
	await open_game()
	game.new_game_button.pressed.emit()
	await scene_changed
	game = current_scene
	while not game.placement_ready or not game.started:
		await physics_frame
	assert(game.warden_cache.nearby_action().is_empty())
	var money := [game.shards, game.veil_gems, game.potions, game.player.character_xp]
	assert_stage(TREASURE.Stage.LOCKED)
	await walk_mountain_approach()
	await approach_cache()
	await check_touch("locked")
	assert_stage(TREASURE.Stage.LOCKED)
	assert(game.warden_cache.notice.progress == "Key required")
	await capture("01-locked-cache.png")
	await approach_cache(true)
	block_write()
	await check_touch("key")
	assert_stage(TREASURE.Stage.LOCKED)
	assert(game.warden_cache.notice.progress == "Save failed")
	unblock_write()
	await check_touch("key")
	assert_stage(TREASURE.Stage.KEY_TAKEN)
	await resume_cache()
	assert_stage(TREASURE.Stage.KEY_TAKEN)
	await approach_cache()
	block_write()
	await check_touch("open")
	assert_stage(TREASURE.Stage.KEY_TAKEN)
	assert(is_zero_approx(game.warden_cache.model.lid.rotation.x))
	unblock_write()
	await check_touch("open")
	assert_stage(TREASURE.Stage.OPENED)
	for frame in 24:
		await process_frame
	assert(game.warden_cache.model.lid.rotation.x < -1.0)
	await capture("02-open-cache.png")
	await resume_cache()
	assert_stage(TREASURE.Stage.OPENED)
	assert(game.warden_cache.model.lid.rotation.x < -1.0)
	await approach_cache()
	block_write()
	await check_touch("read")
	assert_stage(TREASURE.Stage.OPENED)
	unblock_write()
	await check_touch("read")
	assert_stage(TREASURE.Stage.INDEX_READ)
	await check_touch("read")
	assert_stage(TREASURE.Stage.INDEX_READ)
	assert([game.shards, game.veil_gems, game.potions, game.player.character_xp] == money)
	assert(game.investigation.state().observed.is_empty())
	assert(not game.guardians.revealed())
	var book := await open_case()
	var note := book.find_child("OutpostIndex", true, false) as Control
	assert(is_instance_valid(note))
	book.scroll.ensure_control_visible(note)
	await capture("03-index-journal.png")
	game._close_journal_animated()
	for frame in 22:
		await process_frame
	await resume_cache()
	assert_stage(TREASURE.Stage.INDEX_READ)
	var updated: Dictionary = STORE.load_progress().data
	updated.world_data[TREASURE.SAVE_KEY] = {TREASURE.CACHE_ID: 4}
	assert(STORE.save_progress(updated) == ERR_INVALID_DATA)
	assert_stage(TREASURE.Stage.INDEX_READ)
	assert(not TREASURE.valid({"H99": 1}) and not TREASURE.valid({TREASURE.CACHE_ID: "opened"}))
	await TEARDOWN.free_scene_and_drain_audio(self, current_scene)
	assert(Node.get_orphan_node_ids().is_empty())
	print("PASS H01 treasure: touch, lock, key, failed writes, lid, evidence, reload, no extra rewards and save validation")
	quit()
