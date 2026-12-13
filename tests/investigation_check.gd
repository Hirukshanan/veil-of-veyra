extends SceneTree

const SCENE := preload("res://scenes/chapter_one.tscn")
const STORE := preload("res://scripts/campaign_store.gd")
const DATA := preload("res://scripts/chapter_investigation.gd")
const XP := preload("res://scripts/character_progression.gd")
const TEARDOWN := preload("res://tests/fixture_teardown.gd")

var game
var output := ""

func _initialize() -> void:
	call_deferred("run")

func open_game() -> void:
	assert(change_scene_to_packed(SCENE) == OK)
	await scene_changed
	game = current_scene
	while not game.placement_ready or not is_instance_valid(game.investigation):
		await physics_frame
	await process_frame

func saved_world() -> Dictionary:
	return STORE.load_progress().data.world_data

func tap(control: Control) -> void:
	assert(control.is_visible_in_tree() and not control.disabled)
	var touch := InputEventScreenTouch.new()
	await process_frame
	touch.position = root.get_final_transform() * control.get_global_rect().get_center()
	touch.pressed = true
	Input.parse_input_event(touch)
	Input.flush_buffered_events()
	await process_frame
	var release := touch.duplicate() as InputEventScreenTouch
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	for step in 3:
		await process_frame

func approach(id: String) -> void:
	var point: Vector3 = game.investigation.targets[id]
	game.player.global_position = game.landscape.ground_point(point + Vector3.BACK * .45) + Vector3.UP * .14
	game.player.velocity = Vector3.ZERO
	game._update_objective()
	assert(game.investigation.nearby() == id and game.interact_button.visible)

func inspect(id: String) -> void:
	approach(id)
	await tap(game.interact_button)

func capture(file: String, frames := 2) -> void:
	if output.is_empty():
		return
	for frame in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(file)) == OK)

func measure_rendering() -> void:
	var feature = game.investigation
	var actor: CharacterBody3D = game.player
	actor.set_physics_process(false)
	var stats := {}
	for enabled in [false, true, true, false]:
		feature.visible = enabled
		game.investigation = feature if enabled else null
		var label := "enabled" if enabled else "baseline"
		if not stats.has(label):
			stats[label] = {"times": [], "calls": []}
		for warmup in 18:
			await RenderingServer.frame_post_draw
		var previous := Time.get_ticks_usec()
		for frame in 45:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			stats[label].times.append((now - previous) / 1000.0)
			stats[label].calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			previous = now
	feature.show()
	game.investigation = feature
	actor.set_physics_process(true)
	var profile := {}
	for key in stats:
		var times: Array = stats[key].times
		var calls: Array = stats[key].calls
		times.sort()
		calls.sort()
		profile[key] = {"p50_ms": times[45], "p95_ms": times[85], "median_draw_calls": calls[45]}
	profile["samples_per_condition"] = 90
	profile["clue_mesh_batches"] = feature.get_child_count()
	FileAccess.open(output.path_join("desktop-render-profile.json"), FileAccess.WRITE).store_string(JSON.stringify(profile, "  "))

func open_case() -> Control:
	game._show_journal()
	var journal = game.journal_view
	assert(is_instance_valid(journal))
	var cases: Button
	for button in journal.find_children("*", "Button", true, false):
		if button.text == "Cases":
			cases = button
			break
	assert(cases != null)
	for frame in 24:
		await process_frame
	await tap(cases)
	return journal.find_child("OpeningCase", true, false)

func check_layout(panel: Control) -> void:
	var journal = game.journal_view
	assert(journal.reveal.get_global_rect().encloses(panel.get_global_rect().grow(-1.0)), "Case panel %s extends outside parchment %s" % [panel.get_global_rect(), journal.reveal.get_global_rect()])
	var scrolls := panel.find_children("*", "ScrollContainer", true, false).filter(func(node): return node.get_viewport() == panel.get_viewport())
	assert(scrolls.size() == 1, "Unexpected case scroll containers: %s" % [scrolls.map(func(node): return node.get_path())])
	for scroll in scrolls:
		assert(scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED)
		assert(scroll.size.y >= 75 and scroll.size.x >= 160, "Case scroll viewport is too small: %s" % scroll.size)
	for control in panel.find_children("*", "Button", true, false):
		assert(control.size.y >= 48)

func drag_case_scroll(scroll: ScrollContainer, text_offset := Vector2(31, 10)) -> void:
	scroll.scroll_vertical = 0
	await process_frame
	var point := scroll.get_global_rect().position + text_offset
	var touch := InputEventScreenTouch.new()
	touch.index = 4
	touch.position = point
	touch.pressed = true
	root.push_input(touch, true)
	await process_frame
	assert(scroll.pointer == touch.index, "Touch on case text must reach its scroll container.")
	var move := InputEventScreenDrag.new()
	move.index = touch.index
	move.position = point - Vector2(0, 150)
	move.relative = Vector2(0, -150)
	root.push_input(move, true)
	await process_frame
	assert(scroll.scroll_vertical > 0, "Case drag did not move the scroll offset (%s / %s)." % [scroll.get_v_scroll_bar().page, scroll.get_v_scroll_bar().max_value])
	var release := touch.duplicate() as InputEventScreenTouch
	release.position = move.position
	release.pressed = false
	root.push_input(release, true)
	await process_frame
	assert(scroll.scroll_vertical > 0, "Dragging the case panel must scroll its contents.")

func check_invalid_records() -> void:
	var valid: Dictionary = STORE.load_progress().data
	for invalid in [
		{"observed": [DATA.ASH, DATA.ASH], "completed": [DATA.SHORE], "supported": {}},
		{"observed": ["E11"], "completed": [], "supported": {}},
		{"observed": DATA.EVIDENCE.keys(), "completed": [DATA.SHORE, DATA.BELL],
			"supported": {DATA.CASE: {"theory": "accident", "evidence": [DATA.ROPE, DATA.WARNING, DATA.FOOTING]}}},
	]:
		var data: Dictionary = valid.duplicate(true)
		data.world_data[DATA.KEY] = invalid
		assert(STORE.save_progress(data) != OK)
	var incomplete: Dictionary = valid.duplicate(true)
	incomplete.world_data[XP.KEY].claims.erase("ch1.q02")
	incomplete.world_data[XP.KEY].xp = 30
	assert(STORE.save_progress(incomplete) != OK)
	assert(STORE.load_progress().data == valid)

func write_legacy() -> void:
	var data := STORE.DEFAULTS.duplicate()
	data.completed = true
	data.shards = 88
	data.veil_gems = 4
	data.blade_level = 2
	var world := STORE.fresh_world()
	world.erase(DATA.KEY)
	world.cleared = [0, 2, 5]
	world.seal_fragments = [0, 1, 2]
	world.guardian_quest = {"investigated": true, "fox_defeated": true, "regions": []}
	world.lantern = true
	world.ancient_grove_investigated = true
	world.cursed_bear_defeated = true
	world.lantern_awakening = true
	for id in [XP.WOLVES[0], XP.WARG, XP.FOX, XP.LANTERN, XP.GROVE, XP.BEAR, XP.AWAKENING]:
		XP.add_claim(world[XP.KEY], id)
	var config := ConfigFile.new()
	config.set_value("campaign", "version", 7)
	for key in STORE.DEFAULTS:
		config.set_value("campaign", key, data[key])
	config.set_value("campaign", "world", world)
	assert(config.save(STORE.PATH) == OK)

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	if OS.get_cmdline_user_args().size() == 1:
		output = OS.get_cmdline_user_args()[0]
	for path in [STORE.PATH, STORE.BACKUP, STORE.TEMP]:
		if FileAccess.file_exists(path):
			assert(DirAccess.remove_absolute(path) == OK)
	await open_game()
	game.new_game_button.pressed.emit()
	await scene_changed
	game = current_scene
	while not game.placement_ready or not game.started or not is_instance_valid(game.investigation):
		await process_frame
	for index in 55:
		await physics_frame
	assert(game.opening.has_beat(game.opening.BELL))
	assert(game.investigation.nearby().is_empty() and game.investigation.marker().point == game.investigation.targets[DATA.ASH])
	await inspect(DATA.ROPE)
	assert(saved_world()[DATA.KEY].observed == [DATA.ROPE] and game.player.character_xp == 0)
	assert(not DATA.active(game.investigation.state(), DATA.BELL))
	await inspect(DATA.ROPE)
	assert(saved_world()[DATA.KEY].observed == [DATA.ROPE])
	await inspect(DATA.ASH)
	assert(game.player.character_xp == 30 and saved_world()[DATA.KEY].completed == [DATA.SHORE])
	assert(game.investigation.marker().radius == 7.0)
	await inspect(DATA.WARNING)
	await capture("01-physical-warning.png")
	if not output.is_empty():
		await measure_rendering()
	await inspect(DATA.FOOTING)
	assert(game.investigation.bell_observations() == 3 and game.investigation.marker().is_empty())
	var panel := await open_case()
	assert(is_instance_valid(panel))
	await process_frame
	check_layout(panel)
	var safe = game.journal_view.get_parent()
	var bounds := root.get_visible_rect()
	# Force overflow even when the headless window is taller than mobile landscape.
	safe.test_safe_rect = Rect2(Vector2(44, 8), Vector2(bounds.size.x - 64, minf(bounds.size.y - 22, 560)))
	safe.refresh()
	await process_frame
	assert(safe.get_global_rect().encloses(game.journal_view.get_global_rect()))
	check_layout(panel)
	var scroll: ScrollContainer = panel.scroll
	await drag_case_scroll(scroll)
	safe.test_safe_rect = Rect2()
	safe.refresh()
	await process_frame
	check_layout(panel)
	for id in DATA.CASES[DATA.CASE].evidence:
		var link: Button = panel.find_child("Link" + id, true, false)
		scroll.ensure_control_visible(link)
		await tap(link)
	scroll.scroll_vertical = 0
	await process_frame
	await capture("02-case-journal.png")
	await tap(panel.find_child("ReviewDeduction", true, false))
	var hint_button: Control = panel.find_child("RevealHint", true, false)
	for index in 3:
		await tap(hint_button)
	assert(panel.hints_shown == 3 and "diagonal cut" in panel.hint.text)
	var beast: Button = panel.find_child("Theory_beast", true, false)
	scroll.ensure_control_visible(beast)
	await tap(beast)
	var submit: Button = panel.find_child("CheckTheory", true, false)
	await tap(submit)
	assert("claw marks" in panel.feedback.text and not game.investigation.state().supported.has(DATA.CASE))
	assert(game.player.character_xp == 30 and game.shards == 0 and game.veil_gems == 0)
	var correct: Button = panel.find_child("Theory_cut", true, false)
	scroll.ensure_control_visible(correct)
	await tap(correct)
	assert(panel.linked.size() == 3)
	assert(DirAccess.make_dir_absolute(STORE.TEMP) == OK)
	await tap(submit)
	assert(game.investigation.state().supported.has(DATA.CASE) and game._save_failed)
	assert(game.player.character_xp == 30 and not saved_world()[DATA.KEY].supported.has(DATA.CASE))
	assert(DirAccess.remove_absolute(STORE.TEMP) == OK)
	panel = game.journal_view.find_child("OpeningCase", true, false)
	var retry: Button
	for button in panel.find_children("*", "Button", true, false):
		if button.text == "Retry save":
			retry = button
	assert(retry != null)
	await tap(retry)
	assert(game.player.character_xp == 120 and game.player.level == 2 and not game._save_failed)
	assert(saved_world()[DATA.KEY].completed == [DATA.SHORE, DATA.BELL])
	assert(saved_world()[XP.KEY].claims == ["ch1.q01", "ch1.q02"])
	check_invalid_records()
	await capture("03-supported-conclusion.png")
	game._resume()
	game.player.health = 0
	game._on_player_defeated()
	assert(game._save_progress())
	await open_game()
	assert(game.player.character_xp == 120 and game.player.health > 0 and game.xp_gain == 0)
	assert(game.investigation.state().supported[DATA.CASE].theory == "cut")
	game.continue_button.pressed.emit()
	await inspect(DATA.FOOTING)
	assert(game.player.character_xp == 120 and game.investigation.state().observed.size() == 4)
	game.player.global_position = game.seal_fragments.get_node("Scenery").global_position
	game._interact_world()
	assert(game.guardians.revealed())
	assert(game._save_progress())
	write_legacy()
	await open_game()
	assert(game.completed and game.awakening.finished() and game.shards == 88 and game.veil_gems == 4 and game.blade_level == 2)
	assert(game.player.character_xp == 875 and game.investigation.state() == DATA.empty())
	assert(STORE.read_file(STORE.PATH).source_version == STORE.VERSION)
	assert(not game.investigation.guiding())
	await TEARDOWN.free_scene_and_drain_audio(self, current_scene)
	assert(Node.get_orphan_node_ids().is_empty())
	print("PASS Chapter I investigation: physical touch clues, early bank, hints, wrong/correct deduction, failed-write retry, 120 XP, death/reload and v7 completion")
	quit()

