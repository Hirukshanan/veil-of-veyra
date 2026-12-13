extends VBoxContainer

const DATA := preload("res://scripts/chapter_investigation.gd")
const TOUCH_SCROLL := preload("res://scripts/mobile_settings.gd").TouchScroll
const BRONZE := Color("906c42")
const TREASURE := preload("res://scripts/chapter_treasure.gd")
const WESTERN_RISE := preload("res://scripts/western_rise_puzzle.gd")
const SUPPLY_ROUTE := preload("res://assets/ui/western_rise_sketch.svg")

var journal
var investigation
var case_id := DATA.CASE
var linked: Array[String] = []
var theory := ""
var stage := "evidence"
var hints_shown := 0
var hint: Label
var feedback: Label
var counter: Label
var scroll: ScrollContainer
var _content: VBoxContainer
var _actions: HBoxContainer
var _tabs: Dictionary = {}
var _practice: Dictionary = {}
var _case_ids: Array[String] = [DATA.CASE]

func _ready() -> void:
	add_theme_constant_override("separation", 7)
	var heading := HBoxContainer.new()
	add_child(heading)
	if DATA.active(investigation.state(), DATA.CAMP):
		_case_ids.append(DATA.EVACUATION)
	if case_id not in _case_ids:
		case_id = DATA.CASE
	if _case_ids.size() > 1:
		var picker := OptionButton.new()
		picker.name = "CasePicker"
		picker.custom_minimum_size.y = 48
		picker.size_flags_horizontal = SIZE_EXPAND_FILL
		picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		picker.fit_to_longest_item = false
		journal.style_button(picker)
		for id in _case_ids:
			picker.add_item(DATA.QUESTS[DATA.CASES[id].quest].title)
		picker.select(_case_ids.find(case_id))
		picker.get_popup().add_theme_constant_override("v_separation", 18)
		picker.item_selected.connect(_choose_case)
		heading.add_child(picker)
	else:
		var title: Label = journal.label(heading, DATA.QUESTS[DATA.CASES[case_id].quest].title, 23, true)
		title.size_flags_horizontal = SIZE_EXPAND_FILL
	counter = journal.label(heading, "", 17)
	counter.autowrap_mode = TextServer.AUTOWRAP_OFF
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 9)
	add_child(tabs)
	for entry in [["evidence", "Observations"], ["deduction", "Deduction"]]:
		var tab: Button = journal.button(tabs, entry[1], set_stage.bind(entry[0]))
		tab.name = "Stage_" + entry[0]
		tab.toggle_mode = true
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		_tabs[entry[0]] = tab
	scroll = TOUCH_SCROLL.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(scroll)
	_content = VBoxContainer.new()
	_content.mouse_filter = MOUSE_FILTER_IGNORE
	_content.size_flags_horizontal = SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 9)
	scroll.add_child(_content)
	_actions = HBoxContainer.new()
	_actions.add_theme_constant_override("separation", 8)
	add_child(_actions)
	_start_case()

func _record() -> Dictionary:
	return _practice if not _practice.is_empty() else investigation.state()

func case_resolved() -> bool:
	return _record().supported.has(case_id)

func _start_case() -> void:
	_practice = {}
	var guide = journal.game.get("feature_guide")
	if case_id == DATA.CASE and is_instance_valid(guide) and guide.replaying("investigation") and investigation.state().supported.has(case_id):
		_practice = investigation.state().duplicate(true)
		_practice.supported.erase(case_id)
		_practice.completed.erase(DATA.CASES[case_id].quest)
	set_stage("deduction" if case_resolved() else "evidence", false)

func _choose_case(index: int) -> void:
	case_id = _case_ids[index]
	journal.case_id = case_id
	linked.clear()
	theory = ""
	hints_shown = 0
	_start_case()

func set_stage(value: String, report := true) -> void:
	stage = value
	for host in [_content, _actions]:
		for child in host.get_children():
			host.remove_child(child)
			child.queue_free()
	scroll.scroll_vertical = 0
	for key in _tabs:
		_tabs[key].set_pressed_no_signal(key == stage)
	var record := _record()
	var case_data: Dictionary = DATA.CASES[case_id]
	_update_counter()
	if stage == "evidence":
		_show_observations(record, case_data)
	else:
		_show_deduction(record, case_data)
	if report and stage == "deduction":
		_event("review")

func _show_observations(record: Dictionary, case_data: Dictionary) -> void:
	var evidence: Array = case_data.evidence.duplicate()
	for id in DATA.QUESTS[case_data.quest].requires:
		for clue in DATA.QUESTS[id].evidence:
			if clue not in evidence:
				evidence.push_front(clue)
	var can_link: bool = DATA.active(record, case_data.quest) and not record.supported.has(case_id)
	for id in evidence:
		if not investigation.observed(id):
			var missing := _card(false)
			journal.label(missing, "UNDISCOVERED", 15, true)
			journal.label(missing, "Look for another physical clue.", 19)
			continue
		var clue: Dictionary = DATA.EVIDENCE[id]
		var card := _card(id in linked)
		if can_link and id in case_data.evidence:
			var choice: Button = journal.button(card, _link_title(id), func(): pass)
			choice.name = "Link" + id
			choice.toggle_mode = true
			choice.set_pressed_no_signal(id in linked)
			choice.toggled.connect(_set_link.bind(id, choice, card.get_parent()))
		else:
			journal.label(card, clue.name + " · Observed", 17, true)
		journal.label(card, clue.text, 20)
	var cache = journal.game.warden_cache
	if is_instance_valid(cache) and cache.stage() == TREASURE.Stage.INDEX_READ:
		var archive := _card(false)
		archive.name = "OutpostIndex"
		journal.label(archive, "WATERFALL MOUNTAIN · OUTPOST INDEX", 17, true)
		journal.label(archive, TREASURE.INDEX_TEXT, 20)
	_show_western_rise_records()
	journal.button(_actions, "Review deduction", set_stage.bind("deduction")).name = "ReviewDeduction"

func _show_western_rise_records() -> void:
	var puzzle = journal.game.western_rise
	if not is_instance_valid(puzzle):
		return
	var discoveries: Dictionary = puzzle.state()
	if case_id != DATA.EVACUATION and discoveries.has(WESTERN_RISE.DISPATCH_ID):
		var dispatch := _card(false)
		dispatch.name = "WardenDispatch"
		journal.label(dispatch, "WOODLAND TRAIL · WARDEN DISPATCH", 17, true)
		journal.label(dispatch, WESTERN_RISE.DISPATCH_TEXT, 20)
	if discoveries.has(WESTERN_RISE.SKETCH_ID):
		var sketch := _card(false)
		sketch.name = "SupplyRouteSketch"
		journal.label(sketch, "WESTERN RISE · SUPPLY-ROUTE SKETCH", 17, true)
		journal.label(sketch, WESTERN_RISE.SKETCH_TEXT, 20)
		var drawing := TextureRect.new()
		drawing.name = "RouteDrawing"
		drawing.texture = SUPPLY_ROUTE
		drawing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		drawing.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		drawing.custom_minimum_size.y = 160
		drawing.mouse_filter = MOUSE_FILTER_IGNORE
		sketch.add_child(drawing)
		journal.label(sketch, "Follow the dashed route northeast from the paired cuts, then rejoin the woodland trail.", 17)

func _show_deduction(record: Dictionary, case_data: Dictionary) -> void:
	var card := _card(record.supported.has(case_id))
	if record.supported.has(case_id):
		journal.label(card, "CASE RESOLVED", 17, true)
		journal.label(card, case_data.summary, 22)
		var xp_id: String = DATA.QUESTS[case_data.quest].reward
		var reward_line := "Practice complete · Recorded XP stays the same" if not _practice.is_empty() else "+%d XP · Recorded" % journal.PROGRESSION.XP[xp_id]
		feedback = journal.label(card, "Conclusion and XP pending save." if game_save_pending() else reward_line, 20)
		journal.label(card, "NEXT OBJECTIVE", 15, true)
		journal.label(card, case_data.next, 20)
		if game_save_pending():
			_retry_button()
		else:
			journal.button(_actions, case_data.follow, _follow).name = "FollowCase"
		return
	journal.label(card, "UNRESOLVED", 15, true)
	journal.label(card, case_data.question, 22)
	if DATA.active(record, case_data.quest):
		var group := ButtonGroup.new()
		for id: String in case_data.theories:
			var choice: Button = journal.button(card, case_data.theories[id].title, _select_theory.bind(id))
			choice.name = "Theory_" + id
			choice.toggle_mode = true
			choice.button_group = group
			choice.set_pressed_no_signal(theory == id)
		feedback = journal.label(card, "", 20)
		feedback.hide()
		var confirm: Button = journal.button(_actions, "Confirm Deduction", _submit, true)
		confirm.name = "CheckTheory"
	else:
		journal.label(card, case_data.locked, 20)
	hint = journal.label(card, "", 20)
	hint.hide()
	var button: Button = journal.button(_actions, "Reveal a hint", _hint)
	button.name = "RevealHint"
	if game_save_pending():
		_retry_button()

func _card(selected: bool) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _card_style(selected))
	_content.add_child(panel)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	return column

func _card_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("a5763f45") if selected else Color("ffedc842")
	style.border_color = Color("725027") if selected else BRONZE
	style.set_border_width_all(1)
	style.border_width_left = 4 if selected else 1
	style.set_corner_radius_all(4)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 9.0)
	return style

func _select_theory(id: String) -> void:
	theory = id
	_event("theory")

func _set_link(value: bool, id: String, button: Button, card: PanelContainer) -> void:
	if value and id not in linked:
		linked.append(id)
		_event("link")
	elif not value:
		linked.erase(id)
	button.text = _link_title(id)
	card.add_theme_stylebox_override("panel", _card_style(value))
	_update_counter()

func _link_title(id: String) -> String:
	return DATA.EVIDENCE[id].name + (" · Linked" if id in linked else " · Tap to link")

func _update_counter() -> void:
	var case_data: Dictionary = DATA.CASES[case_id]
	var count: int = investigation.observation_count(case_id)
	counter.text = "Case clues %d / %d       Linked %d / %d" % [count, case_data.evidence.size(), linked.size(), case_data.evidence.size()]

func _submit() -> void:
	if not _practice.is_empty():
		var result := DATA.compare(_practice, case_id, theory, linked)
		if result.is_empty():
			_event("confirmed")
			set_stage("deduction", false)
		else:
			_show_feedback(result)
		return
	var message: String = investigation.compare(theory, linked, case_id)
	if investigation.state().supported.has(case_id):
		if not game_save_pending():
			_event("confirmed")
		journal.render()
		return
	_show_feedback(message)

func _show_feedback(message: String) -> void:
	feedback.text = message
	feedback.show()
	scroll.set_deferred("scroll_vertical", int(scroll.get_v_scroll_bar().max_value))

func _hint() -> void:
	var case_data: Dictionary = DATA.CASES[case_id]
	var hints: Array = case_data.hints
	var known: int = investigation.observation_count(case_id)
	var limit: int = hints.size() if known == case_data.evidence.size() else maxi(1, hints.size() - 1)
	hints_shown = mini(hints_shown + 1, limit)
	hint.text = "Hint %d · %s" % [hints_shown, hints[hints_shown - 1]]
	hint.show()
	scroll.set_deferred("scroll_vertical", int(scroll.get_v_scroll_bar().max_value))

func game_save_pending() -> bool:
	return journal.game._save_failed

func _follow() -> void:
	_event("follow")
	journal.game.set_tracked_quest("main")
	journal.game._close_journal_animated()

func _event(action: String) -> void:
	if case_id == DATA.CASE and journal.game.has_method("guide_event"):
		journal.game.guide_event("case_" + action)

func _retry_button() -> void:
	journal.button(_actions, "Retry save", func():
		if investigation.save_changes() and investigation.state().supported.has(case_id):
			_event("confirmed")
		journal.render()
	)

