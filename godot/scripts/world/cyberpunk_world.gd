extends Node3D
## Cyberpunk atmospheric environment layer — rain, neon glow, fog, distant city skyline.
## Complements hub.gd's ground layout with lighting, particles, and atmospheric depth.

const CYAN := Color("#3deeff")
const TEAL := Color("#4cf2cf")
const MAGENTA := Color("#f24cd8")
const AMBER := Color("#ffb952")
const VIOLET := Color("#9364ff")
const INK := Color("#070d1c")

var _clock := 0.0
var _rain: GPUParticles3D
var _motes: Array[Dictionary] = []
@warning_ignore("unused_private_class_variable")
var _drones: Array[Dictionary] = []

func _ready() -> void:
	call_deferred("_build_atmosphere")

func _process(delta: float) -> void:
	_clock += delta
	_update_motes(delta)

func _build_atmosphere() -> void:
	# --- WorldEnvironment: deep cyberpunk night ---
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#020308")
	sky_mat.sky_horizon_color = Color("#0e142a")
	sky_mat.sky_curve = 0.15
	sky_mat.ground_bottom_color = Color("#010206")
	sky_mat.ground_horizon_color = Color("#0a0e22")
	sky_mat.sun_angle_max = 1.0
	sky_mat.use_debanding = true
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_energy_multiplier = 0.40
	# Use a stable blue ambient fill: the procedural sky is intentionally dark,
	# so sampling it directly left non-emissive surfaces almost black.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_sky_contribution = 0.20
	env.ambient_light_color = Color("#586f9b")
	env.ambient_light_energy = 0.88
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.10
	env.tonemap_white = 2.20
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("#17213a")
	env.fog_light_energy = 0.85
	env.fog_density = 0.0028
	env.fog_sky_affect = 0.25
	env.fog_height = 5.0
	env.fog_height_density = 0.45
	env.glow_enabled = true
	env.glow_intensity = 0.44
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.1
	env.ssao_enabled = false
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.25
	env.ssao_power = 1.25
	env.ssil_enabled = false
	env.ssil_radius = 3.0
	env.ssil_intensity = 0.35
	env.ssr_enabled = false
	env.ssr_max_steps = 20
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	# Keep the night haze from the inexpensive depth fog. Volumetric fog and
	# screen-space indirect light are too costly for the target Intel iGPU.
	env.volumetric_fog_enabled = false

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# --- Moonlight: cool rim from above ---
	var moon := DirectionalLight3D.new()
	moon.name = "Moonlight"
	moon.rotation_degrees = Vector3(-55, -30, 0)
	moon.light_color = Color("#8aa8ff")
	moon.light_energy = 1.35
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 42.0
	add_child(moon)

	# --- Street lamps along plaza edges ---
	var lamp_positions := [
		Vector3(-7.5, 3.4, 6.0),   Vector3(7.5, 3.4, 6.0),
		Vector3(-7.5, 3.4, -2.0),  Vector3(7.5, 3.4, -2.0),
		Vector3(-7.5, 3.4, -10.0), Vector3(7.5, 3.4, -10.0),
		Vector3(-7.5, 3.4, -18.0), Vector3(7.5, 3.4, -18.0),
	]
	var lamp_index := 0
	for lp in lamp_positions:
		@warning_ignore("unused_variable")
		var pole := _cylinder("LampPole", Vector3(lp.x, 1.7, lp.z), 0.06, 3.4, _metal_mat(Color("#d8e8f5"),Color("#3fc9ff")))
		@warning_ignore("unused_variable")
		var head := _box("LampHead", Vector3(lp.x, 3.3, lp.z), Vector3(0.40, 0.12, 0.40), _metal_mat(Color("#c5d9ea"),Color("#3fc9ff")))
		if lamp_index % 2 == 0:
			var lamp := OmniLight3D.new()
			lamp.name = "StreetLamp"
			lamp.position = Vector3(lp.x, 3.5, lp.z)
			lamp.light_color = Color("#4fd1ff")
			lamp.light_energy = 2.2
			lamp.omni_range = 7.0
			lamp.shadow_enabled = false
			add_child(lamp)
		@warning_ignore("unused_variable")
		var glow := _sphere("LampGlow", Vector3(lp.x, 3.5, lp.z), 0.5, _glow_mat(Color("#4fd1ff"), 1.8))
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp_index += 1

	# --- Academy entrance spotlight (warm amber focal point) ---
	var spot := SpotLight3D.new()
	spot.name = "AcademySpot"
	spot.position = Vector3(0, 7.2, -20.6)
	spot.rotation_degrees = Vector3(-72, 0, 0)
	spot.light_color = Color("#ffb86e")
	spot.light_energy = 8.0
	spot.spot_range = 20.0
	spot.spot_angle = 54.0
	spot.shadow_enabled = false
	add_child(spot)

	# --- Neon sign glow planes ---
	var signs := [
		{"pos": Vector3(0, 5.4, -20.4), "color": Color("#ff54d2"), "size": Vector3(7.0, 0.04, 2.2)},
		{"pos": Vector3(-13.0, 3.8, 0.6), "color": Color("#ff54d2"), "size": Vector3(4.6, 0.04, 1.4)},
		{"pos": Vector3(10.4, 3.8, -10.6), "color": Color("#46ecd2"), "size": Vector3(4.2, 0.04, 1.2)},
		{"pos": Vector3(-19.4, 4.0, -8.8), "color": Color("#38c6ff"), "size": Vector3(4.0, 0.04, 1.2)},
	]
	for sign_index in signs.size():
		var sp: Dictionary = signs[sign_index]
		@warning_ignore("unused_variable")
		var sign_node := _box("NeonSign", sp.pos, sp.size, _glow_mat(sp.color, 1.3))
		if sign_index % 2 == 0:
			var sg := OmniLight3D.new()
			sg.position = sp.pos
			sg.light_color = sp.color
			sg.light_energy = 1.8
			sg.omni_range = 10.0
			add_child(sg)

	# --- Emissive curb markers replace dozens of expensive point lights ---
	for i in range(-4, 5, 2):
		var lz := -18 + i * 3.0
		for side in [-1.0, 1.0]:
			var marker := _sphere("CurbNeonMarker",Vector3(side*5.6,0.14,lz),0.09,_glow_mat(Color("#1fe0ff"),1.2))
			marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# --- Reflection probe for wet surfaces ---
	var probe := ReflectionProbe.new()
	probe.name = "PlazaReflection"
	probe.position = Vector3(0, 1.2, -6.0)
	probe.size = Vector3(36.0, 10.0, 34.0)
	probe.intensity = 0.55
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#0c122e")
	probe.ambient_color_energy = 0.45
	probe.box_projection = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.extents = Vector3(18.0, 5.0, 17.0)
	add_child(probe)

	# --- Rain particles ---
	_build_rain()

	# --- Distant city skyline (silhouette, minimal neon) ---
	_build_horizon_city()

	# --- Data motes floating in air ---
	_build_data_motes()
	var game_root := get_parent()
	if game_root.has_method("_batch_static_boxes_under"):
		game_root.call("_batch_static_boxes_under",self)

func _build_rain() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.9, 1.0, 0.42)
	mat.emission_enabled = true
	mat.emission = Color("#4ad9ff")
	mat.emission_energy_multiplier = 0.85
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES

	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.014, 0.32)
	mesh.material = mat

	var proc := ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = Vector3(28, 9, 28)
	proc.direction = Vector3(0.08, -1.0, 0.03)
	proc.spread = 4.0
	proc.initial_velocity_min = 13.0
	proc.initial_velocity_max = 18.0
	proc.gravity = Vector3(0, -0.8, 0)

	_rain = GPUParticles3D.new()
	_rain.name = "NeonRain"
	_rain.amount = 120
	_rain.lifetime = 2.0
	_rain.explosiveness = 0.0
	_rain.randomness = 0.95
	_rain.process_material = proc
	_rain.draw_pass_1 = mesh
	_rain.preprocess = 1.0
	_rain.visibility_aabb = AABB(Vector3(-30, -12, -30), Vector3(60, 24, 60))
	_rain.emitting = true
	add_child(_rain)

func _build_data_motes() -> void:
	var colors := [_glow_mat(CYAN, 1.6), _glow_mat(MAGENTA, 1.5), _glow_mat(AMBER, 1.4)]
	for i in range(16):
		var x := -14.0 + float(i % 4) * 9.0
		@warning_ignore("integer_division")
		var z := -15.0 + float(i / 4) * 10.0
		var y := 1.0 + float(i % 6) * 0.7
		var mote := _sphere("DataMote", Vector3(x, y, z), 0.05, colors[i % 3])
		_motes.append({"node": mote, "base_y": y, "phase": float(i) * 0.75})

@warning_ignore("unused_parameter")
func _update_motes(delta: float) -> void:
	for entry in _motes:
		if not is_instance_valid(entry.node):
			continue
		entry.node.position.y = entry.base_y + sin(_clock * 1.5 + entry.phase) * 0.15

func _build_horizon_city() -> void:
	var shell := _mat(Color("#182849"), 0.60, Color("#10244a"))
	shell.albedo_texture = load("res://assets/textures/academy_facade_albedo.png") as Texture2D
	shell.normal_texture = load("res://assets/textures/academy_facade_normal.png") as Texture2D
	shell.normal_enabled = true
	shell.normal_scale = 0.12
	shell.roughness_texture = load("res://assets/textures/academy_facade_roughness.png") as Texture2D
	shell.uv1_triplanar = true
	shell.uv1_world_triplanar = true
	shell.uv1_scale = Vector3(0.085,0.085,0.085)
	var trim := _metal_mat(Color("#8198b7"),Color("#1b315a"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4481
	var x_positions := [-56.0, -42.0, -28.0, -14.0, 0.0, 14.0, 28.0, 42.0, 56.0]
	var window_colors := [_glow_mat(Color("#2cb8ea"), 0.78), _glow_mat(Color("#9e4ae8"), 0.72), _glow_mat(Color("#ffaa4e"), 0.62)]
	for index in x_positions.size():
		var x: float = x_positions[index]
		var height := rng.randf_range(38.0, 58.0)
		var width := rng.randf_range(7.0, 11.0)
		var depth := rng.randf_range(7.0, 10.5)
		var z := -62.0 - rng.randf_range(0.0, 16.0)
		@warning_ignore("unused_variable")
		var tower := _box("HorizonTower", Vector3(x, height * 0.5, z), Vector3(width, height, depth), shell)
		@warning_ignore("unused_variable")
		var upper := _box("HorizonUpper", Vector3(x, height + 2.4, z), Vector3(width * 0.62, 4.8, depth * 0.62), trim)
		var crown_col := CYAN if index % 3 == 0 else (MAGENTA if index % 3 == 1 else TEAL)
		@warning_ignore("unused_variable")
		var crown := _box("HorizonCrown", Vector3(x, height + 4.88, z), Vector3(width * 0.56, 0.09, depth * 0.56), _glow_mat(crown_col, 1.1))
		var front_z := z + depth * 0.5 + 0.03
		var windows: Array[Vector3] = []
		var columns := maxi(2, int(width / 2.2))
		var rows := mini(10, int(height / 3.2))
		for row in range(rows):
			for col in range(columns):
				if rng.randf() > 0.30:
					var wx: float = x + (float(col) - float(columns - 1) * 0.5) * (width / float(columns))
					var wy := 3.6 + float(row) * (height - 5.6) / float(maxi(1, rows - 1))
					windows.append(Vector3(wx, wy, front_z))
		_add_window_multimesh("HorizonWindows", windows, Vector3(0.50, 0.30, 0.035), window_colors[index % window_colors.size()])

	# Distant moon
	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 0.5
	moon_mesh.height = 1.0
	moon_mesh.radial_segments = 32
	moon_mesh.rings = 20
	var moon := MeshInstance3D.new()
	moon.name = "CityMoon"
	moon.mesh = moon_mesh
	moon.position = Vector3(-4, 33, -126)
	moon.scale = Vector3(14.0, 14.0, 0.55)
	moon.material_override = _glow_mat(Color("#a882ff"), 1.05)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)

@warning_ignore("shadowed_variable_base_class")
func _add_window_multimesh(name: String, points: Array[Vector3], size: Vector3, material: Material) -> void:
	if points.is_empty():
		return
	var source := BoxMesh.new()
	source.size = size
	source.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = source
	multi.instance_count = points.size()
	for i in points.size():
		var t := Transform3D(Basis(), points[i])
		multi.set_instance_transform(i, t)
	var mm := MultiMeshInstance3D.new()
	mm.name = name
	mm.multimesh = multi
	add_child(mm)

# ---- Helpers ----

func _mat(color: Color, roughness: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if color.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.metallic = 0.0
	if emission != Color.BLACK:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 0.7
	return m

func _metal_mat(tint: Color, accent: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load("res://assets/textures/cyber_steel_albedo.png") as Texture2D
	material.albedo_color = tint
	material.roughness_texture = load("res://assets/textures/cyber_steel_roughness.png") as Texture2D
	material.normal_texture = load("res://assets/textures/cyber_steel_normal.png") as Texture2D
	material.normal_enabled = true
	material.normal_scale = 0.14
	material.metallic = 0.48
	material.roughness = 0.34
	material.metallic_specular = 0.75
	material.emission_enabled = true
	material.emission = accent.darkened(0.25)
	material.emission_energy_multiplier = 0.38
	return material

func _glow_mat(color: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.1
	m.metallic = 0.0
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _box(p_name: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.name = p_name
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = material
	add_child(inst)
	return inst

func _sphere(p_name: String, pos: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	var inst := MeshInstance3D.new()
	inst.name = p_name
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = material
	add_child(inst)
	return inst

func _cylinder(p_name: String, pos: Vector3, radius: float, height: float, material: Material, sides: int = 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	var inst := MeshInstance3D.new()
	inst.name = p_name
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = material
	add_child(inst)
	return inst
