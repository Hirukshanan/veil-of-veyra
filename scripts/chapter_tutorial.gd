extends Control

const SAVE_KEY := "chapter_one_tutorial"
const TITLE_FONT := preload("res://assets/ui/fonts/Cinzel.ttf")
const BODY_FONT := preload("res://assets/ui/fonts/CrimsonText-Regular.ttf")
const SAFE_AREA := preload("res://scripts/safe_area.gd")
const INK := Color("f4e9d7")
const GOLD := Color("ceb381")
const HINTS := {
	"move": ["THE SHORE", "Drag the joystick to move", "MovementJoystick"],
	"look": ["LOOK AROUND", "Drag on open ground to turn the camera.", ""],
	"zoom": ["FIND YOUR VIEW", "Pinch inward to pull back. Spread two fingers to move closer.", ""],
	"sprint": ["COVER GROUND", "Hold the stick beyond its upper rim to sprint.", "MovementJoystick"],
	"auto": ["KEEP RUNNING", "Hold farther up until AUTO appears. Release to run, then tap the stick to stop.", "MovementJoystick"],
	"interact": ["EXAMINE THE ISLAND", "Tap Interact when it appears to inspect or collect what is nearby.", "InteractButton"],
	"collect": ["GATHER SUPPLIES", "Use Interact close to a glowing plant to collect it.", "InteractButton"],
	"journal": ["YOUR JOURNEY", "Open the Quest Journal to read objectives and choose which one to track.", "QuestScrollButton"],
	"track": ["TRACK A QUEST", "Choose Track in the Journal. The circular minimap shows its direction.", "QuestScrollButton"],
	"attack": ["DRAW YOUR BLADE", "Tap the sword to strike when the wolf closes.", "AttackButton"],
	"heavy": ["BREAK ITS GUARD", "Hold the sword to wind up a heavy strike. Leave room to finish it.", "AttackButton"],
	"guard": ["STAND YOUR GROUND", "Hold Guard to soften a hit. Release it to recover stamina.", "GuardButton"],
	"dodge": ["EVADE THE STRIKE", "Aim with the stick and tap Dodge to roll clear.", "DodgeButton"],
	"stamina": ["PACE YOURSELF", "Heavy strikes, sprinting and Guard use stamina. Ease off to recover.", ""],
	"combo": ["CHAIN YOUR STRIKES", "Tap the sword again after each swing to chain a three-hit combo.", "AttackButton"],
	"warning": ["READ THE WARNING", "When the wolf crouches for a lunge, roll sideways or raise your guard.", "DodgeButton"],
	"spirit": ["GATHER SPIRIT", "Landed strikes build Spirit. Save the burst for a good opening.", "SpiritBurstButton"],
	"burst": ["UNLEASH SPIRIT", "Your Spirit is full. Tap Spirit Burst when enemies are within reach.", "SpiritBurstButton"],
	"heal": ["RECOVER YOUR STRENGTH", "When hurt, tap the potion to heal. Keep it for when you need it.", "HealButton"],
	"fragments": ["THE BROKEN SEAL", "The guardians hold seal fragments. Check the Journal to follow one at a time.", "QuestScrollButton"],
	"shrine": ["THE TIDEWARDEN SHRINE", "Use Interact at a seal socket once you have its matching fragment.", "InteractButton"],
	"shards": ["TIDE SHARDS", "Take Tide Shards to the Store for supplies, or use them for upgrades in the Armory.", ""],
	"gems": ["VEIL GEMS", "Veil Gems buy cosmetic outfits. Preview and apply them in Armory → Outfit.", ""],
	"armory": ["MAKE IT YOURS", "In the Armory, equip the gear you own or spend Shards to upgrade it.", ""],
}
const FIELD_GUIDE := "Drag the stick to move. Hold past the upper rim to sprint, or farther until AUTO. Drag open space to look. Pinch inward to pull back.\n\nTap the sword to strike and time taps to chain hits. Hold the sword for a stamina-costing heavy strike. Use Guard or Dodge when an enemy winds up. Land hits to build Spirit and use Spirit Burst when full. Use a potion when hurt.\n\nInteract when a prompt appears. Track objectives in the Journal and follow them on the circular minimap. Match each fragment to its shrine socket.\n\nTide Shards buy supplies and gear upgrades. Veil Gems buy cosmetic outfits. Equip gear, upgrade it, and apply outfits in the Armory."
const OPENING := ["move", "look", "zoom", "sprint", "auto"]
const COMBAT := ["attack", "dodge", "guard", "heavy", "combo"]

var game
var current := ""
var _offered := {}
var _until := 0
var _next_hint := 0
var _warning_until := 0
var _gap_started := 0
var _look_distance := 0.0
var _panel: Panel
var _heading: Label
var _copy: Label
var _height_cache := {}
var _target := Rect2()
var _fade: Tween
var _timer: Timer

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101314ef")
	style.border_color = Color("957952")
	style.set_border_width_all(1)
	style.border_width_left = 3
	style.set_corner_radius_all(5)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 5
	style.content_margin_bottom = 6
	_panel = Panel.new()
	_panel.mouse_filter = MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	var stack := VBoxContainer.new()
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 1)
	_panel.add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.offset_left = 13
	stack.offset_right = -13
	stack.offset_top = 5
	stack.offset_bottom = -6
	_heading = _line(stack, TITLE_FONT, 15, GOLD)
	_copy = _line(stack, BODY_FONT, 21, INK)
	_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_timer = Timer.new()
	_timer.wait_time = .25
	_timer.timeout.connect(_tick)
	add_child(_timer)
	var viewport := get_viewport()
	viewport.size_changed.connect(_place)
	hide()

func _line(stack: VBoxContainer, font: Font, pixels: int, color: Color) -> Label:
	var line := Label.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_font_override("font", font)
	line.add_theme_font_size_override("font_size", pixels)
	line.add_theme_color_override("font_color", color)
	stack.add_child(line)
	return line

func enabled() -> bool:
	var value: Variant = game.world_data.get(SAVE_KEY)
	return value is Dictionary and value.get("skipped", false) == false

func resume() -> void:
	if not enabled() or game.completed:
		return
	if _gap_started > 0:
		var paused_for := Time.get_ticks_msec() - _gap_started
		_next_hint += paused_for
		_gap_started = 0
	_timer.start()
	refresh()

func suspend() -> void:
	if not _timer.is_stopped():
		_gap_started = Time.get_ticks_msec()
	_timer.stop()
	hide()

func skip() -> bool:
	if not enabled():
		return true
	var old: Dictionary = game.world_data[SAVE_KEY].duplicate()
	game.world_data[SAVE_KEY]["skipped"] = true
	if not game._save_progress(game.started):
		game.world_data[SAVE_KEY] = old
		return false
	suspend()
	return true

func note(action: String) -> void:
	if not enabled() or not HINTS.has(action):
		return
	var saved: Dictionary = game.world_data[SAVE_KEY]
	if action in ["dodge", "guard"] and Time.get_ticks_msec() < _warning_until:
		saved["warning"] = true
	saved[action] = true
	if action == current or (current == "warning" and saved.has("warning")):
		_next_hint = Time.get_ticks_msec() + 450
		_clear()

func camera_turned(amount: float) -> void:
	_look_distance += amount
	if _look_distance >= 28:
		note("look")

func _tick() -> void:
	_until -= 250
	refresh()

func refresh() -> void:
	if not enabled() or game.completed:
		suspend()
		return
	if not game.started or get_tree().paused or game.player.health <= 0 or game.game_finished or game.awakening.active or game.bear_intro.active:
		hide()
		return
	var now := Time.get_ticks_msec()
	var wolf: Node3D = game.get_node_or_null("CampDemon4")
	var wolf_near: bool = is_instance_valid(wolf) and wolf.get("health") > 0 and wolf.global_position.distance_squared_to(game.player.global_position) < 90.0
	if wolf_near and wolf.get("_windup") > 0.0:
		_warning_until = now + 1400

	var candidates: Array[String] = []
	if wolf_near:
		if wolf.get("_windup") > 0.0:
			candidates.append("warning")
		candidates.append_array(COMBAT)
		if game.player.stamina < 62:
			candidates.append("stamina")
	if game.player.spirit > 0:
		candidates.append("spirit")
	if game.player.spirit >= game.player.SPIRIT_MAX:
		candidates.push_front("burst")
	if game.player.health < game.player.max_health * .6 and game.potions > 0:
		candidates.push_front("heal")
	if game.interact_button.is_visible_in_tree() and not game.interact_button.disabled:
		if game.tidewarden.use_index() >= 0:
			candidates.push_front("shrine")
		elif game.herbs.nearest(game.player.global_position) != null:
			candidates.push_front("collect")
		else:
			candidates.push_front("interact")
	if game.guardians.revealed():
		candidates.append_array(["fragments", "journal", "track"])
	elif not wolf_near:
		candidates.append_array(OPENING)
	if game.shards > 0:
		candidates.append_array(["shards","armory"])
	if game.veil_gems > 0:
		candidates.append("gems")
	if not current.is_empty() and (_until <= 0 or current not in candidates):
		if _until <= 0 and visible and current in ["stamina", "spirit", "fragments", "shards", "gems"]:
			game.world_data[SAVE_KEY][current] = true
		_clear()
		_next_hint = now + 750
	if current.is_empty() and now >= _next_hint:
		var saved: Dictionary = game.world_data[SAVE_KEY]
		for id in candidates:
			if not saved.get(id, false) and not _offered.has(id):
				_show_hint(id, now)
				break
	if not current.is_empty():
		_place()

func _show_hint(id: String, _now: int) -> void:
	current = id
	_offered[id] = true
	_until = 7200
	_heading.text = HINTS[id][0]
	_copy.text = HINTS[id][1]
	# Short camera and movement cues remain useful on the desktop review build.
	if not OS.has_feature("mobile"):
		if id == "move": _copy.text = "Use WASD or drag the stick. Follow the ash inland."
		if id == "look": _copy.text = "Right-drag or drag with a finger on open ground to turn the camera."
	_height_cache.clear()
	if is_instance_valid(_fade):
		_fade.kill()
	modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, .18)

func _clear() -> void:
	current = ""
	if is_instance_valid(_fade):
		_fade.kill()
	if visible and not get_tree().paused:
		_fade = create_tween()
		_fade.tween_property(self, "modulate:a", 0.0, .12)
		_fade.tween_callback(hide)
	else:
		hide()

func _place() -> void:
	if not is_node_ready() or current.is_empty() or get_tree().paused:
		return
	var chrome: Control = game.mobile_hud.chrome
	var viewport := get_viewport()
	var bounds := viewport.get_visible_rect()
	var safe := bounds
	if OS.has_feature("android") or OS.has_feature("ios"):
		safe = SAFE_AREA.logical_rect(Rect2(DisplayServer.get_display_safe_area()), viewport.get_screen_transform(), bounds)
	var blocked: Array[Rect2] = []
	var origin := chrome.get_global_rect().position
	var scale_factor: float = game.mobile_hud.ui_factor(chrome.size)
	blocked.append(Rect2(origin, Vector2(chrome.size.x, 105 * scale_factor)).grow(5))
	blocked.append(chrome.quest_panel_rect())
	blocked.append(Rect2(origin + Vector2(chrome.size.x - 170 * scale_factor, 0),Vector2(170, 170) * scale_factor))
	blocked.append(Rect2(origin + Vector2(chrome.size.x * .5 - 110 * scale_factor, chrome.size.y - 83 * scale_factor),Vector2(220,83) * scale_factor))
	for id in game.mobile_hud.MOVABLE + ["QuestScrollButton", "CampButton", "PauseButton"]:
		var control: Control = game.mobile_hud.control(id)
		if is_instance_valid(control) and control.is_visible_in_tree():
			blocked.append(control.get_global_rect().grow(8))
	if game.boss_health_bar.visible:
		blocked.append(game.boss_health_bar.get_global_rect().grow(6))
	var anchor: Control = game.mobile_hud.control(HINTS[current][2]) if HINTS[current][2] != "" else null
	_target = anchor.get_global_rect() if is_instance_valid(anchor) and anchor.is_visible_in_tree() else Rect2()
	for width in [minf(388, safe.size.x * .5), minf(292, safe.size.x * .44)]:
		var height := _measure_height(width)
		for y in [.78, .68, .57, .46, .34, .23]:
			for x in [.5, .34, .66]:
				var point := safe.position + safe.size * Vector2(x,y) - Vector2(width,height) * .5
				var rect := Rect2(point, Vector2(width,height))
				if safe.grow(-8).encloses(rect) and not _overlaps(rect, blocked):
					_panel.position = point - global_position
					_panel.size = rect.size
					show()
					queue_redraw()
					return
	hide()

func _measure_height(width: float) -> float:
	if not _height_cache.has(width):
		var text := TextParagraph.new()
		text.width = width - 26
		text.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		text.add_string(_copy.text, BODY_FONT, 21)
		_height_cache[width] = maxf(70.0, ceilf(text.get_size().y) + 38)
	return _height_cache[width]

func _overlaps(rect: Rect2, blocked: Array[Rect2]) -> bool:
	for block in blocked:
		if rect.intersects(block):
			return true
	return false

func _draw() -> void:
	if _target.has_area():
		var center := _target.get_center() - global_position
		draw_arc(center, _target.size.x * .5 + 3, 0, TAU, 40, Color("d9b97caa"), 2, true)

