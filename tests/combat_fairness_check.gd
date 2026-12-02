extends SceneTree

class Target extends StaticBody3D:
	var health := 100
	func take_damage(amount: int) -> void:
		health -= amount

const CHAPTER := "res://scenes/chapter_one.tscn"
var game
var hero

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	Engine.physics_ticks_per_second = 60
	assert(change_scene_to_file(CHAPTER) == OK)
	await scene_changed
	game = current_scene
	while not is_instance_valid(game.title_screen):
		await process_frame
	game._resume()
	hero = game.player
	hero.set_physics_process(false)
	for enemy in get_nodes_in_group("combat_enemies"):
		enemy.set_physics_process(false)
	var floor: Vector3 = game.landscape.safe_point(Vector3(0, 0, 27))
	hero.global_position = floor + Vector3.UP * .04
	hero.rotation = Vector3.ZERO
	var target := Target.new()
	target.collision_layer = 2
	game.add_child(target)
	target.global_position = hero.global_position + Vector3.FORWARD * 1.68
	shape(target, Vector3(.48, 1.6, .48))
	var hurtbox := Area3D.new()
	hurtbox.collision_layer = 2
	hurtbox.monitoring = false
	hurtbox.add_to_group("weapon_hurtboxes")
	target.add_child(hurtbox)
	shape(hurtbox, Vector3(.53, 1.65, .53))
	var wall := StaticBody3D.new()
	wall.collision_layer = 4
	game.add_child(wall)
	shape(wall, Vector3(2, 2, .10))
	var metrics := {}
	for blocked in [false, true]:
		wall.global_position = hero.global_position + Vector3(0, 0, -.88 if blocked else 7)
		await ticks(3)
		for method: String in ["attack", "heavy_attack", "_perform_spirit_burst"]:
			reset_hero()
			target.health = 100
			hero.call(method)
			var contact := 0
			for i in 46:
				await physics_frame
				if contact == 0 and target.health < 100:
					contact = i + 1
			metrics[method + ("_behind_wall" if blocked else "_clear")] = [100 - target.health, contact]
	reset_hero()
	hero.start_guard()
	hero._dodge_cooldown = .35
	hero.dodge()
	metrics["guard_after_rejected_dodge"] = hero.guarding
	reset_hero()
	hero.dodge()
	hero.attack()
	metrics["attacked_during_roll"] = hero.combo_step > 0
	reset_hero()
	hero._hit_time = .12
	hero.spirit = hero.SPIRIT_MAX
	hero.spirit_burst()
	metrics["burst_queued_during_hurt"] = hero._burst_requested
	for path in ["CampDemon4", "CampDemon2"]:
		var wolf = game.get_node(path)
		wolf._windup = .22
		hero._deal_weapon_hit(wolf, 1, false)
		metrics[path + "_committed_light"] = wolf._windup > .0
		wolf._windup = .22
		hero._deal_weapon_hit(wolf, 4, true)
		metrics[path + "_committed_heavy"] = wolf._windup > .0
	print("COMBAT_METRICS ", JSON.stringify(metrics))
	if not OS.get_cmdline_user_args().has("baseline"):
		assert(metrics.attack_clear[0] == 1 and metrics.heavy_attack_clear[0] == 4 and metrics._perform_spirit_burst_clear[0] == 3)
		for method: String in ["attack", "heavy_attack", "_perform_spirit_burst"]:
			assert(metrics[method + "_behind_wall"][0] == 0)
		assert(metrics.guard_after_rejected_dodge and not metrics.attacked_during_roll and not metrics.burst_queued_during_hurt)
		assert(metrics.CampDemon2_committed_light and not metrics.CampDemon4_committed_light)
		assert(not metrics.CampDemon2_committed_heavy and not metrics.CampDemon4_committed_heavy)
		print("PASS: Chapter I contact deduplication, wall blocking, rejected action isolation")
	await preload("res://tests/fixture_teardown.gd").free_scene_and_drain_audio(self, game)
	quit()

func shape(parent: CollisionObject3D, size: Vector3) -> void:
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	collision.position.y = size.y * .5
	parent.add_child(collision)

func reset_hero() -> void:
	hero.cancel_swing()
	hero.end_guard()
	hero._attack_cooldown = 0.0
	hero._dodge_cooldown = 0.0
	hero._dodge_time = 0.0
	hero._hit_time = 0.0
	hero._invulnerability_time = 0.0
	hero._burst_requested = false
	hero.attack_damage = 1
	hero.stamina = 100
	hero.spirit = 0
	hero.combo_step = 0

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

