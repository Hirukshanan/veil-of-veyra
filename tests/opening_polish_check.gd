extends "res://tests/investigation_check.gd"

var frame_counts := {}

func settle(count := 12) -> void:
	for i in count:
		await process_frame

func record_frame(clip: String) -> void:
	if output.is_empty():
		return
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(960, 540, Image.INTERPOLATE_BILINEAR)
	var folder := output.path_join(clip)
	DirAccess.make_dir_recursive_absolute(folder)
	var index: int = frame_counts.get(clip, 0)
	assert(frame.save_jpg(folder.path_join("frame-%04d.jpg" % index), .86) == OK)
	frame_counts[clip] = index + 1

func record_guide(clip: String, count := 18) -> void:
	if output.is_empty():
		return
	for i in count:
		await settle(4)
		await record_frame(clip)

func push_into_bell(start: Vector3, direction: Vector3, mode: String, record := false) -> void:
	var hero: CharacterBody3D = game.player
	hero.global_position = game.landscape.ground_point(start) + Vector3.UP * .04
	hero.velocity = Vector3.ZERO
	hero._dodge_cooldown = 0
	await settle(5)
	var local := direction.rotated(Vector3.UP, -hero._camera_pivot.global_rotation.y)
	hero.set_move_input(Vector2(local.x, local.z))
	hero.sprint_enabled = mode == "sprint"
	if mode == "dodge":
		hero.dodge()
	var hit := false
	for i in 48:
		await physics_frame
		for index in hero.get_slide_collision_count():
			var object := hero.get_slide_collision(index).get_collider()
			if is_instance_valid(object) and object.name == "BellStructure":
				hit = true
		if record and i % 4 == 0:
			await record_frame("bell-collision")
	hero.set_move_input(Vector2.ZERO)
	hero.sprint_enabled = false
	assert(hit, "Aru must collide with visible bell geometry during %s from %s" % [mode, start])

func follow_guide(action: String) -> void:
	await settle()
	assert(game.feature_guide.step == action, "Expected guidance %s, got %s" % [action, game.feature_guide.step])
	assert(is_instance_valid(game.feature_guide._target))
	assert(game.feature_guide._panel.visible, "Missing instruction card for " + action)

func find_button(host: Node, caption: String) -> Button:
	for item in host.find_children("*", "Button", true, false):
		if item.text == caption:
			return item
	return null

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
	while not game.started or not game.placement_ready or not is_instance_valid(game.feature_guide):
		await process_frame
	var origin: Vector3 = game.investigation.targets[DATA.ROPE] + Vector3(1.18, -.65, -.24)
	await push_into_bell(origin + Vector3(-1.02, 0, 1.85), Vector3.FORWARD, "walk", true)
	await capture("01-solid-bell.png")
	await push_into_bell(origin + Vector3(1.02, 0, -1.72), Vector3.BACK, "sprint")
	await push_into_bell(origin + Vector3(-2.2, 0, .01), Vector3.RIGHT, "dodge")
	approach(DATA.ASH)
	await follow_guide("clue_read")
	var normal: Rect2 = game.feature_guide._target.get_global_rect()
	game.mobile_hud.profile = {"preset":"Left-Handed", "controls":{"InteractButton":{"x":.26,"y":.35,"scale":1.0}}}
	game.mobile_hud.refresh()
	await settle()
	assert(game.feature_guide._target == game.interact_button and game.feature_guide._target.get_global_rect().position != normal.position)
	await capture("02-clue-arrow.png")
	await record_guide("investigation-guidance")
	await tap(game.interact_button)
	assert(game.feature_guide._known("clue_read") and game.player.character_xp == 30)
	await follow_guide("journal_open")
	for id in [DATA.ROPE, DATA.WARNING, DATA.FOOTING]:
		await inspect(id)
	var journal_button: Button = game.mobile_hud.control("QuestScrollButton")
	await tap(journal_button)
	await follow_guide("cases_open")
	var case_tab: Button = game.journal_view.find_child("JournalCases", true, false)
	await record_guide("investigation-guidance", 14)
	await tap(case_tab)
	await follow_guide("case_link")
	var panel: Control = game.journal_view.find_child("OpeningCase", true, false)
	await capture("03-case-notes.png")
	await record_guide("investigation-guidance", 14)
	for id in [DATA.ROPE, DATA.WARNING, DATA.FOOTING]:
		var link: Button = panel.find_child("Link" + id, true, false)
		panel.scroll.ensure_control_visible(link)
		await tap(link)
	await follow_guide("case_review")
	await tap(panel.find_child("ReviewDeduction", true, false))
	await follow_guide("case_theory")
	var theory: Button = panel.find_child("Theory_cut", true, false)
	panel.scroll.ensure_control_visible(theory)
	await tap(theory)
	await follow_guide("case_confirmed")
	await tap(panel.find_child("CheckTheory", true, false))
	await follow_guide("case_follow")
	assert(game.player.character_xp == 120)
	await capture("04-resolved.png")
	await record_guide("investigation-guidance", 14)
	await tap(game.journal_view.find_child("FollowCase", true, false))
	await settle(25)
	assert(game.feature_guide._known("case_follow"))
	game._save_and_return_from_pause()
	game._open_title_settings()
	await settle()
	var result_button := find_button(game.settings_screen, "Store")
	assert(result_button != null, "Settings must expose a Store guide replay.")
	game.settings_screen.scroll.ensure_control_visible(result_button)
	await tap(result_button)
	assert(game.feature_guide.replaying("store"))
	game.settings_screen.cancel()
	await follow_guide("store_open")
	await record_guide("equipment-guidance", 12)
	await tap(game.title_screen.find_child("Store", true, false))
	await follow_guide("store_category")
	var store = game.get_node("StoreScreen")
	await capture("05-store-guidance.png")
	await record_guide("equipment-guidance")
	await tap(store.category_buttons[0])
	await follow_guide("store_item")
	await tap(store.card_buttons[store.selected])
	await follow_guide("store_details")
	await record_guide("equipment-guidance", 12)
	await tap(game.feature_guide._acknowledge)
	await follow_guide("store_currency")
	await tap(game.feature_guide._acknowledge)
	assert(game.shards == 0 and game.veil_gems == 0 and game.potions == 3)
	store.close()
	assert(game.replay_guidance("armory"))
	await follow_guide("armory_open")
	await record_guide("equipment-guidance", 12)
	await tap(game.title_screen.find_child("Armory", true, false))
	await follow_guide("armory_category")
	var armory = game.get_node("Armory")
	await tap(armory.tabs[0])
	await follow_guide("armory_item")
	await capture("06-armory-guidance.png")
	await record_guide("equipment-guidance")
	await tap(armory.choices[0])
	await follow_guide("armory_equip_tip")
	await tap(game.feature_guide._acknowledge)
	await follow_guide("armory_upgrade_tip")
	await record_guide("equipment-guidance", 12)
	await tap(game.feature_guide._acknowledge)
	assert(game.shards == 0 and game.blade_level == 0 and game.gear_selection().blade == 0)
	armory._close()
	assert(game.feature_guide.skip())
	assert(game.replay_guidance("investigation"))
	await open_game()
	assert(game.feature_guide._known("hidden") and game.feature_guide._known("store_currency") and game.feature_guide._known("armory_upgrade_tip"))
	assert(game.feature_guide.replaying("investigation") and game.player.character_xp == 120)
	game.continue_button.pressed.emit()
	game._show_journal()
	game.journal_view.choose("Cases", "")
	panel = game.journal_view.find_child("OpeningCase", true, false)
	assert(not panel.case_resolved() and game.investigation.state().supported.has(DATA.CASE))
	panel.linked.assign([DATA.ROPE, DATA.WARNING, DATA.FOOTING])
	panel.set_stage("deduction")
	panel._select_theory("cut")
	panel._submit()
	assert(panel.case_resolved() and game.player.character_xp == 120)
	await TEARDOWN.free_scene_and_drain_audio(self, current_scene)
	assert(Node.get_orphan_node_ids().is_empty())
	print("PASS opening polish: solid bell, walk sprint dodge, physical clues, customized arrow, Cases, Store and Armory, replay and no spending")
	quit()

