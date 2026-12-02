extends SceneTree

const SAVE := preload("res://scripts/campaign_store.gd")
var game
var output := ""

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for frame in count:
		await process_frame

func capture(file: String) -> void:
	if output.is_empty():
		return
	await frames(5)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(file + ".png")) == OK)

func tap(target: Button) -> void:
	var screen_transform := root.get_final_transform()
	var point := screen_transform * target.get_global_rect().get_center()
	var touch := InputEventScreenTouch.new()
	touch.position = point
	touch.pressed = true
	Input.parse_input_event(touch)
	Input.flush_buffered_events()
	await process_frame
	touch.pressed = false
	Input.parse_input_event(touch)
	Input.flush_buffered_events()
	await frames(3)

func open_game() -> void:
	assert(change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) == OK)
	await scene_changed
	game = current_scene
	while not is_instance_valid(game.title_screen):
		await process_frame
	await frames(8)

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		output = args[0]
	root.size = Vector2i(1600, 738)
	Input.emulate_mouse_from_touch = true
	var seed := SAVE.DEFAULTS.duplicate()
	seed.shards = 19
	seed.veil_gems = 4
	seed.world_data = SAVE.fresh_world()
	assert(SAVE.save_progress(seed) == OK)
	await open_game()
	game.title_screen.find_child("Store",true,false).pressed.emit()
	await frames(6)
	var store = game.get_node("StoreScreen")
	assert(store.card_buttons.size() == 1 and store.selected == 0)
	assert(store.quantity.text == "Carried 3 · Store cap 5")
	# Foraged potions can take the inventory above the Store purchase cap.
	game.potions = 14
	store._refresh()
	assert(store.quantity.text == "Carried 14 · Store cap 5")
	assert(game.buy_store_item(0) == "Potion pouch is full")
	await capture("Foraged_inventory_1600x738")
	game.potions = 3
	store._refresh()
	assert(game.get_node("ChapterIslandMusic").exploration.playing)
	var card_size: Vector2 = store.card_buttons[0].size
	assert(card_size.x < store.card_scroll.size.x * .50)
	await capture("Consumables_1600x738")
	await tap(store.category_buttons[1])
	assert(store.card_buttons[1].size.is_equal_approx(card_size))
	root.size = Vector2i(1280, 720)
	await frames(9)
	for index in 3:
		await tap(store.category_buttons[index])
		assert(store.item_name.get_global_rect().end.x <= root.get_visible_rect().end.x)
		assert(store.item_name.get_global_rect().end.y < root.get_visible_rect().end.y)
		assert(store.purchase.get_global_rect().end.y <= root.get_visible_rect().end.y)
		await capture(["Consumables_1280x720","Equipment_1280x720","Cosmetics_1280x720"][index])
	root.size = Vector2i(1600, 738)
	await frames(9)
	await tap(store.category_buttons[1])
	assert(store.category == 1 and store.card_buttons.size() == 3)
	await tap(store.card_buttons[3])
	assert(store.selected == 3 and store.item_name.text == "Reinforced Ranger Armor")
	await tap(store.card_buttons[1])
	assert(store.selected == 1 and store.item_name.text == "Embersteel Sword")
	assert(store.purchase.text == "Buy" and not store.purchase.disabled)
	await tap(store.purchase)
	assert(store.feedback.text == "Insufficient Tide Shards" and game.shards == 19 and not game.owns_gear("blade",1))
	await capture("Equipment_1600x738")
	await tap(store.category_buttons[2])
	assert(store.card_buttons.size() == 1 and store.purchase.visible and store.price_icon.texture == store.CURRENCIES.GEM)
	assert(game.outfit_selection() == 0 and not game.owns_gear("outfit",1))
	assert(game.select_outfit(1) == "Outfit unavailable.")
	# Block the real save file write after validation succeeds.
	var before_failure: Dictionary = SAVE.load_progress().data
	var previous_world: Dictionary = game.world_data.duplicate(true)
	var previous_health: int = game.player.health
	DirAccess.remove_absolute(SAVE.TEMP)
	assert(DirAccess.make_dir_absolute(SAVE.TEMP) == OK)
	assert(game.buy_store_item(0) == "Purchase could not be saved")
	assert(game.buy_store_item(2) == "Purchase could not be saved")
	assert(game.buy_store_item(4) == "Purchase could not be saved")
	for slot in ["blade", "armor"]:
		assert(game.change_gear(slot, true).begins_with("Save failed."))
	assert(game.world_data == previous_world and game.player.health == previous_health)
	assert(game.potions == 3 and game.shards == 19 and game.veil_gems == 4)
	assert(game.blade_level == 0 and game.armor_level == 0)
	assert(game.player.attack_damage == 1 and game.player.max_health == 100)
	assert(SAVE.load_progress().data == before_failure)
	assert(DirAccess.remove_absolute(SAVE.TEMP) == OK)
	print("PASS failed potion, shield, outfit, blade upgrade and armor upgrade saves restore live and saved state")
	game.veil_gems = 1
	assert(game.buy_store_item(store.selected) == "Insufficient Veil Gems")
	game.veil_gems = 2
	store.buy_after = 0
	await tap(store.purchase)
	assert(store.feedback.text == "Purchase Successful" and store.purchase.disabled)
	assert(game.shards == 19 and game.veil_gems == 0 and store.header_balances.gem_label.text == "0")
	assert(game.buy_store_item(store.selected) == "Already owned" and game.outfit_selection() == 0)
	await capture("Cosmetics_1600x738")
	game.shards = 80
	var old_gear: Dictionary = game.gear_selection()
	var old_attack: int = game.player.attack_damage
	var old_health: int = game.player.max_health
	store._choose_category(1)
	store.buy_after = 0
	await frames(5)
	await tap(store.purchase)
	assert(store.feedback.text == "Purchase Successful" and store.header_balances.shard_label.text == "60")
	assert(store.purchase.disabled and game.owns_gear("blade",1) and game.blade_level == 0)
	assert(game.buy_store_item(1) == "Already owned" and game.shards == 60)
	await capture("Purchase_success")
	assert(game.buy_store_item(2) == "Purchase Successful")
	assert(game.buy_store_item(3) == "Purchase Successful")
	assert(game.gear_selection() == old_gear and game.player.attack_damage == old_attack and game.player.max_health == old_health)
	assert(game.shards == 25 and game.veil_gems == 0)
	store._choose_category(0)
	store.buy_after = 0
	store.purchase.pressed.emit()
	store.purchase.pressed.emit()
	assert(game.shards == 17 and game.potions == 4)
	store.buy_after = 0
	store.purchase.pressed.emit()
	assert(game.shards == 9 and game.potions == 5)
	assert(game.buy_store_item(0) == "Potion pouch is full" and game.shards == 9)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(4)
	assert(game.title_screen.visible and not game.has_node("StoreScreen"))
	game.title_screen.find_child("Armory",true,false).pressed.emit()
	await frames(5)
	var armory = game.get_node("Armory")
	armory._inspect(1)
	assert(not armory.equip_button.disabled)
	await capture("Armory_owned")
	assert(game.select_gear("blade",1) == "Loadout saved.")
	assert(game.select_gear("shield",0) == "Loadout saved.")
	assert(game.select_gear("armor",1) == "Loadout saved.")
	await tap(armory.tabs[3])
	await tap(armory.choices[1])
	assert(armory.modular_preview.body.mesh != armory.modular_preview.ranger_mesh and game.outfit_selection() == 0)
	await tap(armory.equip_button)
	assert(game.outfit_selection() == 1 and game.modular.sword.visible and game.modular.shield.visible)
	assert(not game.modular.plates[0].visible and game.modular.body.mesh.resource_path.ends_with("warden.res"))
	assert(game.player.attack_damage == old_attack and game.player.max_health == old_health)
	await capture("Crimson_Warden_Armory")
	armory._close()
	await open_game()
	assert(game.outfit_selection() == 1 and game.veil_gems == 0)
	assert(game.modular.body.mesh.resource_path.ends_with("warden.res"))
	assert(game.select_outfit(0) == "Outfit applied." and game.modular.plates[0].visible)
	assert(game.select_outfit(1) == "Outfit applied.")
	assert(game.gear_selection() == {"blade":1,"shield":0,"armor":1} and game.shards == 9 and game.veil_gems == 0 and game.potions == 5)
	game.continue_button.pressed.emit()
	game._pause_game()
	for button in game.menu_box.get_children():
		if button is Button and button.text == "Store":
			button.pressed.emit()
			break
	await frames(3)
	assert(paused and game.has_node("StoreScreen"))
	game.get_node("StoreScreen").close()
	await frames(4)
	assert(paused and game.pause_menu_open and game.overlay.visible)
	var legacy := ConfigFile.new()
	assert(legacy.load(SAVE.PATH) == OK)
	legacy.set_value("campaign", "version", 5)
	legacy.set_value("campaign", "blade_level", 1)
	legacy.set_value("campaign", "armor_level", 1)
	var old_world: Dictionary = legacy.get_value("campaign", "world")
	old_world.erase(SAVE.OWNED_EQUIPMENT)
	legacy.set_value("campaign", "world", old_world)
	assert(legacy.save(SAVE.PATH) == OK)
	await open_game()
	assert(game.gear_selection() == {"blade":1,"shield":0,"armor":1} and game.shards == 9 and game.veil_gems == 0)
	assert(game.owns_gear("blade",1) and game.owns_gear("shield",0) and game.owns_gear("armor",1))
	# Currency boundaries are exercised only in this isolated test profile.
	game.shards = SAVE.MAXIMUMS.shards - 1
	game.veil_gems = SAVE.MAXIMUMS.veil_gems - 1
	game._award_shards(8)
	game._award_veil_gems(2)
	assert(game.shards == SAVE.MAXIMUMS.shards and game.veil_gems == SAVE.MAXIMUMS.veil_gems)
	assert(game._save_progress(false))
	var capped: Dictionary = SAVE.load_progress().data
	assert(capped.shards == game.shards and capped.veil_gems == game.veil_gems)
	for currency in ["shards", "veil_gems"]:
		for invalid_value in [-1, SAVE.MAXIMUMS[currency] + 1]:
			var invalid := capped.duplicate(true)
			invalid[currency] = invalid_value
			assert(SAVE.save_progress(invalid) == ERR_INVALID_DATA)
			assert(SAVE.load_progress().data == capped)
	print("PASS both currency caps and safe rejection of invalid balances")
	await preload("res://tests/fixture_teardown.gd").free_scene_and_drain_audio(self, game)
	print("PASS touch tabs, selection, insufficient/success, balances, rapid tap, potion cap, Armory ownership, in-game Store, Back, reload and v5 migration")
	quit()
