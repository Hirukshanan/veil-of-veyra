extends "res://tests/western_rise_check.gd"

const EVACUATION_QUESTS := ["Q01", "Q02", "Q03", "Q04", "Q05", "Q06"]
const QUEST_XP := [30, 120, 175, 235, 305, 350]


func assert_reward_count(count: int) -> void:
	var stored := saved_world()
	var expected_xp: int = 0 if count == 0 else QUEST_XP[count - 1]
	var expected_claims: Array[String] = []
	for index in count:
		expected_claims.append("ch1.q%02d" % (index + 1))
	assert(stored[DATA.KEY].completed == EVACUATION_QUESTS.slice(0, count))
	assert(stored[XP.KEY].claims == expected_claims)
	assert(stored[XP.KEY].xp == expected_xp and game.player.character_xp == expected_xp)
	assert(game.investigation.state().completed == EVACUATION_QUESTS.slice(0, count))


func tap_named(panel: Control, node_name: String) -> void:
	var button := panel.find_child(node_name, true, false) as Button
	assert(is_instance_valid(button), "Missing Journal control %s" % node_name)
	if panel.get("scroll") is ScrollContainer and panel.scroll.is_ancestor_of(button):
		panel.scroll.ensure_control_visible(button)
	await tap(button)


func press_caption(panel: Control, caption: String) -> void:
	for button in panel.find_children("*", "Button", true, false):
		if button.text.nocasecmp_to(caption) != 0:
			continue
		var ancestor: Node = button.get_parent()
		while ancestor != panel and not ancestor is ScrollContainer:
			ancestor = ancestor.get_parent()
		if ancestor is ScrollContainer:
			ancestor.ensure_control_visible(button)
		await tap(button)
		return
	assert(false, "Missing Journal action %s" % caption)


func open_journal_by_touch(tab: String) -> Control:
	await tap(game.mobile_hud.control("QuestScrollButton"))
	await wait_frames(24)
	var journal: Control = game.journal_view
	assert(is_instance_valid(journal))
	await tap_named(journal, "Journal" + tab)
	return journal


func closing_journal() -> void:
	await press_caption(game.journal_view, "Return to hunt")
	await wait_frames(24)
	assert(not paused)


func supported_case(panel: Control, case: String) -> void:
	var notes: Dictionary = DATA.CASES[case]
	for clue: String in notes.evidence:
		await tap_named(panel, "Link" + clue)
	await tap_named(panel, "ReviewDeduction")
	await tap_named(panel, "Theory_" + notes.answer)
	await tap_named(panel, "CheckTheory")


func inspect_scene_clue(id: String) -> void:
	if id == DATA.FIRE:
		await arrive(game.investigation.targets[id] + Vector3.RIGHT * .85, PI * .5)
	else:
		approach(id)
	assert(game.interact_button.accessibility_name == DATA.EVIDENCE[id].prompt,
		"Expected prompt for %s, saw %s" % [id, game.interact_button.accessibility_name])
	await tap(game.interact_button)


func approach_broken_seal() -> void:
	var seal: Node3D = game.seal_fragments.get_node("Scenery")
	await arrive(seal.global_position + Vector3.BACK * .65)
	assert(game.interact_button.accessibility_name in ["Investigate broken seal", DATA.EVIDENCE[DATA.SEAL_ASH].prompt])


func start_fresh() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	var isolated := OS.get_environment("APPDATA").replace("\\", "/").to_lower().trim_suffix("/")
	var user_path := OS.get_user_data_dir().replace("\\", "/").to_lower()
	assert(not isolated.is_empty() and user_path.begins_with(isolated + "/"), user_path)
	for path in [STORE.PATH, STORE.BACKUP, STORE.TEMP]:
		assert(not FileAccess.file_exists(path) and not DirAccess.dir_exists_absolute(path), "Fresh profile required")
	await open_game()
	await tap(game.new_game_button)
	while not is_instance_valid(current_scene) or not current_scene.placement_ready or not current_scene.started:
		await physics_frame
	game = current_scene
	await wait_frames(55)


func open_evacuation_case() -> Control:
	var journal := await open_journal_by_touch("Main")
	await press_caption(journal, DATA.QUESTS["Q05"].title)
	await press_caption(journal, "Open case notes")
	var panel := journal.find_child("OpeningCase", true, false) as Control
	assert(is_instance_valid(panel) and panel.case_id == "C02")
	check_layout(panel)
	return panel


func old_save_with_opening() -> void:
	var config := ConfigFile.new()
	assert(config.load(STORE.PATH) == OK)
	var world: Dictionary = config.get_value("campaign", "world")
	var old_state: Dictionary = world[DATA.KEY]
	old_state.observed = old_state.observed.filter(func(id: String) -> bool: return id in ["E01", "E02", "E03", "E04"])
	old_state.completed = ["Q01", "Q02"]
	old_state.supported.erase("C02")
	for id in [DATA.BREACH, DATA.ECHOES, DATA.CAMP, DATA.CACHE]:
		world[XP.KEY].claims.erase(DATA.QUESTS[id].reward)
	world[XP.KEY].xp = 120
	config.set_value("campaign", "version", 8)
	config.set_value("campaign", "world", world)
	assert(config.save(STORE.PATH) == OK)


func run() -> void:
	await start_fresh()
	var balances := [game.shards, game.veil_gems, game.potions]
	assert_reward_count(0)
	await approach_broken_seal()
	var previous := saved_world()
	block_write()
	await tap(game.interact_button)
	assert(not game.guardians.revealed() and not game.investigation.observed(DATA.SEAL_ASH))
	assert(saved_world() == previous)
	unblock_write()
	await tap(game.interact_button)
	assert(game.guardians.revealed() and game.investigation.observed(DATA.SEAL_ASH))
	assert_reward_count(0)
	await inspect_scene_clue(DATA.WATER_TALLY)
	await inspect_scene_clue(DATA.FIRE)
	assert(game.investigation.observed(DATA.WATER_TALLY) and game.investigation.observed(DATA.FIRE))
	assert_reward_count(0)
	for id in [DATA.ASH, DATA.ROPE, DATA.WARNING, DATA.FOOTING]:
		await inspect(id)
	assert_reward_count(1)
	var journal := await open_journal_by_touch("Cases")
	var panel := journal.find_child("OpeningCase", true, false) as Control
	await supported_case(panel, "C01")
	assert_reward_count(4)
	print("PASS Early seal and camp observations reconciled through Q04 after C01")
	await tap_named(journal, "JournalSide")
	await press_caption(journal, "Moonleaf Grove")
	await press_caption(journal, "Track quest")
	assert(game.tracked_quest == "grove")
	await tap_named(journal, "JournalMain")
	await press_caption(journal, DATA.QUESTS[DATA.CAMP].title)
	await press_caption(journal, "Track quest")
	assert(game.tracked_quest == DATA.CAMP)
	await press_caption(journal, "Open case notes")
	panel = journal.find_child("OpeningCase", true, false)
	await tap_named(panel, "Stage_deduction")
	assert(not game.investigation.observed(DATA.DEPARTURE))
	for theory: Button in panel.find_children("Theory_*", "Button", true, false):
		assert(not theory.text.contains("Neris"), "The unexamined order must not identify its author.")
	await closing_journal()

	assert(game.investigation.marker().point == game.investigation.targets[DATA.DEPARTURE])
	await inspect_scene_clue(DATA.DEPARTURE)
	assert(game.investigation.marker().point == game.western_rise.targets.dispatch)
	await approach_rise("dispatch")
	await inspect_rise("dispatch")
	assert(game.investigation.observed(DATA.DISPATCH))
	assert_reward_count(4)
	panel = await open_evacuation_case()
	var safe = game.journal_view.get_parent()
	safe.test_safe_rect = Rect2(Vector2(44, 8), Vector2(root.get_visible_rect().size.x - 64, 520))
	safe.refresh()
	await wait_frames(3)
	panel = game.journal_view.find_child("OpeningCase", true, false)
	var scroll: ScrollContainer = panel.scroll
	scroll.scroll_vertical = 0
	await process_frame
	check_layout(panel)
	assert(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page)
	# The evidence card margin accepts swipes alongside its selectable evidence button.
	await drag_case_scroll(scroll, Vector2(4, scroll.size.y * 0.5))
	safe.test_safe_rect = Rect2()
	safe.refresh()
	await wait_frames(3)
	panel = game.journal_view.find_child("OpeningCase", true, false)
	for id: String in DATA.CASES["C02"].evidence:
		await tap_named(panel, "Link" + id)
	await tap_named(panel, "ReviewDeduction")
	await tap_named(panel, "Theory_desertion")
	await tap_named(panel, "CheckTheory")
	assert(not panel.feedback.text.is_empty() and not game.investigation.state().supported.has("C02"))
	assert_reward_count(4)
	await tap_named(panel, "Theory_evacuation")
	previous = saved_world()
	block_write()
	await tap_named(panel, "CheckTheory")
	assert(not game.investigation.state().supported.has("C02") and saved_world() == previous)
	assert(game.player.character_xp == 235)
	unblock_write()
	await tap_named(panel, "CheckTheory")
	assert_reward_count(5)
	assert(game.tracked_quest == DATA.CACHE)
	assert(game.investigation.state().supported["C02"].theory == "evacuation")
	print("PASS C02 touch deduction and retry closed Q05 once")
	await closing_journal()

	await walk_mountain_approach()
	await approach_cache()
	await check_touch("locked")
	assert_stage(TREASURE.Stage.LOCKED)
	await approach_cache(true)
	await check_touch("key")
	await wait_frames(TREASURE.HANDOFF_FRAMES)
	await approach_cache()
	await check_touch("open")
	assert_stage(TREASURE.Stage.OPENED)
	await wait_frames(TREASURE.HANDOFF_FRAMES)
	assert_reward_count(5)
	previous = saved_world()
	block_write()
	await check_touch("read")
	assert_stage(TREASURE.Stage.OPENED)
	assert(not game.investigation.observed(DATA.INDEX) and saved_world() == previous)
	unblock_write()
	await check_touch("read")
	assert_stage(TREASURE.Stage.INDEX_READ)
	assert(game.investigation.observed(DATA.INDEX))
	await wait_frames(TREASURE.HANDOFF_FRAMES)
	await check_touch("read")
	assert_reward_count(6)
	assert(game.guardians.can_track(game.tracked_quest))
	assert([game.shards, game.veil_gems, game.potions] == balances)
	journal = await open_journal_by_touch("Completed")
	await press_caption(journal, DATA.QUESTS["Q06"].title)
	assert(journal.selected == "Q06")
	await closing_journal()
	await resume_cache()
	assert_reward_count(6)
	assert_stage(TREASURE.Stage.INDEX_READ)

	# Completion claims must have the physical source as well as the Journal entry.
	var missing_index: Dictionary = STORE.load_progress().data
	missing_index.world_data[TREASURE.SAVE_KEY][TREASURE.CACHE_ID] = TREASURE.Stage.OPENED
	assert(STORE.save_progress(missing_index) == ERR_INVALID_DATA)
	assert_reward_count(6)
	game._finish_autosave(true)
	old_save_with_opening()
	await resume_cache()
	assert_reward_count(2)
	assert(game.guardians.revealed() and game.investigation.observed(DATA.DISPATCH) and game.investigation.observed(DATA.INDEX))
	assert_stage(TREASURE.Stage.INDEX_READ)
	await approach_broken_seal()
	await tap(game.interact_button)
	assert(game.investigation.observed(DATA.SEAL_ASH))
	assert_reward_count(3)
	for id in [DATA.WATER_TALLY, DATA.FIRE, DATA.DEPARTURE]:
		await inspect_scene_clue(id)
	assert_reward_count(4)
	panel = await open_evacuation_case()
	await supported_case(panel, "C02")
	assert_reward_count(6)
	await finish("PASS Warden evacuation: six quests, physical touch, C02, early proofs, H01, failed-write retry and legacy saves")
