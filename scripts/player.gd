extends CharacterBody3D

signal health_changed(value: int, maximum: int)
signal defeated
signal tutorial_action(action: String)
signal tutorial_camera_drag(amount: float)
var _tutorial_walked := false
var _tutorial_sprinted := false
signal camera_zoom_finished(distance:float)

const MOVE_SPEED := 5.2
const SPRINT_SPEED := 8.3
const MAX_STAMINA := 100.0
const GUARD_DAMAGE_FACTOR := 0.3
var stamina := MAX_STAMINA
var sprint_enabled := false
const DODGE_SPEED := 12.0
const GRAVITY := 22.0
const JUMP_SPEED := 7.2
var _jumping := false
const ATTACK_DURATION := 0.22
const HEAVY_COST := 40.0
const HEAVY_WINDUP := 0.6
const HEAVY_DURATION := 1.1
var _heavy_time := 0.0
var _heavy_warning: MeshInstance3D
var rescue_position := Vector3(0, 1, 27)

const ATTACK_BUFFER_WINDOW := 0.18
const SPIRIT_MAX := 100
const BURST_RADIUS := 3.0
const ATTACK_SOLIDS := 1 | 4 | 8 | 16

var health := 100
var max_health := 100
var attack_damage := 1
var blade_equipped := true
var _touch_move := Vector2.ZERO
var _dodge_direction := Vector3.ZERO
var _dodge_time := 0.0
var _dodge_cooldown := 0.0
var _attack_cooldown := 0.0
var _attack_time := 0.0
var _invulnerability_time := 0.0
var _camera_pivot: Node3D
var _camera_arm: SpringArm3D
var _attack_area: Area3D
var _weapon: Node3D
var _blade_material: StandardMaterial3D
var _visual: Node3D
var _hit_time := 0.0
var combo_step := 0
var _combo_window := 0.0
var camera_sensitivity := 1.0
var invert_y := false
var left_handed_controls := false
var _camera_pointer := -1
var _camera_touches:Dictionary={}
var _pinch_span:=0.0
var _pinching:=false
var _pinch_changed:=false
var _look_rearm:=false
var _camera_distance_target:=6.3
const PROGRESSION := preload("res://scripts/character_progression.gd")
var character_xp := 0
var level: int:
	get:
		return PROGRESSION.level_for(character_xp)
var guarding := false
var _parry_window := 0.0
var _sound: AudioStreamPlayer
var _sounds: Dictionary = {}
var spirit := 0
var _burst_requested := false
var _swing_id := 0
var _attack_buffer := 0.0
var _charge_knockback := Vector3.ZERO

static func blade_power(upgrade_level: int) -> int:
	return 1 + upgrade_level

static func armor_vitality(upgrade_level: int) -> int:
	return 100 + upgrade_level * 25


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1 | 8
	_build_character()
	_build_camera()
	_build_attack_area()
	_build_heavy_warning()
	_build_sounds()
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	_parry_window=maxf(0,_parry_window-delta)
	if health <= 0:
		_charge_knockback = Vector3.ZERO
		return
	if position.y < -8:
		position = rescue_position
		velocity = Vector3.ZERO
		take_damage(20)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_heavy_time = maxf(0.0, _heavy_time - delta)
	_hit_time = maxf(0.0, _hit_time - delta)
	if _attack_buffer > 0.0:
		if _attack_cooldown <= 0.0 and _dodge_time <= 0.0 and _hit_time <= 0.0:
			_attack_buffer = 0.0
			attack()
		else:
			_attack_buffer = maxf(0.0, _attack_buffer - delta)
	_combo_window = maxf(0.0, _combo_window - delta)
	if _combo_window == 0.0:
		combo_step = 0
	_attack_time = maxf(0.0, _attack_time - delta)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_invulnerability_time = maxf(0.0, _invulnerability_time - delta)
	_blade_material.emission_enabled = _attack_time > 0.0
	_blade_material.emission = Color(1.0, 0.4, 0.06) if _heavy_time > 0.0 else Color(0.12, 0.56, 0.39)

	var input_vector := _touch_move
	var keyboard_vector := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	if keyboard_vector.length_squared() > 0.01:
		input_vector = keyboard_vector
	if Input.is_action_just_pressed(&"sprint"):
		toggle_sprint()
	if Input.is_action_just_pressed(&"attack"):
		attack()
	if Input.is_action_just_pressed(&"heavy_attack"):
		heavy_attack()
	if Input.is_action_just_pressed(&"dodge"):
		dodge()
	if Input.is_action_just_pressed(&"spirit_burst"):
		spirit_burst()
	if _burst_requested:
		_burst_requested = false
		if spirit >= SPIRIT_MAX and _attack_cooldown <= 0.0 and _dodge_time <= 0.0 and _hit_time <= 0.0:
			_perform_spirit_burst()

	var direction := Vector3(input_vector.x, 0, input_vector.y).rotated(Vector3.UP, _camera_pivot.global_rotation.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var move_speed := _sprint_speed(delta, direction.length())
	if _heavy_time > 0.0:
		move_speed *= 0.35
	if _dodge_time > 0.0:
		_dodge_time -= delta
		velocity.x = _dodge_direction.x * DODGE_SPEED
		velocity.z = _dodge_direction.z * DODGE_SPEED
	else:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		if direction.length_squared() > 0.01:
			rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 12.0)

	velocity.x += _charge_knockback.x
	velocity.z += _charge_knockback.z
	_charge_knockback = _charge_knockback.move_toward(Vector3.ZERO, 10.0 * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif not _jumping:
		velocity.y = 0.0
	move_and_slide()
	if is_on_floor() and direction.length_squared() > .04 and _dodge_time <= 0 and not _tutorial_walked and get_real_velocity().length_squared() > .4:
		_tutorial_walked = true
		tutorial_action.emit("move")
	if is_on_floor():
		_jumping = false
	_visual.update_motion(delta, Vector2(velocity.x, velocity.z).length(), _hit_time > 0, is_on_floor())
	_camera_pivot.global_position = global_position + Vector3(0, 1.2, 0)


func can_jump() -> bool:
	return health > 0 and not get_tree().paused and is_on_floor() and not _jumping and _dodge_time <= 0.0 and _attack_cooldown <= 0.0 and _hit_time <= 0.0

func jump() -> void:
	if not can_jump():
		return
	_jumping = true
	velocity.y = JUMP_SPEED
	_visual.action("Jump_Start", 0.12)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_action(&"guard") and not event.echo:
		if event.pressed: start_guard()
		else: end_guard()
	if event is InputEventScreenTouch and (not event.pressed or event.canceled) and _camera_touches.has(event.index):
		_camera_touches.erase(event.index)
		if _pinching:
			_finish_pinch();_look_rearm=true
		_camera_pointer=-1
		if _camera_touches.is_empty():_look_rearm=false
		get_viewport().set_input_as_handled();return
	if event is InputEventScreenDrag and _camera_touches.has(event.index):
		_camera_touches[event.index]=event.position
		if not get_tree().paused and health>0:
			if _pinching and _camera_touches.size()==2:_update_pinch()
			elif event.index==_camera_pointer and not _look_rearm:_rotate_camera(event.relative)
		get_viewport().set_input_as_handled();return
	if event is InputEventKey and event.pressed and not event.echo and event.is_action_pressed(&"jump"):
		jump()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or health <= 0:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)
	elif event is InputEventScreenTouch and event.pressed and not event.canceled and _camera_touches.size()<2:
		var width := get_viewport().get_visible_rect().size.x
		var in_camera_zone: bool = (event.position.x <= width * 0.58) if left_handed_controls else (event.position.x >= width * 0.42)
		# Only unhandled presses can become view gestures: GUI owns combat/stick touches.
		_camera_touches[event.index]=event.position
		if _camera_touches.size()==2:
			var positions:Array=_camera_touches.values()
			_pinch_span=positions[0].distance_to(positions[1]);_pinching=true;_pinch_changed=false;_camera_pointer=-1
		elif in_camera_zone and not _look_rearm:_camera_pointer=event.index
		get_viewport().set_input_as_handled()

func cancel_touch_camera() -> void:
	_finish_pinch();_camera_touches.clear();_camera_pointer=-1;_look_rearm=false

func _update_pinch()->void:
	var positions:Array=_camera_touches.values()
	var span:float=positions[0].distance_to(positions[1])
	if _pinch_span>24 and span>24:
		var desired:float=clampf(_camera_distance_target*_pinch_span/span,4,9)
		if absf(desired-_camera_distance_target)>.001:_pinch_changed=true
		_camera_distance_target=desired
	_pinch_span=span

func _finish_pinch()->void:
	if _pinching and _pinch_changed:camera_zoom_finished.emit(_camera_distance_target)
	_pinching=false;_pinch_changed=false;_pinch_span=0

func _process(delta:float)->void:
	if is_instance_valid(_camera_arm) and not get_tree().paused:
		var difference:float=_camera_distance_target-_camera_arm.spring_length
		if absf(difference)>.001:_camera_arm.spring_length=lerpf(_camera_arm.spring_length,_camera_distance_target,1-exp(-12*delta))
		elif difference!=0:_camera_arm.spring_length=_camera_distance_target


func _rotate_camera(relative: Vector2) -> void:
	_camera_pivot.rotation.y -= relative.x * 0.005 * camera_sensitivity
	tutorial_camera_drag.emit(relative.length())
	_camera_pivot.rotation.x = clampf(_camera_pivot.rotation.x - relative.y * 0.003 * camera_sensitivity * (-1.0 if invert_y else 1.0), -0.32, 0.5)


func set_move_input(value: Vector2) -> void:
	_touch_move = value


func attack() -> void:
	if not blade_equipped or get_tree().paused or health <= 0:
		return
	var recovery := maxf(_attack_cooldown, maxf(_dodge_time, _hit_time))
	if recovery > 0.0:
		if recovery <= ATTACK_BUFFER_WINDOW:
			_attack_buffer = ATTACK_BUFFER_WINDOW
		return
	end_guard()
	sprint_enabled = false
	_attack_buffer = 0.0
	combo_step = combo_step % 3 + 1
	_combo_window = 0.95
	_attack_cooldown = 0.55 if combo_step == 3 else 0.32
	_attack_time = ATTACK_DURATION
	tutorial_action.emit("attack")
	if combo_step == 3:
		tutorial_action.emit("combo")
	_visual.action("Sword_Attack", _attack_cooldown)
	play_sound("sword")
	var damage := attack_damage * (2 if combo_step == 3 else 1)
	_swing_id += 1
	var swing_id := _swing_id
	# Resolve contact after the visible windup; pausing freezes this timer.
	await get_tree().create_timer(0.20 if combo_step == 3 else 0.12, false, true).timeout
	await get_tree().physics_frame
	if health <= 0 or swing_id != _swing_id:
		return
	var connected := false
	var contacts: Array[Node3D] = _attack_area.get_overlapping_bodies()
	contacts.append_array(_attack_area.get_overlapping_areas())
	var seen := {}
	for collider in contacts:
		var body := _eligible_attack_target(collider, seen)
		if body == null:
			continue
		var before := int(body.get("health"))
		_deal_weapon_hit(body, damage, false)
		connected = connected or int(body.get("health")) < before
	if connected:
		spirit = mini(SPIRIT_MAX, spirit + 25)


func spirit_burst() -> void:
	if not blade_equipped or get_tree().paused or health <= 0 or spirit < SPIRIT_MAX or _attack_cooldown > 0.0 or _dodge_time > 0.0 or _hit_time > 0.0:
		return
	end_guard()
	_burst_requested = true


func _perform_spirit_burst() -> void:
	sprint_enabled = false
	spirit = 0
	tutorial_action.emit("burst")
	_visual.action("Spell_Simple_Shoot", 0.65)
	_attack_cooldown = 0.65
	combo_step = 0
	_combo_window = 0.0
	var sphere := SphereShape3D.new()
	sphere.radius = BURST_RADIUS
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP)
	query.collision_mask = 2
	query.collide_with_areas = true
	var seen := {}
	for hit in get_world_3d().direct_space_state.intersect_shape(query, 32):
		var body := _eligible_attack_target(hit.collider, seen)
		if body != null:
			body.call("take_damage", attack_damage * 3)
	play_sound("sword")
	var pulse := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = BURST_RADIUS
	disc.bottom_radius = BURST_RADIUS
	disc.height = 0.04
	pulse.mesh = disc
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.2, 0.9, 1.0, 0.6)
	pulse.material_override = material
	add_child(pulse)
	pulse.top_level = true
	pulse.global_position = global_position + Vector3(0, 0.08, 0)
	pulse.scale = Vector3(0.15, 1, 0.15)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(pulse, "scale", Vector3.ONE, 0.3)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.35)
	tween.chain().tween_callback(pulse.queue_free)


func dodge() -> void:
	if get_tree().paused or _dodge_cooldown > 0.0 or health <= 0:
		return
	end_guard()
	var input_vector := _touch_move
	var keyboard_vector := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	if keyboard_vector.length_squared() > 0.01:
		input_vector = keyboard_vector
	_dodge_direction = Vector3(input_vector.x, 0, input_vector.y).rotated(Vector3.UP, _camera_pivot.global_rotation.y)
	if _dodge_direction.length_squared() < 0.01:
		_dodge_direction = Vector3(0, 0, -1).rotated(Vector3.UP, _camera_pivot.global_rotation.y)
	_dodge_direction = _dodge_direction.normalized()
	_dodge_time = 0.2
	_charge_knockback = Vector3.ZERO
	cancel_swing()
	_visual.action("Roll", 0.4)
	play_sound("dodge")
	_dodge_cooldown = 0.65
	_invulnerability_time = 0.35
	tutorial_action.emit("dodge")


func start_guard() -> void:
	if get_tree().paused or health<=0 or stamina<20 or _attack_cooldown>0 or _dodge_time>0: return
	if not guarding:
		guarding=true
		_parry_window=0.18
		tutorial_action.emit("guard")
		sprint_enabled=false

func end_guard() -> void:
	guarding=false
	_parry_window=0.0

func take_damage(amount: int, attacker: Node3D=null) -> void:
	if _invulnerability_time > 0.0 or health <= 0:
		return
	if guarding and is_instance_valid(attacker) and stamina>=20:
		var direction:=attacker.global_position-global_position
		direction.y=0
		if direction.normalized().dot(-global_basis.z)>=0.15:
			stamina-=20
			if _parry_window>0:
				_parry_window=0
				attacker.set("_hit_time",0.4)
				play_sound("sword")
				return
			amount=maxi(1,ceili(amount*GUARD_DAMAGE_FACTOR))
	cancel_swing()
	health = maxi(0, health - amount)
	play_sound("hurt")
	_hit_time = 0.18
	_visual.action("Death01" if health == 0 else "Hit_Chest", 1.2 if health == 0 else 0.18)
	_invulnerability_time = 0.45
	health_changed.emit(health, max_health)
	if health == 0:
		_burst_requested = false
		_touch_move = Vector2.ZERO
		defeated.emit()

func take_melee_damage(amount: int, attacker: Node3D) -> void:
	take_damage(amount,attacker)

func _deal_weapon_hit(body: Node3D, amount: int, heavy: bool) -> void:
	if body.has_method("take_weapon_hit"):
		body.call("take_weapon_hit", amount, heavy, global_position)
	else:
		body.call("take_damage", amount)

func _weapon_target(collider: Node3D) -> Node3D:
	if collider is Area3D:
		return collider.get_parent() as Node3D if collider.is_in_group("weapon_hurtboxes") else null
	return collider

# Resolve body and hurtbox overlaps to one damage event per attack.
func _eligible_attack_target(collider: Node3D, seen: Dictionary) -> Node3D:
	var body := _weapon_target(collider)
	if not is_instance_valid(body) or seen.has(body) or not body.has_method("take_damage") or int(body.get("health")) <= 0:
		return null
	seen[body] = true
	var exclude: Array[RID] = [get_rid()]
	if body is CollisionObject3D:
		exclude.append(body.get_rid())
	var ray := PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * .9, body.global_position + Vector3.UP * .8, ATTACK_SOLIDS, exclude)
	return body if get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else null

func take_charge_damage(amount: int, direction: Vector3) -> void:
	var before := health
	# Guard/parry remains for ordinary melee. A heavy body charge must be evaded.
	take_damage(amount)
	if health < before and health > 0:
		_charge_knockback = Vector3(direction.x, 0, direction.z).normalized() * 4.0


func _build_sounds() -> void:
	_sound = AudioStreamPlayer.new()
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_sound.finished.connect(func(): _sound.stream = null)
	add_child(_sound)
	# Preserve the existing dodge/hurt cues; sword movement uses the CC0 sample below.
	for cue in ["dodge", "hurt"]:
		var data := PackedByteArray()
		var samples := 6615
		data.resize(samples * 2)
		var frequency := 330.0 if cue == "dodge" else 110.0
		for index in range(samples):
			var progress := float(index) / samples
			var phase := TAU * frequency * (float(index) / 22050.0) * (1.0 - 0.4 * progress)
			var envelope := minf(progress * 40.0, 1.0) * pow(1.0 - progress, 3)
			data.encode_s16(index * 2, int(sin(phase) * envelope * 8000.0))
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		stream.data = data
		_sounds[cue] = stream
	_sounds["sword"] = preload("res://assets/audio/demon_boar/sword_swing.wav")


func play_sound(cue: String) -> void:
	_sound.stream = _sounds[cue]
	_sound.play()


func _exit_tree() -> void:
	if is_instance_valid(_sound):
		_sound.stop()


func _build_character() -> void:
	_visual = preload("res://scripts/hero_visual.gd").new()
	add_child(_visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	_build_weapon()


func _build_weapon() -> void:
	_weapon = Node3D.new()
	_visual.hand.add_child(_weapon)
	_weapon.position = Vector3(0, 0.07, 0.13)
	_weapon.rotation.x = PI / 2.0

	var blade_instance := MeshInstance3D.new()
	blade_instance.mesh = _make_curved_blade()
	blade_instance.scale = Vector3(0.75, 0.83, 0.55)
	_blade_material = StandardMaterial3D.new()
	_blade_material.albedo_color = Color(0.59, 0.87, 0.78)
	_blade_material.metallic = 0.55
	_blade_material.roughness = 0.28
	_blade_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_blade_material.emission = Color(0.12, 0.56, 0.39)
	blade_instance.material_override = _blade_material
	_weapon.add_child(blade_instance)

	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.23, 0.045, 0.065)
	guard.mesh = guard_mesh
	guard.position.y = -0.035
	guard.material_override = _weapon_material(Color(0.73, 0.49, 0.19), 0.5, 0.35)
	_weapon.add_child(guard)

	var grip := MeshInstance3D.new()
	var grip_mesh := CylinderMesh.new()
	grip_mesh.top_radius = 0.028
	grip_mesh.bottom_radius = 0.031
	grip_mesh.height = 0.20
	grip_mesh.radial_segments = 8
	grip.mesh = grip_mesh
	grip.position.y = -0.13
	grip.material_override = _weapon_material(Color(0.19, 0.12, 0.1), 0.0, 0.82)
	_weapon.add_child(grip)

func set_equipment_visuals(blade: bool, armor: bool) -> void:
	blade_equipped = blade
	_weapon.visible = blade
	_visual.set_armor_protection_visible(armor)


func _make_curved_blade() -> ArrayMesh:
	var left_edge := PackedVector2Array([
		Vector2(-0.045, 0.025),
		Vector2(-0.045, 0.27),
		Vector2(-0.03, 0.52),
		Vector2(0.015, 0.77),
		Vector2(0.1, 1.03)
	])
	var right_edge := PackedVector2Array([
		Vector2(0.065, 0.025),
		Vector2(0.1, 0.27),
		Vector2(0.14, 0.52),
		Vector2(0.17, 0.77),
		Vector2(0.1, 1.03)
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thickness := 0.025
	for index in range(left_edge.size() - 1):
		var lf0 := _blade_point(left_edge[index], thickness)
		var rf0 := _blade_point(right_edge[index], thickness)
		var lf1 := _blade_point(left_edge[index + 1], thickness)
		var rf1 := _blade_point(right_edge[index + 1], thickness)
		var lb0 := _blade_point(left_edge[index], -thickness)
		var rb0 := _blade_point(right_edge[index], -thickness)
		var lb1 := _blade_point(left_edge[index + 1], -thickness)
		var rb1 := _blade_point(right_edge[index + 1], -thickness)
		_add_triangle(surface, lf0, rf0, lf1)
		_add_triangle(surface, rf0, rf1, lf1)
		_add_triangle(surface, lb0, lb1, rb0)
		_add_triangle(surface, rb0, lb1, rb1)
		_add_triangle(surface, lf0, lf1, lb0)
		_add_triangle(surface, lb0, lf1, lb1)
		_add_triangle(surface, rf0, rb0, rf1)
		_add_triangle(surface, rb0, rb1, rf1)
	surface.generate_normals()
	return surface.commit()


func _blade_point(point: Vector2, depth: float) -> Vector3:
	return Vector3(point.x, point.y, depth)


func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)


func _weapon_material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _build_camera() -> void:
	_camera_pivot = Node3D.new()
	_camera_pivot.position.y = 1.2
	add_child(_camera_pivot)
	_camera_pivot.top_level = true
	_camera_pivot.global_position = global_position + Vector3(0, 1.2, 0)
	_camera_arm = SpringArm3D.new()
	_camera_arm.rotation.x = -atan(2.0 / 6.0)
	_camera_arm.spring_length = 6.3
	_camera_arm.collision_mask = 1 | 4
	_camera_arm.margin = 0.2
	var camera_shape := SphereShape3D.new()
	camera_shape.radius = 0.25
	_camera_arm.shape = camera_shape
	_camera_pivot.add_child(_camera_arm)
	_camera_arm.add_excluded_object(get_rid())
	var camera := Camera3D.new()
	camera.near = 0.1
	camera.position.z = _camera_arm.spring_length
	_camera_arm.add_child(camera)
	camera.make_current()


func set_camera_distance(value: float) -> void:
	_camera_distance_target=clampf(value,4,9)
	_camera_arm.spring_length=_camera_distance_target


func _build_attack_area() -> void:
	_attack_area = Area3D.new()
	_attack_area.position = Vector3(0, 0.9, -1.05)
	_attack_area.collision_layer = 0
	_attack_area.collision_mask = 2
	_attack_area.monitoring = true
	add_child(_attack_area)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.0
	collision.shape = shape
	_attack_area.add_child(collision)


func cancel_swing() -> void:
	get_tree().call_group("attack_gestures", "cancel_hold")
	sprint_enabled = false
	_attack_buffer = 0.0
	_swing_id += 1
	_attack_time = 0.0
	_heavy_time = 0.0
	if is_instance_valid(_heavy_warning):
		_heavy_warning.hide()

func toggle_sprint() -> void:
	if get_tree().paused or health <= 0 or _attack_cooldown > 0.0 or _dodge_time > 0.0:
		return
	end_guard()
	if sprint_enabled:
		sprint_enabled = false
	elif stamina >= 20.0:
		sprint_enabled = true

func _sprint_speed(delta: float, input_strength: float) -> float:
	if guarding:
		stamina=maxf(0,stamina-6*delta)
		if stamina<20: end_guard()
		return MOVE_SPEED*0.45
	if _heavy_time > 0.0:
		return MOVE_SPEED
	if sprint_enabled and input_strength > 0.1 and _attack_cooldown <= 0.0 and _dodge_time <= 0.0 and _hit_time <= 0.0:
		stamina = maxf(0.0, stamina - 25.0 * delta)
		if stamina > 0.0:
			if not _tutorial_sprinted:
				_tutorial_sprinted = true
				tutorial_action.emit("sprint")
			return SPRINT_SPEED
		sprint_enabled = false
	else:
		stamina = minf(MAX_STAMINA, stamina + 18.0 * delta)
	return MOVE_SPEED
func heavy_attack() -> void:
	if not blade_equipped or get_tree().paused or health <= 0 or stamina < HEAVY_COST or _attack_cooldown > 0.0 or _dodge_time > 0.0 or _hit_time > 0.0:
		return
	end_guard()
	stamina -= HEAVY_COST
	tutorial_action.emit("heavy")
	sprint_enabled = false
	_attack_buffer = 0.0
	_burst_requested = false
	combo_step = 0
	_combo_window = 0.0
	_attack_cooldown = HEAVY_DURATION
	_heavy_time = HEAVY_DURATION
	_attack_time = HEAVY_DURATION
	_swing_id += 1
	var swing_id := _swing_id
	_visual.action("Sword_Attack", HEAVY_DURATION)
	_heavy_warning.show()
	await get_tree().create_timer(HEAVY_WINDUP, false, true).timeout
	await get_tree().physics_frame
	if health <= 0 or swing_id != _swing_id:
		return
	_heavy_warning.hide()
	play_sound("sword")
	var shape := SphereShape3D.new()
	shape.radius = 2.6
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP)
	query.collision_mask = 2
	query.collide_with_areas = true
	var connected := false
	var seen := {}
	for hit in get_world_3d().direct_space_state.intersect_shape(query, 32):
		var body := _weapon_target(hit.collider)
		if body == null or not body.has_method("take_damage") or int(body.get("health")) <= 0:
			continue
		var offset := body.global_position - global_position
		var flat := Vector3(offset.x, 0, offset.z)
		if flat.length() > 2.6 or absf(offset.y) > 1.8 or flat.normalized().dot(-global_basis.z) < 0.5:
			continue
		if _eligible_attack_target(hit.collider, seen) == null:
			continue
		var before := int(body.get("health"))
		_deal_weapon_hit(body, attack_damage * 4, true)
		if int(body.get("health")) < before:
			connected = true
			if int(body.get("health")) > 0 and body.has_method("stagger"):
				body.call("stagger", 0.65)
	if connected:
		spirit = mini(SPIRIT_MAX, spirit + 25)

func _build_heavy_warning() -> void:
	_heavy_warning = MeshInstance3D.new()
	_heavy_warning.name = "HeavyAttackArc"
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(24):
		var a := -PI / 3.0 + index * (2.0 * PI / 3.0) / 24.0
		var b := -PI / 3.0 + (index + 1) * (2.0 * PI / 3.0) / 24.0
		for point in [Vector3.ZERO, Vector3(sin(a), 0, -cos(a)) * 2.6, Vector3(sin(b), 0, -cos(b)) * 2.6]:
			surface.add_vertex(point)
	surface.generate_normals()
	_heavy_warning.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(1.0, 0.55, 0.12, 0.32)
	_heavy_warning.material_override = material
	_heavy_warning.position.y = 0.06
	_heavy_warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_heavy_warning)
	_heavy_warning.hide()
