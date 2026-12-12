extends Node3D

const WOOD := Color("815a3a")
const WOOD_EDGE := Color("ac8255")
const SLATE := Color("4f5850")
const SLATE_EDGE := Color("777d67")
const STONE := Color("746955")
const BRONZE := Color("b28d53")
const OXIDE := Color("997f50")
const SHADOW := Color("38291d")
const CUT := Color("20180f")
const PARCHMENT := Color("e5cd92")
const WOOD_GRAIN := preload("res://assets/environment/warden_cache_wood.png")
const STONE_GRAIN := preload("res://assets/environment/polyhaven/rocky_terrain_02_Diffuse.jpg")
const LETTERING := preload("res://assets/ui/fonts/CrimsonText-Regular.ttf")
const COVER_Y := .63

var cover: Node3D
var sketch: Node3D
var niche_open := false
var _batches: Dictionary = {}
var _motion: Tween

func build_dispatch(message: String) -> void:
	var body := _body()
	_solid_box(body, STONE, Vector3(0, .09, -.20), Vector3(.75, .24, .55), Vector3(0, .1, 0))
	for x in [-.49, .49]:
		_solid_box(body, WOOD, Vector3(x, .66, -.15), Vector3(.15, 1.43, .17))
	_box(WOOD_EDGE, Vector3(0, 1.06, -.08), Vector3(1.47, .70, .20))
	_solid_box(body, SHADOW, Vector3(0, 1.06, .01), Vector3(1.41, .64, .15))
	_box(BRONZE, Vector3(0, 1.06, .092), Vector3(1.33, .56, .018))
	_box(OXIDE, Vector3(0, 1.06, .105), Vector3(1.24, .47, .013))
	for x in [-.627, .627]:
		for y in [.83, 1.29]:
			_box(SHADOW, Vector3(x, y, .109), Vector3(.037, .037, .016), Vector3(0, 0, PI / 4))
	_flush(self)
	_lettering("WARDEN DISPATCH", 1.225, .0026)
	_lettering(message.replace("the paired", "the\npaired"), .998, .00225)

func build_rack(paired: bool) -> void:
	var body := _body()
	_solid_box(body, SLATE, Vector3(0, .11, 0), Vector3(1.88, .28, .81))
	_solid_box(body, SHADOW, Vector3(0, .65, -.265), Vector3(1.71, 1.08, .19))
	for side in [-1., 1.]:
		var x: float = side * .74
		_solid_box(body, WOOD, Vector3(x, .72, .02), Vector3(.18, 1.14, .63))
		for i in 3:
			_box(STONE if i % 2 else SLATE_EDGE, Vector3(x, .16 + i * .13, .21), Vector3(.32 + i * .03, .126, .39), Vector3(0, side * .09, .016 * i))
		_box(WOOD_EDGE, Vector3(x, 1.205, .18), Vector3(.26, .08, .47))
		_box(WOOD, Vector3(x * .90, 1.09, .21), Vector3(.13, .36, .15), Vector3(0, 0, side * .57))
	_box(STONE, Vector3(0, .402, .064), Vector3(1.38, .09, .59))
	_box(SLATE_EDGE, Vector3(0, .439, .354), Vector3(1.24, .037, .07))
	_box(WOOD, Vector3(0, 1.194, .286), Vector3(1.83, .31, .25))
	_box(WOOD_EDGE, Vector3(0, 1.322, .417), Vector3(1.78, .028, .025))
	_box(SHADOW, Vector3(0, 1.063, .418), Vector3(1.70, .025, .025))
	for i in 5:
		var x := -.79 + .395 * i
		_box(SLATE if i % 2 == 0 else SLATE_EDGE, Vector3(x, 1.43 + .011 * sin(float(i)), .007),
			Vector3(.406, .104, .95), Vector3(.12, .014 * (2 - i), -.013 * cos(float(i))))
		_box(STONE, Vector3(x, 1.39, .473), Vector3(.353, .035, .051), Vector3(.12, 0, 0))
	for x in [-.731, .731]:
		_box(BRONZE, Vector3(x, 1.183, .422), Vector3(.060, .060, .024), Vector3(0, 0, PI / 4))
	for x in ([-.115, .115] if paired else [0.0]):
		# A low edge catches the daylight and the dark interior reads as a carved cut.
		_box(WOOD_EDGE, Vector3(x + .022, 1.179, .418), Vector3(.073, .225, .023), Vector3(0, 0, -.40))
		_box(CUT, Vector3(x, 1.196, .433), Vector3(.055, .21, .016), Vector3(0, 0, -.40))
	_box(STONE, Vector3(-.39, .477, -.11), Vector3(.19, .045, .09), Vector3(0, .35, 0))
	_flush(self)
	if not paired:
		return

	cover = Node3D.new()
	cover.name = "NicheCover"
	cover.position = Vector3(0, COVER_Y, .278)
	add_child(cover)
	for i in 3:
		_box(WOOD if i % 2 == 0 else WOOD_EDGE, Vector3(0, (i - 1) * .109, 0), Vector3(1.13, .106, .10))
	for x in [-.45, .45]:
		_box(SHADOW, Vector3(x, 0, .062), Vector3(.059, .31, .026))
		for y in [-.112, .112]:
			_box(BRONZE, Vector3(x, y, .077), Vector3(.027, .027, .012), Vector3(0, 0, PI / 4))
	_box(BRONZE, Vector3(0, .014, .073), Vector3(.123, .032, .026))
	_flush(cover)

	sketch = Node3D.new()
	sketch.name = "SupplyRoutePaper"
	sketch.position = Vector3(.012, .49, .074)
	sketch.rotation.y = -.12
	add_child(sketch)
	_box(PARCHMENT, Vector3(0, .03, 0), Vector3(.46, .019, .30), Vector3(.11, 0, 0))
	_box(BRONZE, Vector3(-.208, .042, -.011), Vector3(.032, .038, .30), Vector3(.11, 0, 0))
	for i in 4:
		_box(SHADOW, Vector3(-.065 + i * .067, .042 - i * .003, .025 - i * .021),
			Vector3(.086, .007, .014), Vector3(.11, -.29, 0))
	_flush(sketch)

func show_niche(value: bool, animate: bool) -> void:
	niche_open = value
	sketch.visible = value
	var panel_height := COVER_Y + .325 if value else COVER_Y
	if is_instance_valid(_motion):
		_motion.kill()
	if animate:
		_motion = create_tween()
		_motion.tween_property(cover, "position:y", panel_height, .26).set_trans(Tween.TRANS_SINE)
	else:
		cover.position.y = panel_height

func _body() -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 4 | 8
	body.collision_mask = 0
	add_child(body)
	return body

func _solid_box(body: StaticBody3D, shade: Color, center: Vector3, size: Vector3, angles := Vector3.ZERO) -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = center
	collision.rotation = angles
	body.add_child(collision)
	_box(shade, center, size, angles)

func _box(shade: Color, center: Vector3, size: Vector3, angles := Vector3.ZERO) -> void:
	if not _batches.has(shade):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[shade] = surface
	var box := BoxMesh.new()
	box.size = size
	_batches[shade].append_from(box, 0, Transform3D(Basis.from_euler(angles), center))

func _flush(parent: Node3D) -> void:
	for shade: Color in _batches:
		var material := StandardMaterial3D.new()
		material.albedo_color = shade
		material.roughness = .91
		if shade in [WOOD, WOOD_EDGE]:
			material.albedo_texture = WOOD_GRAIN
		elif shade in [SLATE, SLATE_EDGE, STONE]:
			material.albedo_texture = STONE_GRAIN
		var visual := MeshInstance3D.new()
		visual.mesh = _batches[shade].commit()
		visual.material_override = material
		visual.layers = 2
		visual.visibility_range_end = 38.0
		parent.add_child(visual)
	_batches.clear()

func _lettering(value: String, height: float, scale_in_world: float) -> void:
	var text := Label3D.new()
	text.text = value
	text.font = LETTERING
	text.font_size = 40
	text.outline_size = 0
	text.modulate = Color("2c2117")
	text.pixel_size = scale_in_world
	text.position = Vector3(0, height, .12)
	text.layers = 2
	text.visibility_range_end = 13.0
	add_child(text)
