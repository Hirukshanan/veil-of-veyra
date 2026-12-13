extends SceneTree

const STORE := preload("res://scripts/campaign_store.gd")
const XP := preload("res://scripts/character_progression.gd")
const SCENE := "res://scenes/chapter_one.tscn"

var game
var output := ""

func _initialize() -> void:
	call_deferred("run")

func fresh() -> Dictionary:
	var data := STORE.DEFAULTS.duplicate()
	data.world_data = STORE.fresh_world()
	return data

func clear_files() -> void:
	for path in [STORE.PATH, STORE.BACKUP, STORE.TEMP]:
		if FileAccess.file_exists(path):
			assert(DirAccess.remove_absolute(path) == OK)

func write_legacy(version: int, data: Dictionary, path := STORE.PATH) -> void:
	var config := ConfigFile.new()
	config.set_value("campaign", "version", version)
	config.set_value("campaign", "chapter", 0)
	for key in STORE.DEFAULTS:
		config.set_value("campaign", key, data[key])
	var world: Dictionary = data.world_data.duplicate(true)
	world.erase(XP.KEY)
	config.set_value("campaign", "world", world)
	assert(config.save(path) == OK)

func check_fixture(version: int, data: Dictionary, amount: int, level: int) -> Dictionary:
	write_legacy(version, data)
	var migrated := STORE.load_progress()
	assert(migrated.error == OK and migrated.migrated)
	assert(migrated.data.world_data[XP.KEY].xp == amount)
	assert(XP.level_for(amount) == level and XP.WARG not in migrated.data.world_data[XP.KEY].claims)
	assert(migrated.data.shards == data.shards and migrated.data.completed == data.completed)
	assert(migrated.data.blade_level == data.blade_level and migrated.data.armor_level == data.armor_level)
	assert(STORE.save_progress(migrated.data) == OK)
	assert(STORE.load_progress().data == migrated.data and not STORE.load_progress().migrated)
	return migrated.data

func check_legacy() -> void:
	var data := fresh()
	data.completed = true
	data.shards = 80
	var ancestor := check_fixture(1, data, 0, 1)
	assert(ancestor.world_data.lantern and ancestor.world_data.cleared == [0, 1, 2, 3, 4, 5])
	# Simulate a v1 campaign already normalized and resaved by an older release.
	ancestor.world_data.guardian_quest = {"investigated": true, "fox_defeated": false, "regions": []}
	ancestor.world_data.tidewarden_seals = 15
	var normalized := check_fixture(6, ancestor, 0, 1)
	assert(normalized.world_data.tidewarden_seals == 15 and normalized.world_data.lantern)
	ancestor.world_data.lantern_awakening = true
	check_fixture(6, ancestor, 175, 2)

	data = fresh()
	data.shards = 73
	data.blade_level = 2
	data.world_data.cleared = [0, 1]
	data.world_data.seal_fragments = [1]
	data.world_data.guardian_quest = {"investigated": true, "fox_defeated": true, "regions": [1]}
	data.world_data.owned_equipment = 3
	var partial := check_fixture(6, data, 170, 2)
	assert(partial.world_data.owned_equipment == 3 and partial.world_data.seal_fragments == [1])
	data.world_data.cleared.append(2)
	data.world_data.cleared.append(5)
	data.world_data.seal_fragments = [0, 1, 2]
	data.world_data.boar_defeated = true
	data.world_data.lantern = true
	data.world_data.tidewarden_seals = 15
	data.world_data.grove_clues_read = 2
	partial = check_fixture(6, data, 355, 3)
	assert(partial.world_data.grove_clues_read == 2 and partial.world_data.lantern)
	data.world_data.cleared = [2, 5]
	data.world_data.ancient_grove_investigated = true
	data.world_data.cursed_bear_defeated = true
	data.world_data.position = Vector3(0, 34.2, 24)
	var bear := check_fixture(6, data, 680, 4)
	assert(bear.world_data.cursed_bear_defeated and bear.world_data.position == data.world_data.position)
	data.completed = true
	data.world_data.cleared = [0, 1, 2, 3, 4, 5]
	data.world_data.herbs = [8, 9, 10]
	data.world_data.accepted = true
	data.world_data.reported = true
	data.world_data.bounty_reward = true
	data.world_data.grove_reward = true
	data.world_data.lantern_awakening = true
	var full := check_fixture(6, data, 1060, 6)
	assert(full.world_data.lantern_awakening and full.world_data.grove_reward and full.world_data.bounty_reward)

	var old := fresh()
	old.world_data.cleared = [0, 2, 5]
	old.world_data.herbs = [8, 9, 10]
	old.world_data.grove_reward = true
	for version in [2, 3, 4, 5]:
		check_fixture(version, old, 20 if version == 2 else 75, 1)

	# The backup must reconstruct from its own history once, even with an invalid primary.
	write_legacy(6, data, STORE.BACKUP)
	var invalid := ConfigFile.new()
	invalid.set_value("campaign", "version", STORE.VERSION + 1)
	assert(invalid.save(STORE.PATH) == OK)
	var recovered := STORE.load_progress()
	assert(recovered.recovered and recovered.migrated and recovered.data == full)
	assert(STORE.save_progress(recovered.data) == OK and STORE.load_progress().data == full)
	assert(STORE.read_file(STORE.BACKUP).migrated)
	print("PASS XP migration: v1–v6, normalized v1, ambiguous Warg, 170/355/680/1,060 XP fixtures, backup")

func check_ledger() -> void:
	for index in XP.THRESHOLDS.size():
		var threshold: int = XP.THRESHOLDS[index]
		assert(XP.level_for(threshold) == index + 1)
		if index > 0:
			assert(XP.level_for(threshold - 1) == index)
		if index + 1 < XP.THRESHOLDS.size():
			assert(is_zero_approx(XP.level_fraction(threshold)))
	var data := fresh()
	data.world_data.cleared = [0, 5]
	var ledger: Dictionary = data.world_data[XP.KEY]
	for id in [XP.WOLVES[0], XP.WOLVES[0], "ch1.q07", "ch1.q24", "ch1.s01", "ch1.wolf.5"]:
		XP.add_claim(ledger, id)
	assert(ledger.xp == 20 and ledger.claims == [XP.WOLVES[0]])
	assert(STORE.save_progress(data) == OK)
	for invalid in [
		{"xp": 40, "claims": [XP.WOLVES[0], XP.WOLVES[0]]},
		{"xp": 20, "claims": [XP.WOLVES[1]]},
		{"xp": 0, "claims": ["ch1.q24"]},
		{"xp": 75, "claims": [XP.WOLVES[0], "ch1.q03"]},
		{"xp": 0, "claims": [1]},
		{"xp": 21, "claims": [XP.WOLVES[0]]},
		{"xp": -1, "claims": []},
		{"xp": 99999999, "claims": []},
		{"xp": "20", "claims": [XP.WOLVES[0]]},
		{"xp": 20, "claims": null},
	]:
		data.world_data[XP.KEY] = invalid
		assert(STORE.save_progress(data) != OK and STORE.load_progress().data.world_data[XP.KEY].xp == 20)
	print("PASS XP ledger: thresholds, reserved IDs, duplicate and invalid claims")

func open_game() -> void:
	assert(change_scene_to_file(SCENE) == OK)
	await scene_changed
	game = current_scene
	while not game.placement_ready or not game.grove:
		await physics_frame
	await process_frame

func screenshot(file_name: String, frames: int = 24) -> void:
	if output.is_empty():
		return
	for index in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(file_name)) == OK)

func check_gameplay() -> void:
	clear_files()
	await open_game()
	game.new_game_button.pressed.emit()
	await scene_changed
	game = current_scene
	while not game.placement_ready or not game.grove or not game.started:
		await physics_frame
	await process_frame
	var hero = game.player
	assert(hero.level == 1 and hero.character_xp == 0)
	var combat_before := Vector3(hero.attack_damage, hero.max_health, hero.stamina)
	# A queued autosave predates the Warg defeat. Block the temp write to fail
	# its successor, then let the normal asynchronous retry commit both records.
	game._start_autosave()
	game._finish_autosave(true)
	assert(DirAccess.make_dir_absolute(STORE.TEMP) == OK)
	game.get_node("CampDemon2").take_damage(10000)
	assert(game._save_failed and hero.character_xp == 0 and game.xp_gain == 0)
	var on_disk: Dictionary = STORE.load_progress().data
	assert(2 not in on_disk.world_data.cleared and on_disk.shards == 0 and on_disk.veil_gems == 0)
	game._defeat_world_enemy(2)
	assert(game.shards == 20 and game.veil_gems == 1 and game._pending_xp == [XP.WARG])
	assert(DirAccess.remove_absolute(STORE.TEMP) == OK)
	game._start_autosave()
	game._finish_autosave(true)
	on_disk = STORE.load_progress().data
	assert(not game._save_failed and on_disk.world_data[XP.KEY].xp == 130 and 2 in on_disk.world_data.cleared)
	assert(on_disk.shards == 20 and on_disk.veil_gems == 1)
	assert(hero.character_xp == 130 and hero.level == 2 and game.xp_gain == 130 and game.xp_level_up)
	assert(Vector3(hero.attack_damage, hero.max_health, hero.stamina) == combat_before)
	if not output.is_empty():
		hero.global_position = game.landscape.ground_point(Vector3(33, 0, -42)) + Vector3.UP * 0.15
		await screenshot("xp-hud-level-up.png", 2)
		game._show_journal()
		await screenshot("xp-quest-journal.png")
		game._resume()
	# Continue using the real campaign defeat, Lantern and Grove interactions.
	game.get_node("DemonFox").take_damage(10000)
	game.get_node("DemonBoar").take_damage(10000)
	assert(hero.character_xp == 390)
	for i in 3:
		game.tidewarden.interact(i)
	hero.global_position = game.lantern.global_position
	game._interact_lantern()
	game._interact_lantern()
	assert(hero.character_xp == 445)
	for i in 3:
		hero.global_position = game.grove.clues[i].global_position + Vector3.BACK
		game._interact_world()
		assert(hero.character_xp == (510 if i == 2 else 445))
	# The Bear's combat and natural finale are covered by the full economy route.
	# Invoke the normal victory handler here and open the real altar from that save.
	game._bear_victory()
	game._bear_victory()
	assert(hero.character_xp == 810)
	hero.global_position = game.SHRINE.ALTAR + Vector3(0, .16, -1)
	assert(game._save_progress())
	await open_game()
	game.continue_button.pressed.emit()
	assert(game.player.character_xp == 810)
	game._interact_world()
	assert(game.awakening.active)
	assert(DirAccess.make_dir_absolute(STORE.TEMP) == OK)
	game.awakening.skip()
	game.awakening.skip()
	assert(game._save_failed and game.player.character_xp == 810 and game._pending_xp == [XP.AWAKENING])
	on_disk = STORE.load_progress().data
	assert(not on_disk.completed and not on_disk.world_data.get("lantern_awakening", false))
	assert(DirAccess.remove_absolute(STORE.TEMP) == OK)
	game._start_autosave()
	game.player.health = 57
	assert(game._save_progress())
	on_disk = STORE.load_progress().data
	assert(on_disk.completed and on_disk.world_data.lantern_awakening and on_disk.world_data.health == 57)
	assert(on_disk.world_data[XP.KEY].xp == 985 and on_disk.shards == 172 and on_disk.veil_gems == 6)
	await open_game()
	assert(game.awakening.finished() and game.player.character_xp == 985 and game.player.level == 5)
	assert(game.xp_notice_until == 0 and game._pending_xp.is_empty())
	game.continue_button.pressed.emit()
	game.player.health = 0
	game._on_player_defeated()
	assert(game._save_progress())
	await open_game()
	assert(game.player.health > 0 and game.player.character_xp == 985 and game.player.level == 5)
	assert(game.awakening.finished() and game.xp_notice_until == 0 and game._pending_xp.is_empty())
	game.continue_button.pressed.emit()
	var opening_data = game.investigation.DATA
	for id in [opening_data.ASH, opening_data.ROPE, opening_data.WARNING, opening_data.FOOTING]:
		game.player.global_position = game.investigation.targets[id]
		game._interact_world()
	game._show_journal()
	assert(game.investigation.compare("cut", opening_data.CASES[opening_data.CASE].evidence).is_empty())
	assert(game.player.character_xp == 1105 and game.player.level == 6)
	assert(STORE.load_progress().data.world_data[XP.KEY].xp == 1105)
	print("PASS XP gameplay: 985 XP baseline and 1,105 XP with the opening, duplicate defeat and Skip, failed writes, serialized retry, unchanged stats and reload")

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	if OS.get_cmdline_user_args().size() == 1:
		output = OS.get_cmdline_user_args()[0]
	clear_files()
	check_legacy()
	clear_files()
	check_ledger()
	await check_gameplay()
	await preload("res://tests/fixture_teardown.gd").free_scene_and_drain_audio(self, current_scene)
	assert(Node.get_orphan_node_ids().is_empty())
	print("PASS Chapter I XP foundation")
	quit()
