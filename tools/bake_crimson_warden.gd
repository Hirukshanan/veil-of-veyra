extends SceneTree
# Bake once against Aru's existing bind pose. The finished mesh uses the same skin and clips.
const DEST := "res://assets/characters/aru/crimson/"
const SOURCE := preload("res://assets/characters/aru/starter_warrior.scn")
var rig: Skeleton3D
var tailor := SurfaceTool.new()
var outfit := ArrayMesh.new()

func _initialize() -> void:
	var actor := SOURCE.instantiate()
	rig = actor.find_children("*", "Skeleton3D", true, false)[0]
	var body: MeshInstance3D = actor.find_children("*", "MeshInstance3D", true, false)[0]
	var cloth := StandardMaterial3D.new()
	var atlas := bake_atlas()
	if not atlas:
		actor.free()
		quit(1)
		return
	cloth.albedo_texture = ImageTexture.create_from_image(atlas)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.roughness = .83
	for i in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(i)
		if i < 2:
			trim_underlayers(arrays, i)
		outfit.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var original := body.mesh.surface_get_material(i)
		if i < 2:
			var shaded := original.duplicate() as StandardMaterial3D
			shaded.resource_name = "Warden cloth" if i == 0 else "Warden gloves"
			var pixels := shaded.albedo_texture.get_image()
			if pixels.is_compressed(): pixels.decompress()
			pixels.convert(Image.FORMAT_RGBA8)
			for y in pixels.get_height():
				for x in pixels.get_width():
					var c := pixels.get_pixel(x,y)
					var value := c.get_luminance()
					var tone: Color
					if i == 1:
						tone = Color("32232b").lerp(Color("796054"), value)
					elif c.g > c.r * .93 and c.g > c.b * 1.18:
						tone = Color("1e1720").lerp(Color("7e2637"), smoothstep(.08,.55,value))
					else:
						tone = Color("171620").lerp(Color("806254"),value)
					pixels.set_pixel(x,y,Color(tone.r,tone.g,tone.b,c.a))
			pixels.resize(512,512,Image.INTERPOLATE_LANCZOS)
			pixels.generate_mipmaps()
			shaded.albedo_texture = ImageTexture.create_from_image(pixels)
			shaded.albedo_color = Color.WHITE
			outfit.surface_set_material(i,shaded)
		else:
			outfit.surface_set_material(i,original)

	tailor.begin(Mesh.PRIMITIVE_TRIANGLES)
	tailor.set_material(cloth)
	for side in [-1, 1]:
		torso(side)
		hood(side)
		mantle(side)
		coat(side)
		limbs(side)
	waist()
	fringe()
	tailor.generate_normals()
	tailor.index()
	tailor.commit(outfit)
	var err := ResourceSaver.save(outfit,DEST+"warden.res",ResourceSaver.FLAG_COMPRESS)
	print("Warden bake: ", error_string(err))
	actor.free()
	quit(err)

# Each quad unwraps one garment detail from the approved two-view concept.
# Coordinates refer to the 1536 x 1024 original. Margin texels protect mip edges.
const PATCHES := [
	[Vector2(405,238),Vector2(524,231),Vector2(546,330),Vector2(402,330)], # chest
	[Vector2(404,341),Vector2(540,338),Vector2(540,399),Vector2(394,399)], # sash and medallion
	[Vector2(508,178),Vector2(577,174),Vector2(588,260),Vector2(551,246)], # pointed lapel
	[Vector2(1012,190),Vector2(1136,188),Vector2(1122,294),Vector2(995,301)], # back seal
	[Vector2(547,522),Vector2(593,552),Vector2(633,749),Vector2(570,808)], # long coat with embroidered hem
	[Vector2(493,416),Vector2(534,408),Vector2(542,524),Vector2(496,547)], # short front skirt
	[Vector2(1057,427),Vector2(1120,431),Vector2(1192,733),Vector2(1054,642)], # rear overlap
	[Vector2(348,284),Vector2(376,286),Vector2(353,340),Vector2(326,332)], # quilted sleeve
	[Vector2(309,359),Vector2(349,370),Vector2(325,461),Vector2(294,458)], # bracer
	[Vector2(374,719),Vector2(407,724),Vector2(384,887),Vector2(347,887)], # strapped boot
	[Vector2(434,180),Vector2(491,180),Vector2(491,193),Vector2(433,193)], # collar clasp
	[Vector2(1033,307),Vector2(1114,306),Vector2(1123,349),Vector2(1040,350)], # rear quilting
]
func bake_atlas() -> Image:
	var args := OS.get_cmdline_user_args()
	var path := args[0] if args.size() else ProjectSettings.globalize_path("res://art_source/aru/crimson_warden/concept.png")
	var ref := Image.load_from_file(path)
	if not ref or ref.get_size() != Vector2i(1536,1024):
		push_error("Expected the approved full-resolution concept")
		return null
	var atlas := Image.create_empty(1024,768,false,Image.FORMAT_RGB8)
	for tile in PATCHES.size():
		var q: Array = PATCHES[tile]
		for y in 256:
			var v := clampf((y-3.)/249.,0,1)
			for x in 256:
				var u := clampf((x-3.)/249.,0,1)
				var p: Vector2 = q[0].lerp(q[1],u).lerp(q[3].lerp(q[2],u),v)
				atlas.set_pixel((tile%4)*256+x,(tile/4)*256+y,ref.get_pixelv(Vector2i(p)))
	atlas.generate_mipmaps()
	return atlas

func uv_for(tile:int, u:float, v:float) -> Vector2:
	return (Vector2(tile%4,tile/4)*256.+Vector2(3.5,3.5)+Vector2(u,v)*249.) / Vector2(1024,768)

# The functions return position, primary and secondary rest bones, blend and UV.
func cloth_patch(tile:int, segments:int, rows:int, pattern:Callable) -> void:
	for j in rows:
		for i in segments:
			for offset: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var u := (i+offset.x)/segments
				var v := (j+offset.y)/rows
				var pt: Array = pattern.call(u,v)
				tailor.set_uv(uv_for(tile,pt[4],v))
				var tint := Color("3a2f31") if tile == 11 and pt[1] == "Head" else Color("dad4d4")
				vertex(pt[0],tint,pt[1],pt[2],pt[3])

# The baked body combines hood, pauldrons and arms into two surfaces.
# Discard covered triangles on the copy so they cannot poke through the costume.
func trim_underlayers(arrays:Array, surface:int) -> void:
	var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var kept := PackedInt32Array()
	for i in range(0,indices.size(),3):
		var c := (vertices[indices[i]]+vertices[indices[i+1]]+vertices[indices[i+2]])/3.
		var covered_arm := c.y>1.345 and absf(c.x)>.198 and absf(c.x)<.647
		var old_hood := surface == 0 and c.y>1.295 and absf(c.x)<.66
		if not covered_arm and not old_hood:
			kept.append(indices[i])
			kept.append(indices[i+1])
			kept.append(indices[i+2])
	arrays[Mesh.ARRAY_INDEX] = kept

func torso(side:int) -> void:
	for rear in [false,true]:
		cloth_patch(11 if rear else 0,16,8,func(u:float,v:float):
			var a := lerpf(PI*.5,PI,u) if rear else lerpf(0,PI*.5,u)
			var rx := lerpf(.223,.179,v)
			var p := Vector3(side*sin(a)*rx,lerpf(1.493,1.015,v),-.028+cos(a)*lerpf(.192,.151,v))
			return [p,"spine_03","spine_01",smoothstep(.24,.95,v),.5+side*.48*sin(a)])

func mantle(side:int) -> void:
	for rear in [false,true]:
		cloth_patch(3 if rear else 2,18,8,func(u:float,v:float):
			var a := lerpf(PI*.495,PI,u) if rear else lerpf(.04+v*.85,PI*.505,u)
			var x := lerpf(.147,.354,pow(v,.53))*sin(a)
			var hem := 1.32 if rear else 1.31+.014*u
			if rear: hem -= .055*absf(cos(a))
			var p := Vector3(side*x,lerpf(1.584,hem,v)+.043*sin(PI*v)*sin(a),-.036+cos(a)*lerpf(.18,.25,pow(v,.45)))
			var arm := "upperarm_l" if side>0 else "upperarm_r"
			return [p,"spine_03",arm,pow(sin(a),2)*smoothstep(.08,.8,v)*.65,.5+side*.49*sin(a) if rear else u])
	# Neck fastening across both lapels.
	if side == 1:
		cloth_patch(10,4,2,func(u:float,v:float):
			return [Vector3(lerpf(-.044,.044,u),1.531-v*.023,.165+.008*sin(PI*u)),"spine_03","neck_01",.10,u])

# Open-faced hood. The peak leans over the brow and the two sides frame the jaw.
func hood(side:int) -> void:
	var rings := [
		Vector4(1.51,.135,.14,-.025), Vector4(1.57,.157,.155,-.032),
		Vector4(1.69,.149,.151,-.035), Vector4(1.79,.141,.153,-.028),
		Vector4(1.846,.118,.142,-.018), Vector4(1.888,.057,.079,-.015),
		Vector4(1.896,.0002,.0002,-.019)]
	cloth_patch(5,18,rings.size()-1,func(u:float,v:float):
		var row := roundi(v*(rings.size()-1))
		var ring:Vector4 = rings[row]
		var opening:float = [1.11,1.09,.96,.72,.38,.0,.0][row]
		var a := lerpf(opening,PI,u)
		var lip := (1.-smoothstep(0.,.18,u))*sin(v*PI)
		var p := Vector3(side*ring.y*sin(a),ring.x-.014*sin(a),ring.w+ring.z*cos(a)+.028*lip)
		return [p,"Head","neck_01",.35*(1.-smoothstep(0.,.40,v)),.40+u*.16])

func fringe() -> void:
	# Hairline tucked under the hood, with short overlapping locks at the brow.
	cloth_patch(11,48,8,func(u:float,v:float):
		var a := (u-.5)*TAU
		var peak := 1.826
		var hem := 1.725+.025*cos(a)+.008*cos(6*a+.65)-.014*absf(sin(7*a+.9))
		var y := lerpf(peak,hem,v)
		var radius := sqrt(maxf(.001,1.-pow(clampf((y-1.724)/.106,0,1),2.)))
		var p := Vector3(.098*radius*sin(a),y,-.016+.119*radius*cos(a))
		return [p,"Head","Head",0.,u])

func waist() -> void:
	for back in [false,true]:
		cloth_patch(1,28,5,func(u:float,v:float):
			var a := PI*(u-.5)+(PI if back else 0.)
			var p := Vector3(.197*sin(a),1.079-.107*v+.014*sin(a),-.024+.175*cos(a))
			return [p,"pelvis","spine_01",.24*(1.-v),u])

func coat(side:int) -> void:
	var thigh := "thigh_l" if side>0 else "thigh_r"
	for layer in 3:
		var tile := [4,5,6][layer] as int
		cloth_patch(tile,16,14,func(u:float,v:float):
			var a:float
			var hem:float
			match layer:
				0:
					a = lerpf(.34+.40*v,2.24,u)
					hem = .23+.15*u+.047*side
				1:
					a = lerpf(.10+.26*v,1.42,u)
					hem = .67+.12*u+.06*side
				_:
					a = lerpf(1.82,PI-.025-.13*v,u)
					hem = .40-.105*u+.055*side
			var drape := .012*cos(a*8.)*v
			var lift := .015 if layer == 1 else 0.
			var p := Vector3(side*sin(a)*(lerpf(.18,.248,v)+drape+lift),lerpf(1.015,hem,v),-.033+cos(a)*(lerpf(.161,.225,v)+drape+lift))
			return [p,"pelvis",thigh,smoothstep(.02,.63,v)*.90,u if side>0 else 1.-u])

func limbs(side:int) -> void:
	var suffix := "_l" if side>0 else "_r"
	for segment in 2:
		cloth_patch(7 if segment==0 else 8,20,8,func(u:float,v:float):
			var a := TAU*u
			var x := lerpf(.205,.451,v) if segment==0 else lerpf(.444,.682,v)
			var radius := lerpf(.085,.062,v) if segment==0 else lerpf(.082,.046,v)
			var p := Vector3(side*x,1.455+radius*sin(a),-.061+radius*cos(a))
			return [p,("upperarm" if segment==0 else "lowerarm")+suffix,("lowerarm" if segment==0 else "hand")+suffix,smoothstep(.83,1,v)*.42,(.5+.49*sin(a))])
	cloth_patch(9,24,8,func(u:float,v:float):
		var a := TAU*u
		var radius := lerpf(.082,.058,v)+.009*sin(PI*v)
		var p := Vector3(side*.091+radius*sin(a),lerpf(.535,.105,v),-.044+radius*1.22*cos(a))
		return [p,"calf"+suffix,"foot"+suffix,smoothstep(.86,1,v)*.26,absf(2.*u-1.)])
func vertex(v:Vector3,c:Color,bone:String,second:String,w:float) -> void:
	tailor.set_color(c)
	tailor.set_bones(PackedInt32Array([rig.find_bone(bone),rig.find_bone(second),0,0]))
	tailor.set_weights(PackedFloat32Array([1.-w,w,0.,0.]))
	tailor.add_vertex(v)




