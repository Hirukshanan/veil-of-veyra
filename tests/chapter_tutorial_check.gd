extends SceneTree
const SAVE := preload("res://scripts/campaign_store.gd")
const GUIDE := preload("res://scripts/chapter_tutorial.gd")

var game
var guide

func _initialize():
	call_deferred("run")

func run():
	assert(OS.get_environment("VEYRA_TEST") == "1")
	root.size = Vector2i(1280,720)
	await open_chapter()
	assert(not is_instance_valid(game.tutorial_state()))
	game.new_game_button.pressed.emit()
	await scene_changed
	game = current_scene
	while not is_instance_valid(game.tutorial_state()):
		await process_frame
	guide = game.tutorial_state()
	assert(game.started and guide.enabled())
	await frames(5)
	assert(guide._copy.text == "Drag the joystick to move")
	assert(guide.current == "move" and guide.visible, "Initial %s visible=%s rect=%s paused=%s" % [guide.current,guide.visible,guide._panel.get_global_rect(),paused])
	var joystick: Control = game.mobile_hud.control("MovementJoystick")
	var stick := joystick.get_global_rect().get_center()
	var before: Vector3 = game.player.global_position
	touch(0,stick,true)
	drag(0,stick,stick + Vector2(0,-55))
	await frames(28)
	touch(0,stick + Vector2(0,-55),false)
	assert(game.player.global_position.distance_to(before) > .25 and bits().get("move",false))
	var yaw: float = game.player._camera_pivot.rotation.y
	var look := Vector2(860,270)
	touch(1,look,true)
	drag(1,look,look+Vector2(99,0))
	touch(1,look+Vector2(99,0),false)
	await frames(4)
	assert(bits().get("look",false) and game.player._camera_pivot.rotation.y != yaw)
	look = Vector2(830,240)
	var far := look+Vector2(135,0)
	touch(1,look,true)
	touch(2,far,true)
	drag(2,far,far+Vector2(100,0))
	touch(2,far+Vector2(100,0),false)
	touch(1,look,false)
	await frames(6)
	assert(bits().get("zoom",false))
	touch(0,stick,true)
	var up := stick - Vector2(0,joystick.size.y*.74)
	drag(0,stick,up)
	await frames(52)
	touch(0,up,false)
	await frames(2)
	assert(bits().get("sprint",false) and bits().get("auto",false))
	game._pause_game()
	assert(paused and not guide.visible and guide._timer.is_stopped())
	game._resume()
	assert(not paused and not guide._timer.is_stopped())
	relocate(game.seal_fragments.get_node("Scenery").global_position)
	await frames(8)
	assert(game.interact_button.visible)
	show_next("interact")
	game._interact_world()
	assert(game.guardians.revealed() and bits().get("interact",false))
	relocate(game.opening._camp)
	await frames(8)
	game._interact_world()
	assert(game.opening.has_beat(game.opening.CAMP))
	assert(game._save_progress())
	await open_chapter()
	game.continue_button.pressed.emit()
	await frames(6)
	guide = game.tutorial_state()
	assert(bits().get("move",false) and not bits().get("heavy",false) and guide.current != "move")
	var wolf: Node3D = game.get_node("CampDemon4")
	wolf.set_physics_process(false)
	relocate(wolf.global_position+Vector3.BACK*2.3)
	await frames(4)
	game.player._camera_pivot.rotation.y=0
	game.player.rotation.y=0
	look = Vector2(860,230)
	stick = game.mobile_hud.control("MovementJoystick").get_global_rect().get_center()
	show_next("attack")
	touch(0,stick,true)
	drag(0,stick,stick+Vector2(1,-20))
	var btn: Control = game.mobile_hud.control("AttackButton")
	await tap(btn, 3)
	touch(0,stick+Vector2(1,-20),false)
	assert(bits().get("attack",false))
	await frames(26)
	var stamina: float = game.player.stamina
	await tap(btn, 15)
	assert(bits().get("heavy",false) and game.player.stamina<stamina)
	await frames(43)
	game.player.start_guard()
	assert(bits().get("guard",false))
	game.player.dodge()
	assert(bits().get("dodge",false))
	await frames(31)
	game.player.spirit = game.player.SPIRIT_MAX
	show_next("burst")
	game.player.spirit_burst()
	await frames(4)
	assert(bits().get("burst",false))
	game._show_journal()
	assert(bits().get("journal",false) and paused and not guide.visible)
	game._resume()
	game._award_shards(8)
	game._award_veil_gems(2)
	show_next("gems")
	for view_size in [Vector2i(1280,720),Vector2i(1600,738),Vector2i(960,540)]:
		root.size = view_size
		game.mobile_hud.profile = {"preset":"Left-Handed","controls":{"AttackButton":{"x":.48,"y":.77,"scale":1.0}}}
		game.mobile_hud.refresh()
		await frames(6)
		guide._place()
		assert(guide.visible)
		var panel: Rect2 = guide._panel.get_global_rect()
		assert(root.get_visible_rect().encloses(panel))
		for id in game.mobile_hud.MOVABLE:
			var control: Control = game.mobile_hud.control(id)
			if is_instance_valid(control) and control.is_visible_in_tree():
				assert(not panel.intersects(control.get_global_rect()))
	game.player.take_damage(9999)
	await frames(5)
	assert(paused and not guide.visible)
	game._reload()
	await scene_changed
	game = current_scene
	while not is_instance_valid(game.tutorial_state()):
		await process_frame
	guide = game.tutorial_state()
	assert(bits().get("move",false) and bits().get("attack",false))
	assert(guide.skip())
	assert(not guide.visible and guide._timer.is_stopped())
	await open_chapter()
	assert(is_instance_valid(game.tutorial_state()) and not game.tutorial_state().enabled())
	game.continue_button.pressed.emit()
	await frames(8)
	assert(not game.tutorial_state().visible)
	var legacy := SAVE.DEFAULTS.duplicate()
	legacy.world_data = SAVE.fresh_world()
	assert(SAVE.save_progress(legacy) == OK)
	await open_chapter()
	game.continue_button.pressed.emit()
	await frames(8)
	assert(not is_instance_valid(game.tutorial_state()) and game.started)
	await preload("res://tests/fixture_teardown.gd").free_scene_and_drain_audio(self, game)
	print("PASS Chapter I tutorial: real multi-touch, movement, combat, pause, successful interaction, layouts, reload, death, skip and older saves")
	quit()

func bits() -> Dictionary:
	return game.world_data[GUIDE.SAVE_KEY]

func open_chapter() -> void:
	var error := change_scene_to_file("res://scenes/chapter_one.tscn")
	assert(error == OK)
	await scene_changed
	game = current_scene
	while not is_instance_valid(game.title_screen):
		await process_frame
	await frames(5)

func relocate(point: Vector3) -> void:
	game.player.global_position = point + Vector3.UP * .12
	game.player.velocity = Vector3.ZERO
	game.player.reset_physics_interpolation()
	game.player._camera_pivot.global_position = game.player.global_position + Vector3.UP*1.2

func show_next(id: String) -> void:
	guide._show_hint(id, Time.get_ticks_msec())
	guide._place()

func frames(count: int) -> void:
	for i in count:
		await process_frame

func sim(event: InputEvent) -> void:
	root.push_input(event, true)

func tap(control: Control, count: int) -> void:
	var point := control.get_global_rect().get_center()
	touch(3,point,true)
	await frames(count)
	touch(3,point,false)
	await frames(6)

func touch(index: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	sim(event)

func drag(index: int, from: Vector2, to: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = to
	event.relative = to-from
	sim(event)

