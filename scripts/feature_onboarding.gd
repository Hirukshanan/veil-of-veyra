extends Control

const KEY := "guided_features"
const CORE := preload("res://scripts/chapter_tutorial.gd")
const POINTER := preload("res://scripts/guide_pointer.gd")
const SAFE := preload("res://scripts/safe_area.gd")
const GROUPS := {
	"investigation": ["clue_read", "journal_open", "cases_open", "case_link", "case_review", "case_theory", "case_confirmed", "quest_track", "case_follow"],
	"store": ["store_open", "store_category", "store_item", "store_details", "store_currency"],
	"armory": ["armory_open", "armory_category", "armory_item", "armory_equip_tip", "armory_upgrade_tip"],
}

var game
var step := ""
var gameplay_active := false
var _target: Control
var _message: Label
var _acknowledge: Button
var _panel: PanelContainer
var _clock := 0.0
var _heights: Dictionary = {}

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("181414f5")
	skin.border_color = Color("b89360")
	skin.set_border_width_all(1)
	skin.border_width_left = 3
	skin.set_corner_radius_all(5)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		skin.set_content_margin(side, 10)
	_panel.add_theme_stylebox_override("panel", skin)
	add_child(_panel)
	var stack := VBoxContainer.new()
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	_panel.add_child(stack)
	_message = Label.new()
	_message.mouse_filter = MOUSE_FILTER_IGNORE
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.add_theme_font_override("font", CORE.BODY_FONT)
	_message.add_theme_font_size_override("font_size", 21)
	_message.add_theme_color_override("font_color", CORE.INK)
	stack.add_child(_message)
	_acknowledge = Button.new()
	_acknowledge.text = "Got it"
	_acknowledge.custom_minimum_size.y = 48
	_acknowledge.add_theme_font_override("font", CORE.TITLE_FONT)
	_acknowledge.pressed.connect(func(): record(step))
	stack.add_child(_acknowledge)
	_panel.hide()

func _state() -> Dictionary:
	var saved: Variant = game.world_data.get(KEY)
	if not saved is Dictionary:
		saved = {}
		game.world_data[KEY] = saved
	return saved

func _known(id: String) -> bool:
	var saved: Variant = game.world_data.get(KEY, {})
	return saved is Dictionary and saved.get(id, false) == true

func _enabled(group: String) -> bool:
	var core: Variant = game.world_data.get(CORE.SAVE_KEY)
	var skipped: bool = core is Dictionary and core.get("skipped", false) == true
	return _known("replay_" + group) or (not skipped and not _known("hidden"))

func record(id: String) -> void:
	if id.is_empty() or _known(id):
		return
	for group in GROUPS:
		if id not in GROUPS[group]:
			continue
		if not _enabled(group):
			return
		_state()[id] = true
		if id == GROUPS[group].back():
			_state().erase("replay_" + group)
		if game.started or game._has_valid_journey():
			game._save_progress()
		_refresh()
		return

func replaying(group: String) -> bool:
	return _known("replay_" + group)

func replay(group: String) -> bool:
	if not GROUPS.has(group):
		return false
	var old: Dictionary = _state().duplicate()
	for id in GROUPS[group]:
		_state().erase(id)
	_state()["replay_" + group] = true
	if not game._save_progress(game.started):
		game.world_data[KEY] = old
		return false
	return true

func skip() -> bool:
	var old: Dictionary = _state().duplicate()
	for group in GROUPS:
		_state().erase("replay_" + group)
	_state().hidden = true
	if not game._save_progress(game.started):
		game.world_data[KEY] = old
		return false
	_refresh()
	return true

func _process(delta: float) -> void:
	_clock += delta
	if _clock >= .10:
		_clock = 0
		_refresh()
	if is_instance_valid(_target):
		queue_redraw()

func _refresh() -> void:
	gameplay_active = false
	var proposal := _next()
	if proposal.is_empty():
		step = ""
		_target = null
		_panel.hide()
		queue_redraw()
		return
	_target = proposal[1]
	if not is_instance_valid(_target) or not _target.is_visible_in_tree():
		step = ""
		_panel.hide()
		queue_redraw()
		return
	gameplay_active = not get_tree().paused
	if gameplay_active and is_instance_valid(game.tutorial_state()):
		game.tutorial_state().hide()
	if step != proposal[0]:
		step = proposal[0]
		_message.text = proposal[2]
		_acknowledge.visible = proposal.size() > 3
		_heights.clear()
	_panel.show()
	_place()

func _next() -> Array:
	if is_instance_valid(game.settings_screen) and game.settings_screen.is_visible_in_tree():
		return []
	var store = game.get_node_or_null("StoreScreen")
	if is_instance_valid(store) and store.visible:
		return _store(store) if _enabled("store") else []
	var armory = game.get_node_or_null("Armory")
	if is_instance_valid(armory) and armory.visible:
		return _armory(armory) if _enabled("armory") else []
	if is_instance_valid(game.journal_view):
		return _journal(game.journal_view) if _enabled("investigation") else []
	if is_instance_valid(game.title_screen) and game.title_screen.visible and not game.continue_button.disabled:
		if _enabled("store") and not _known("store_open") and (game.shards >= game.POTION_PRICE or game.veil_gems > 0 or _known("replay_store")):
			return ["store_open", game.title_screen.find_child("Store", true, false), "Open Store to browse supplies, gear and appearances."]
		if _enabled("armory") and not _known("armory_open") and (game.shards >= game._cost(0) or _known("replay_armory")):
			return ["armory_open", game.title_screen.find_child("Armory", true, false), "Open Armory to inspect the gear you own."]
	if not game.started or get_tree().paused or game.player.health <= 0 or game.game_finished or game.awakening.active or game.bear_intro.active or not _enabled("investigation"):
		return []
	var investigation = game.investigation
	if not is_instance_valid(investigation) or (game.completed and not _known("replay_investigation")):
		return []
	if not _known("clue_read") and not investigation.nearby().is_empty():
		return ["clue_read", game.interact_button, "Tap Interact to record this physical clue."]
	if not _known("journal_open") and not investigation.state().observed.is_empty():
		return ["journal_open", game.mobile_hud.control("QuestScrollButton"), "Open the Quest Journal to read your observations."]
	return []

func _journal(journal) -> Array:
	if game.investigation.state().observed.is_empty():
		return []
	if journal.section != "Cases":
		if not _known("cases_open"):
			return ["cases_open", journal.find_child("JournalCases", true, false), "Open Cases to compare what you found."]
		var track = journal.find_child("TrackQuest", true, false)
		if not _known("quest_track") and is_instance_valid(track):
			return ["quest_track", track, "Tap Track quest to follow it on the circular minimap."]
	var panel = journal.find_child("OpeningCase", true, false)
	if not is_instance_valid(panel) or panel.case_id != game.investigation.DATA.CASE:
		return []
	if panel.case_resolved():
		if not _known("case_follow") and not game._save_failed:
			return ["case_follow", panel.find_child("FollowCase", true, false), "Follow the ash to return to the island. Use the circular minimap for direction."]
		return []
	if panel.stage == "evidence":
		if not _known("case_link"):
			for card in panel.find_children("Link*", "Button", true, false):
				if panel.scroll.get_global_rect().encloses(card.get_global_rect()):
					return ["case_link", card, "Read the recorded clue and tap its heading to link it."]
			if not panel.find_children("Link*", "Button", true, false).is_empty():
				return ["case_link", panel.scroll, "Scroll the observations. Read a recorded clue, then tap its heading to link it."]
		if not _known("case_review") and not panel.linked.is_empty():
			return ["case_review", panel.find_child("ReviewDeduction", true, false), "Open Deduction to compare the linked observations with a theory."]
	elif not _known("case_theory"):
		for option in panel.find_children("Theory_*", "Button", true, false):
			if panel.scroll.get_global_rect().encloses(option.get_global_rect()):
				return ["case_theory", option, "Choose any theory you want to test. Compare it with the evidence."]
		if not panel.find_children("Theory_*", "Button", true, false).is_empty():
			return ["case_theory", panel.scroll, "Scroll the theories and choose any one you want to test."]
	elif not _known("case_confirmed") and not panel.theory.is_empty():
		return ["case_confirmed", panel.find_child("CheckTheory", true, false), "Confirm your deduction. Read the feedback and try again if needed."]
	return []

func _store(screen) -> Array:
	if not _known("store_category"):
		return ["store_category", screen.category_buttons[1], "Choose a category to browse items."]
	if not _known("store_item") and screen.card_buttons.has(screen.selected):
		return ["store_item", screen.card_buttons[screen.selected], "Tap an item to inspect it. Owned items are already available to equip."]
	if not _known("store_details"):
		return ["store_details", screen.price, "Check the price and ownership. Potions show your carried count and Store limit. Buying is optional.", true]
	if not _known("store_currency"):
		return ["store_currency", screen.header_balances, "Tide Shards buy supplies and gear. Veil Gems buy cosmetic appearances.", true]
	return []

func _armory(screen) -> Array:
	if not _known("armory_category"):
		return ["armory_category", screen.tabs[0], "Select a category to browse weapons, shields, armor or outfits."]
	if not _known("armory_item") and not screen.choices.is_empty():
		return ["armory_item", screen.choices[0], "Tap an item to preview it and check if you own it."]
	if not _known("armory_equip_tip"):
		return ["armory_equip_tip", screen.equip_button, "Equip or unequip owned gear here. Previewing an item does not equip it.", true]
	if not _known("armory_upgrade_tip"):
		return ["armory_upgrade_tip", screen.cost_text if screen.cost_text.is_visible_in_tree() else screen.tabs[0], "Compare current and next stats, then check the Tide Shard cost. Upgrading is optional.", true]
	return []

func _place() -> void:
	var bounds := get_viewport().get_visible_rect()
	if OS.has_feature("android"):
		bounds = SAFE.logical_rect(Rect2(DisplayServer.get_display_safe_area()), get_viewport().get_screen_transform(), bounds)
	var target := _target.get_global_rect()
	var width := minf(348, bounds.size.x * .43)
	var height := _measured_height(width)
	_panel.size = Vector2(width, height)
	var x := clampf(target.get_center().x - width / 2, bounds.position.x + 10, bounds.end.x - width - 10)
	var y := target.position.y - height - 17 if target.position.y - bounds.position.y > height + 27 else target.end.y + 17
	if gameplay_active:
		_place_gameplay(bounds, Vector2(width, height))
		return
	if is_instance_valid(game.journal_view) and game.journal_view.is_visible_in_tree():
		x = bounds.get_center().x - width / 2
		y = bounds.end.y - height - 9
	_panel.position = Vector2(x, clampf(y, bounds.position.y + 10, bounds.end.y - height - 10))

func _measured_height(width: float) -> float:
	if not _heights.has(width):
		var lines := TextParagraph.new()
		lines.width = width - 20
		lines.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		lines.add_string(_message.text, CORE.BODY_FONT, 21)
		_heights[width] = maxf(50, ceilf(lines.get_size().y) + 20) + (52 if _acknowledge.visible else 0)
	return _heights[width]

func _place_gameplay(bounds: Rect2, extent: Vector2) -> void:
	var blocked: Array[Rect2] = [game.mobile_hud.chrome.quest_panel_rect()]
	for id in game.mobile_hud.MOVABLE:
		var control: Control = game.mobile_hud.control(id)
		if is_instance_valid(control) and control.is_visible_in_tree():
			blocked.append(control.get_global_rect().grow(8))
	for y in [.74, .60, .47]:
		for x in [.50, .35, .65]:
			var point := bounds.position + bounds.size * Vector2(x, y) - extent * .5
			var candidate := Rect2(point, extent)
			if bounds.grow(-10).encloses(candidate) and not blocked.any(func(region: Rect2): return region.intersects(candidate)):
				_panel.position = point
				return
	_panel.hide()

func _draw() -> void:
	if not step.is_empty() and is_instance_valid(_target) and _target.is_visible_in_tree():
		POINTER.draw(self, _target.get_global_rect(), get_viewport_rect())

