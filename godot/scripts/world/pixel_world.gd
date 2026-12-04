extends Node3D
## Builds the night-side Halden Plaza over the campaign's existing interaction hooks.

const TEX := {
	"asphalt": "res://assets/tiles/asphalt_16.png",
	"asphalt_variant": "res://assets/tiles/asphalt_variant_16.png",
	"concrete": "res://assets/tiles/concrete_plaza_16.png",
	"concrete_variant": "res://assets/tiles/concrete_variant_16.png",
	"grate": "res://assets/tiles/metal_grate_16.png",
	"facade": "res://assets/tiles/facade_16.png",
	"puddle": "res://assets/puddle_decal_32.png",
	"billboard": "res://assets/billboard_screen_64x48.png",
	"rain": "res://assets/rain_streak_4x16.png",
	"player": "res://assets/sprites/operator_sheet.png",
	"mara": "res://assets/sprites/mara_sheet.png",
	"security": "res://assets/sprites/security_sheet.png",
	"bush": "res://assets/foliage/bush_billboard_32.png",
}
const INK := Color("#0b1222")
const CYAN := Color("#52e8ff")
const TEAL := Color("#40d9c0")
const MAGENTA := Color("#ff65c8")
const AMBER := Color("#f3b65d")

var player: CharacterBody3D
var _materials: Dictionary = {}
var _world_labels: Array[Label3D] = []
var _motes: Array[MeshInstance3D] = []
var _mote_seeds: Array[float] = []
var _drone: Node3D
var _drone_home_y := 3.6
var _rain: GPUParticles3D
var _clock := 0.0

func _ready() -> void:
	call_deferred("_build_plaza")

func _process(delta: float) -> void:
	_clock += delta
	if is_instance_valid(_drone):
		_drone.position.y = _drone_home_y + sin(_clock * 1.4) * 0.24
		_drone.rotation.y += delta * 0.55
	if is_instance_valid(player):
		for i in _motes.size():
			var mote := _motes[i]
			@warning_ignore("shadowed_global_identifier")
			var seed := _mote_seeds[i]
			mote.position.y = 0.18 + fposmod(_clock * 0.36 + seed, 2.2)
			mote.position.x += sin(_clock * 0.5 + seed) * delta * 0.05
		if is_instance_valid(_rain):
			_rain.global_position = player.global_position + Vector3(0, 8, 0)
	var title_visible := false
	if is_instance_valid(player):
		var menu := get_parent().get("menu_screen") as Control
		title_visible = is_instance_valid(menu) and menu.visible
	for label in _world_labels:
		if is_instance_valid(label):
			var title_sign := label.name in ["HaldenSignText", "HaldenSignSubtext", "SOCSign", "NightMarketStallSign"]
			label.visible = (is_instance_valid(player) and bool(player.get("active"))) or (title_visible and title_sign)
	var root := get_parent()
	var interaction := root.get("interaction_label") as Label
	if is_instance_valid(interaction) and interaction.text.contains("MIRA"):
		interaction.text = interaction.text.replace("MIRA", "MARA")

func _build_plaza() -> void:
	var root := get_parent()
	player = root.get_node_or_null("Player") as CharacterBody3D
	_hide_legacy_world(root)
	_configure_night_lighting(root)
	_build_ground()
	_build_halden_hq()
	_build_security_annex()
	_build_distant_city()
	_build_terrace()
	_build_kiosk()
	_build_mara()
	_build_security_npcs()
	_build_drone()
	_build_hologram()
	_build_lamps()
	_build_vending_machine()
	_build_planters()
	_build_mission_beacon(root)
	_build_data_motes()
	_build_rain()
	set_process(true)

func _hide_legacy_world(root: Node) -> void:
	for child in root.get_children():
		if child == self or child.name in ["Player", "CanvasLayer", "WorldEnvironment", "DirectionalLight3D", "OmniLight3D"]:
			continue
		if child is Node3D:
			child.visible = false
		_disable_old_collisions(child)

func _disable_old_collisions(node: Node) -> void:
	if node is CollisionShape3D:
		(node as CollisionShape3D).disabled = true
	elif node is CollisionObject3D:
		(node as CollisionObject3D).collision_layer = 0
		(node as CollisionObject3D).collision_mask = 0
	for child in node.get_children():
		_disable_old_collisions(child)

func _configure_night_lighting(root: Node) -> void:
	var world_environment := root.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if is_instance_valid(world_environment) and is_instance_valid(world_environment.environment):
		var environment := world_environment.environment
		environment.background_mode = Environment.BG_SKY
		if is_instance_valid(environment.sky) and environment.sky.sky_material is ProceduralSkyMaterial:
			var sky := environment.sky.sky_material as ProceduralSkyMaterial
			sky.sky_top_color = Color("#0c1230")
			sky.sky_horizon_color = Color("#39345f")
			sky.ground_bottom_color = Color("#090f1d")
			sky.ground_horizon_color = Color("#30294d")
			sky.sun_angle_max = 4.0
			sky.use_debanding = true
		environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.ambient_light_color = Color("#727fb5")
		environment.ambient_light_energy = 0.72
		environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		environment.fog_enabled = true
		environment.fog_light_color = Color("#47416b")
		environment.fog_density = 0.0045
		environment.glow_enabled = true
		environment.glow_intensity = 0.72
		environment.glow_bloom = 0.10
		environment.ssao_enabled = false
		environment.ssil_enabled = false
		environment.ssr_enabled = false
		environment.volumetric_fog_enabled = false
	var moon := root.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if is_instance_valid(moon):
		moon.rotation_degrees = Vector3(-20, -26, 0)
		moon.light_color = Color("#9c9ddb")
		moon.light_energy = 0.66
		moon.shadow_enabled = true
		moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		moon.directional_shadow_max_distance = 34.0
		moon.light_angular_distance = 0.7
	var fill := root.get_node_or_null("OmniLight3D") as OmniLight3D
	if is_instance_valid(fill):
		fill.light_color = Color("#455b9a")
		fill.light_energy = 0.48
		fill.omni_range = 54.0

func _textured_material(key: String, texture_path: String, roughness: float = 0.58, metallic: float = 0.0, tint: Color = Color.WHITE) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(texture_path) as Texture2D
	material.albedo_color = tint
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.roughness = roughness
	material.metallic = metallic
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	material.uv1_scale = Vector3.ONE
	_materials[key] = material
	return material

func _glow_material(color: Color, energy: float = 1.2) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

@warning_ignore("shadowed_variable_base_class")
func _add_box(parent: Node3D, label: String, position: Vector3, size: Vector3, material: Material, solid: bool = false, casts_shadow: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.position = position
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		body.name = label + "Collision"
		body.position = position
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		add_child(body)
	return visual

@warning_ignore("shadowed_variable_base_class")
func _add_plane(parent: Node3D, label: String, position: Vector3, size: Vector2, material: Material, casts_shadow: bool = false) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.position = position
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(visual)
	return visual

@warning_ignore("shadowed_variable_base_class")
func _add_text(parent: Node3D, name: String, text: String, position: Vector3, font_size: int, color: Color, pixel_scale: float = 0.018) -> Label3D:
	var label := Label3D.new()
	label.name = name
	label.text = text
	label.position = position
	label.font_size = font_size
	label.pixel_size = pixel_scale
	label.modulate = color
	label.outline_size = 5
	label.outline_modulate = INK
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	parent.add_child(label)
	_world_labels.append(label)
	return label

@warning_ignore("shadowed_variable_base_class")
func _add_cylinder(parent: Node3D, name: String, position: Vector3, radius: float, height: float, material: Material, sides: int = 8, solid: bool = false) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	var visual := MeshInstance3D.new()
	visual.name = name
	visual.mesh = mesh
	visual.position = position
	visual.material_override = material
	parent.add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		body.position = position
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = radius
		cylinder.height = height
		shape.shape = cylinder
		body.add_child(shape)
		add_child(body)
	return visual

@warning_ignore("shadowed_variable_base_class")
func _make_sprite(parent: Node3D, name: String, texture_path: String, position: Vector3, tint: Color = Color.WHITE, scale_value: float = 0.016, row: int = 2, shadow: bool = true) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.name = name
	sprite.texture = load(texture_path) as Texture2D
	sprite.region_enabled = true
	sprite.region_rect = Rect2i(4 * 32, row * 48, 32, 48)
	sprite.pixel_size = scale_value
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = true
	sprite.modulate = tint
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.position = position
	parent.add_child(sprite)
	return sprite

@warning_ignore("shadowed_variable_base_class")
func _add_shadow(position: Vector3, radius: float = 0.35) -> void:
	var shadow := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.9
	mesh.bottom_radius = radius
	mesh.height = 0.008
	mesh.radial_segments = 12
	shadow.mesh = mesh
	shadow.position = position + Vector3(0, 0.012, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.008, 0.012, 0.028, 0.42)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = material
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)

func _build_ground() -> void:
	var asphalt := _textured_material("wet_asphalt", TEX.asphalt, 0.22, 0.28)
	var asphalt_variant := _textured_material("wet_asphalt_variant", TEX.asphalt_variant, 0.18, 0.32)
	var concrete := _textured_material("plaza_concrete", TEX.concrete, 0.5, 0.12)
	var concrete_variant := _textured_material("plaza_concrete_variant", TEX.concrete_variant, 0.46, 0.16)
	var grate := _textured_material("service_grate", TEX.grate, 0.34, 0.82)
	var metal := _textured_material("dark_metal", TEX.facade, 0.42, 0.58)
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(72, 0.16, 66)
	var ground := MeshInstance3D.new()
	ground.name = "WetAsphaltDistrictGround"
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.08, -5)
	ground.material_override = asphalt
	add_child(ground)
	var ground_body := StaticBody3D.new()
	ground_body.position = Vector3(0, -0.08, -5)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = ground_mesh.size
	ground_shape.shape = ground_box
	ground_body.add_child(ground_shape)
	add_child(ground_body)
	# Concrete panels make a legible route while continuous world UVs prevent tile seams.
	_add_plane(self, "PlazaMainWalk", Vector3(0, 0.004, -2.8), Vector2(9.4, 35), concrete)
	_add_plane(self, "HaldenForecourt", Vector3(0, 0.006, -0.8), Vector2(34, 13), concrete)
	_add_plane(self, "SecurityApproach", Vector3(-17.0, 0.005, -8.0), Vector2(10, 20), concrete)
	_add_plane(self, "AsphaltRepairPatchWest", Vector3(-20.5,0.003,8.0), Vector2(13,18), asphalt_variant)
	_add_plane(self, "ConcretePanelEast", Vector3(21.4,0.004,4.0), Vector2(10,15), concrete_variant)
	_add_plane(self, "ServiceGrating", Vector3(8.2, 0.009, 1.8), Vector2(3.5, 7.0), grate)
	# Pixel-segmented runway marks, circuit traces and the cable service trench.
	var cyan := _glow_material(Color("#248fa9"), 0.7)
	var teal := _glow_material(Color("#208d83"), 0.62)
	var amber := _glow_material(Color("#b36d3d"), 0.55)
	for side in [-1.0, 1.0]:
		_add_box(self, "PlazaLaneEdge", Vector3(side * 4.52, 0.018, -3.3), Vector3(0.035, 0.016, 26), cyan, false, false)
		_add_box(self, "CircuitTrace", Vector3(side * 2.8, 0.016, -4.0), Vector3(0.025, 0.012, 20), teal, false, false)
		for index in range(5):
			_add_box(self, "CircuitNode", Vector3(side * 2.8, 0.024, -12.0 + index * 3.4), Vector3(0.11, 0.018, 0.11), cyan, false, false)
	_add_box(self, "CableTrench", Vector3(-6.3, 0.017, -4.0), Vector3(0.92, 0.02, 22), metal, false, false)
	for index in range(12):
		_add_box(self, "TrenchRib", Vector3(-6.3, 0.032, -14.0 + index * 1.8), Vector3(0.96, 0.025, 0.065), grate, false, false)
	for side in [-1.0, 1.0]:
		for index in range(8):
			var x: float = side * (7.0 + float(index % 2) * 0.8)
			var z := 5.0 - float(index) * 2.2
			_add_box(self, "PaintedLaneTick", Vector3(x, 0.014, z), Vector3(0.08, 0.018, 0.74), amber, false, false)
	# Shallow puddles use transparent pixel decals over the reflective asphalt.
	var puddle := StandardMaterial3D.new()
	puddle.albedo_texture = load(TEX.puddle) as Texture2D
	puddle.albedo_color = Color(0.72, 0.88, 1.0, 0.78)
	puddle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puddle.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puddle.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	puddle.metallic = 0.35
	puddle.roughness = 0.13
	for puddle_data in [[Vector3(-3.6,0.014,5.8),Vector2(2.6,1.35)],[Vector3(4.5,0.015,1.4),Vector2(3.4,1.6)],[Vector3(-9.2,0.016,-5.2),Vector2(2.8,1.3)],[Vector3(11.8,0.013,-10.5),Vector2(3.8,1.8)],[Vector3(2.0,0.014,-14.0),Vector2(2.4,1.1)]]:
		_add_plane(self, "NeonReflectionPuddle", puddle_data[0], puddle_data[1], puddle)
	# Manhole is a polygonal metal cap with a readable ring and pixel bolts.
	var manhole := _add_cylinder(self, "ManholeCap", Vector3(-7.2,0.025,3.0), 0.72, 0.035, grate, 12, false)
	manhole.rotation.x = 0.0
	@warning_ignore("unused_variable")
	var rim := _add_cylinder(self, "ManholeRim", Vector3(-7.2,0.036,3.0), 0.8, 0.022, metal, 12, false)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		_add_box(self, "ManholeBolt", Vector3(-7.2 + cos(angle) * 0.59, 0.05, 3.0 + sin(angle) * 0.59), Vector3(0.07,0.025,0.07), amber, false, false)
	# Thin service barriers add scale to the perimeter without blocking the route.
	for side in [-1.0,1.0]:
		_add_box(self, "PlazaBoundaryRail", Vector3(side*25,0.42,-7), Vector3(0.16,0.84,35), metal, true)

func _build_halden_hq() -> void:
	var first_hq_child := get_child_count()
	var facade := _textured_material("facade", TEX.facade, 0.38, 0.44)
	var metal := _textured_material("hq_metal", TEX.grate, 0.4, 0.7)
	var shell := _add_box(self, "HaldenLogisticsHQ", Vector3(0,8.4,-18.5), Vector3(26,16.8,8.2), facade, true)
	shell.material_override = facade
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Recessed vertical ribs, roof fins and antenna masts break the large silhouette.
	for x in [-11.5,-8.0,-4.0,0.0,4.0,8.0,11.5]:
		_add_box(self, "HQFacadeRib", Vector3(x,8.6,-14.28), Vector3(0.20,16.0,0.18), metal, false)
	@warning_ignore("shadowed_global_identifier")
	for floor in range(1,6):
		var y := float(floor) * 2.75
		_add_box(self, "HQFloorBand", Vector3(0,y,-14.17), Vector3(25.6,0.13,0.22), metal, false)
	for x in [-8.8,-5.2,5.2,8.8]:
		_add_box(self, "HQWindowStack", Vector3(x,8.5,-14.24), Vector3(2.35,11.4,0.12), facade, false, false)
	# The lower glass hall exposes lit, textural server racks through the facade.
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12,0.34,0.49,0.58)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.52
	glass.roughness = 0.16
	glass.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	glass.emission_enabled = true
	glass.emission = Color("#10283b")
	glass.emission_energy_multiplier = 0.45
	_add_box(self, "HQServerHallGlass", Vector3(0,2.35,-14.20), Vector3(13.2,4.0,0.07), glass, false, false)
	var rack_mat := _textured_material("racks", TEX.facade, 0.26, 0.52, Color("#8b9db2"))
	for index in range(5):
		var x := -5.2 + float(index) * 2.6
		_add_box(self, "VisibleServerRack", Vector3(x,2.1,-14.65), Vector3(1.05,3.25,0.72), rack_mat, false, false)
		_add_box(self, "RackTelemetry", Vector3(x-0.32,2.25,-15.02), Vector3(0.07,2.65,0.025), _glow_material(CYAN if index%2==0 else MAGENTA,0.8), false, false)
		for shelf in range(4):
			_add_box(self, "RackStatusPixel", Vector3(x+0.19,0.95+float(shelf)*0.66,-15.035), Vector3(0.11,0.06,0.025), _glow_material(TEAL if shelf%2==0 else AMBER,0.65), false, false)
	# Entrance portal, canopy and access-control lanes.
	_add_box(self, "HQEntryCanopy", Vector3(0,4.65,-13.25), Vector3(10.6,0.52,2.8), metal, false)
	_add_box(self, "HQCanopyLight", Vector3(0,4.37,-12.2), Vector3(9.8,0.045,0.08), _glow_material(CYAN,1.4), false, false)
	_add_box(self, "HQEntryDoor", Vector3(0,2.05,-14.05), Vector3(3.2,3.8,0.09), glass, false, false)
	for side in [-1.0,1.0]:
		_add_box(self, "HQPortalPillar", Vector3(side*5.4,2.45,-13.8), Vector3(0.55,4.8,0.65), metal, true)
		_add_box(self, "HQPortalLight", Vector3(side*5.4,3.2,-13.42), Vector3(0.10,2.3,0.035), _glow_material(TEAL,1.0), false, false)
	for index in range(3):
		var x := -3.2 + float(index)*3.2
		_add_box(self, "SecurityTurnstile", Vector3(x,0.62,-11.9), Vector3(0.42,1.24,0.42), metal, true)
		_add_box(self, "TurnstileStatus", Vector3(x,1.24,-11.67), Vector3(0.19,0.10,0.08), _glow_material(CYAN if index!=1 else AMBER,1.1), false, false)
	# Pixel-lit corporate sign; labels are hidden behind the title/creation glass.
	_add_box(self, "HaldenSignBackplate", Vector3(0,8.6,-13.96), Vector3(17.4,1.8,0.3), metal, false)
	_add_box(self, "HaldenSignNeonRule", Vector3(0,7.75,-13.76), Vector3(16.0,0.07,0.045), _glow_material(MAGENTA,1.2), false, false)
	_add_text(self, "HaldenSignText", "HALDEN LOGISTICS", Vector3(0,8.34,-13.72), 76, CYAN, 0.012)
	_add_text(self, "HaldenSignSubtext", "GLOBAL FREIGHT // SECURE SYSTEMS", Vector3(0,7.98,-13.70), 28, AMBER, 0.010)
	_add_box(self, "HQEntryNameplate", Vector3(0,4.00,-14.02), Vector3(7.8,0.62,0.18), metal, false)
	_add_text(self, "HQEntryNameplateText", "HALDEN LOGISTICS", Vector3(0,3.84,-13.89), 48, CYAN, 0.012)
	# Roof equipment: antenna dishes, sensor mast and rooftop red-warning pixels.
	for x in [-8.8,8.8]:
		_add_cylinder(self, "RoofAntennaMast", Vector3(x,18.7,-18.5), 0.08, 3.8, metal, 6, false)
		_add_box(self, "RoofAntennaCrossbar", Vector3(x,19.5,-18.5), Vector3(1.5,0.08,0.10), metal, false, false)
	_add_cylinder(self, "RoofDishStem", Vector3(4.0,17.8,-18.5), 0.1, 1.8, metal, 6, false)
	var dish := _add_cylinder(self, "RoofDish", Vector3(4.0,18.9,-18.5), 0.72, 0.16, metal, 12, false)
	dish.rotation.x = deg_to_rad(28)
	_add_box(self, "RoofBeacon", Vector3(0,17.1,-14.3), Vector3(0.24,0.32,0.24), _glow_material(AMBER,1.1), false, false)
	# Side wings make the tower feel like a campus, not a floating slab.
	for side in [-1.0,1.0]:
		_add_box(self, "HQSideWing", Vector3(side*20.2,4.8,-18.1), Vector3(5.2,9.6,7.4), facade, true)
		@warning_ignore("shadowed_global_identifier")
		for floor in range(1,4):
			_add_box(self, "WingLitWindow", Vector3(side*20.2,1.0+float(floor)*2.15,-14.29), Vector3(3.8,1.05,0.06), facade, false, false)
	# Security cameras sit on the front corners and pivot downward toward the plaza.
	for x in [-12.4,12.4]:
		_add_box(self, "SecurityCameraBracket", Vector3(x,10.2,-13.82), Vector3(0.72,0.16,0.65), metal, false, false)
		_add_box(self, "SecurityCameraBody", Vector3(x,9.85,-13.56), Vector3(0.38,0.30,0.58), metal, false, false)
		_add_box(self, "SecurityCameraLens", Vector3(x,9.85,-13.24), Vector3(0.16,0.13,0.035), _glow_material(MAGENTA,0.9), false, false)
	# A soft entrance pool keeps the facade legible in the dark palette.
	var entry_light := OmniLight3D.new()
	entry_light.position = Vector3(0,3.6,-11.5)
	entry_light.light_color = Color("#50d9eb")
	entry_light.light_energy = 2.2
	entry_light.omni_range = 12.0
	entry_light.shadow_enabled = false
	add_child(entry_light)
	# Move the complete campus forward so its entrance reads in the 10-unit game camera.
	for child_index in range(first_hq_child,get_child_count()):
		var piece := get_child(child_index) as Node3D
		if is_instance_valid(piece):
			piece.position.z += 10.0

func _build_security_annex() -> void:
	var first_annex_child := get_child_count()
	var facade := _textured_material("soc_facade", TEX.facade, 0.4, 0.5)
	var metal := _textured_material("soc_metal", TEX.grate, 0.36, 0.72)
	_add_box(self, "SOCAnnex", Vector3(-18.0,4.3,-15.7), Vector3(10.8,8.6,8.0), facade, true)
	_add_box(self, "SOCFrontGlass", Vector3(-18,3.0,-11.62), Vector3(7.8,3.4,0.09), _textured_material("soc_glass",TEX.asphalt,0.18,0.64,Color("#4b9bab")), false, false)
	for index in range(4):
		var x := -20.8 + float(index)*1.85
		_add_box(self, "SOCDisplay", Vector3(x,3.0,-11.74), Vector3(1.45,2.2,0.04), _textured_material("soc_screen_%d"%index,TEX.billboard,0.12,0.12), false, false)
		_add_box(self, "SOCScreenGlow", Vector3(x,4.02,-11.78), Vector3(0.92,0.04,0.025), _glow_material(CYAN if index%2==0 else MAGENTA,0.75), false, false)
	_add_text(self, "SOCSign", "SECURITY OPERATIONS", Vector3(-18,2.4,-11.5), 30, TEAL, 0.009)
	_add_box(self, "SOCRoofVent", Vector3(-18,9.0,-15.8), Vector3(3.4,0.55,2.3), metal, false)
	for x in [-19.4,-17.9,-16.4]:
		_add_box(self, "SOCVentSlat", Vector3(x,9.32,-14.65), Vector3(0.14,0.08,1.4), metal, false, false)
	for child_index in range(first_annex_child,get_child_count()):
		var piece := get_child(child_index) as Node3D
		if is_instance_valid(piece):
			piece.position.z += 2.0

func _build_distant_city() -> void:
	var facade := _textured_material("distant_facade",TEX.facade,0.48,0.36,Color("#8c83ae"))
	var metal := _textured_material("distant_roof_metal",TEX.grate,0.42,0.62)
	var index := 0
	for tower_data in [[-28.0,20.0,-23.0,8.0],[28.0,24.0,-24.0,9.5],[-22.0,17.0,-34.0,7.0],[22.0,19.0,-35.0,7.5]]:
		var x: float = tower_data[0]
		var height: float = tower_data[1]
		var z: float = tower_data[2]
		var width: float = tower_data[3]
		_add_box(self,"CitySilhouetteTower",Vector3(x,height*0.5,z),Vector3(width,height,6.8),facade,false,false)
		_add_box(self,"CityTowerCrown",Vector3(x,height+0.32,z),Vector3(width+0.35,0.64,7.1),metal,false,false)
		_add_box(self,"CityTowerSignal",Vector3(x+width*0.28,height*0.55,z+3.45),Vector3(0.08,height*0.58,0.035),_glow_material(CYAN if index%2==0 else MAGENTA,0.38),false,false)
		_add_cylinder(self,"CityAntenna",Vector3(x-width*0.25,height+2.1,z),0.045,3.6,metal,6,false)
		index += 1

func _build_terrace() -> void:
	var metal := _textured_material("terrace_metal", TEX.grate, 0.4, 0.65)
	var concrete := _textured_material("terrace_concrete", TEX.concrete, 0.5, 0.18)
	_add_box(self, "RaisedTerrace", Vector3(11.2,0.55,-6.0), Vector3(12.0,1.1,8.0), concrete, true)
	_add_box(self, "TerraceFrontTrim", Vector3(11.2,0.48,-1.94), Vector3(12.0,0.17,0.16), metal, false, false)
	_add_box(self, "TerraceNeonEdge", Vector3(11.2,1.08,-1.86), Vector3(11.8,0.045,0.05), _glow_material(CYAN,0.9), false, false)
	# Invisible wedge collision underneath the visible stair treads keeps every rise walkable.
	var stair_body := StaticBody3D.new()
	stair_body.name = "TerraceStairRampCollision"
	stair_body.position = Vector3(10.6,0.55,-5.38)
	var stair_shape := CollisionShape3D.new()
	var wedge := ConvexPolygonShape3D.new()
	wedge.points = PackedVector3Array([
		Vector3(-2.45,-0.56,-2.48), Vector3(2.45,-0.56,-2.48),
		Vector3(-2.45,-0.56,2.48), Vector3(2.45,-0.56,2.48),
		Vector3(-2.45,0.55,-2.48), Vector3(2.45,0.55,-2.48),
		Vector3(-2.45,-0.54,2.48), Vector3(2.45,-0.54,2.48)
	])
	stair_shape.shape = wedge
	stair_body.add_child(stair_shape)
	add_child(stair_body)
	for index in range(6):
		var y := 0.16 * float(index+1)
		var z := -3.55 - 0.62 * float(index)
		_add_box(self, "TerraceStep", Vector3(10.6,y*0.5,z), Vector3(4.8,y,0.72), concrete, false)
		_add_box(self, "StepPixelEdge", Vector3(10.6,y+0.018,z-0.32), Vector3(4.72,0.035,0.045), _glow_material(TEAL,0.82), false, false)
	# A 12-degree ramp beside the steps gives the route an accessible alternative.
	var ramp := _add_box(self, "TerraceRamp", Vector3(15.9,0.55,-5.4), Vector3(2.1,0.18,5.0), concrete, true)
	ramp.rotation.x = deg_to_rad(12.4)
	var ramp_body := get_node_or_null("TerraceRampCollision") as StaticBody3D
	if is_instance_valid(ramp_body):
		ramp_body.rotation.x = ramp.rotation.x
	_add_box(self, "RampSideRailL", Vector3(14.78,0.62,-5.45), Vector3(0.12,0.92,5.1), metal, false)
	_add_box(self, "RampSideRailR", Vector3(17.02,0.62,-5.45), Vector3(0.12,0.92,5.1), metal, false)
	_add_box(self, "TerraceConsole", Vector3(11.7,1.45,-5.9), Vector3(3.2,1.8,0.8), metal, false)
	_add_box(self, "TerraceConsoleScreen", Vector3(11.7,1.65,-5.46), Vector3(2.2,0.72,0.035), _textured_material("terrace_screen",TEX.billboard,0.14,0.05), false, false)

func _build_kiosk() -> void:
	var metal := _textured_material("kiosk_metal", TEX.facade, 0.32, 0.68)
	_add_box(self, "StreetTerminalBase", Vector3(-2.8,0.92,3.6), Vector3(1.12,1.82,0.82), metal, true)
	_add_box(self, "StreetTerminalShoulder", Vector3(-2.8,1.99,3.57), Vector3(1.34,0.32,0.95), metal, false)
	_add_box(self, "StreetTerminalBezel", Vector3(-2.8,2.34,4.00), Vector3(1.04,0.78,0.12), metal, false)
	_add_box(self, "StreetTerminalScreen", Vector3(-2.8,2.34,4.075), Vector3(0.83,0.57,0.03), _textured_material("terminal_screen",TEX.billboard,0.13,0.08), false, false)
	_add_box(self, "KioskStatusBar", Vector3(-2.8,1.89,4.075), Vector3(0.78,0.045,0.035), _glow_material(TEAL,0.95), false, false)
	_add_box(self, "KioskFootPlate", Vector3(-2.8,0.10,3.6), Vector3(1.5,0.20,1.08), metal, false)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-2.8,2.3,4.7)
	lamp.light_color = Color("#35cad9")
	lamp.light_energy = 0.65
	lamp.omni_range = 3.8
	add_child(lamp)

func _build_mara() -> void:
	var mara := Node3D.new()
	mara.name = "MaraMentor"
	mara.position = Vector3(3.5,0,4.0)
	add_child(mara)
	_add_shadow(Vector3(3.5,0,4.0),0.38)
	_make_sprite(mara,"MaraPixelSprite",TEX.mara,Vector3(0,0.64,0),Color.WHITE,0.04,2,true)
	_add_box(mara,"MaraSignalBadge",Vector3(0.14,0.78,-0.015),Vector3(0.07,0.12,0.035),_glow_material(AMBER,0.7),false,false)
	_add_text(mara,"MaraNameTag","MARA // MENTOR",Vector3(0,1.42,0),30,TEAL,0.010)

func _build_security_npcs() -> void:
	for npc_data in [[Vector3(-10.6,0,-5.6),"WestCheckpointGuard"],[Vector3(15.5,1.1,-5.8),"TerraceGuard"]]:
		var npc := Node3D.new()
		npc.name = npc_data[1]
		npc.position = npc_data[0]
		add_child(npc)
		_make_sprite(npc,"SecurityPixelSprite",TEX.security,Vector3(0,0.64,0),Color.WHITE,0.04,2,true)
		_add_shadow(npc.global_position,0.36)
	_add_text(self,"GuardMarker","ACCESS CONTROL",Vector3(-10.6,1.58,-5.6),26,AMBER,0.009)

func _build_drone() -> void:
	_drone = Node3D.new()
	_drone.name = "HaldenInspectionDrone"
	_drone.position = Vector3(-7.2,3.6,-5.2)
	_drone_home_y = _drone.position.y
	add_child(_drone)
	var metal := _textured_material("drone_metal",TEX.grate,0.34,0.72)
	_add_box(_drone,"DroneCore",Vector3.ZERO,Vector3(0.92,0.36,0.64),metal,false)
	_add_box(_drone,"DroneSensor",Vector3(0,0.04,0.34),Vector3(0.34,0.17,0.06),_glow_material(CYAN,1.2),false,false)
	for side in [-1.0,1.0]:
		for fore in [-1.0,1.0]:
			var arm := _add_box(_drone,"DroneArm",Vector3(side*0.68,0.05,fore*0.47),Vector3(0.56,0.07,0.11),metal,false,false)
			arm.rotation.y = deg_to_rad(side*fore*28.0)
			var rotor := _add_cylinder(_drone,"DroneRotor",Vector3(side*0.99,0.12,fore*0.72),0.34,0.045,_glow_material(Color("#6656a9"),0.55),8,false)
			rotor.rotation.x = deg_to_rad(90)
			_add_box(_drone,"DroneNavPixel",Vector3(side*0.54,-0.14,fore*0.37),Vector3(0.12,0.08,0.12),_glow_material(AMBER if side>0 else MAGENTA,0.9),false,false)
	var drone_light := OmniLight3D.new()
	drone_light.position = Vector3(0,-0.32,0)
	drone_light.light_color = Color("#48d9ed")
	drone_light.light_energy = 1.0
	drone_light.omni_range = 4.2
	_drone.add_child(drone_light)

func _build_hologram() -> void:
	var frame := _textured_material("holo_frame",TEX.grate,0.34,0.75)
	_add_box(self,"HoloBillboardBase",Vector3(7.4,0.78,3.0),Vector3(1.3,1.56,1.05),frame,true)
	_add_box(self,"HoloBillboardFrame",Vector3(7.4,4.25,3.0),Vector3(0.24,7.2,0.28),frame,false)
	_add_box(self,"HoloBillboardTop",Vector3(7.4,7.8,3.0),Vector3(8.2,0.26,0.5),frame,false)
	_add_box(self,"HoloBillboardBottom",Vector3(7.4,0.72,3.0),Vector3(8.2,0.24,0.5),frame,false)
	_add_box(self,"HoloBillboardLeft",Vector3(3.45,4.25,3.0),Vector3(0.24,7.0,0.5),frame,false)
	_add_box(self,"HoloBillboardRight",Vector3(11.35,4.25,3.0),Vector3(0.24,7.0,0.5),frame,false)
	var holo := _make_sprite(self,"HoloDataScreen",TEX.billboard,Vector3(7.4,4.2,3.34),Color(0.42,0.95,1.0,0.88),0.088,2,false)
	holo.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	holo.region_enabled = false
	holo.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	holo.shaded = false
	_add_box(self,"HoloProjectorGlow",Vector3(7.4,1.25,3.0),Vector3(1.2,0.08,0.8),_glow_material(CYAN,0.8),false,false)
	var projector_light := OmniLight3D.new()
	projector_light.position = Vector3(7.4,2.0,1.6)
	projector_light.light_color = Color("#4b8cff")
	projector_light.light_energy = 1.1
	projector_light.omni_range = 5.5
	add_child(projector_light)

func _build_lamps() -> void:
	var metal := _textured_material("lamp_metal",TEX.grate,0.42,0.65)
	@warning_ignore("shadowed_variable_base_class")
	for position in [Vector3(-9,0,0.0),Vector3(9,0,0.0),Vector3(-14,0,-8.8),Vector3(14,0,-8.8)]:
		_add_cylinder(self,"StreetLampPole",position+Vector3(0,2.75,0),0.12,5.5,metal,8,false)
		_add_box(self,"StreetLampArm",position+Vector3(0.38,5.43,-0.22),Vector3(1.1,0.14,0.18),metal,false)
		_add_box(self,"StreetLampHead",position+Vector3(0.70,5.28,-0.22),Vector3(0.82,0.18,0.48),metal,false)
		_add_box(self,"StreetLampLens",position+Vector3(0.70,5.17,-0.22),Vector3(0.72,0.035,0.38),_glow_material(Color("#d39cff"),0.82),false,false)
		var lamp := SpotLight3D.new()
		lamp.position = position + Vector3(0.70,5.17,-0.22)
		lamp.rotation_degrees = Vector3(-90,0,0)
		lamp.light_color = Color("#8c73c6")
		lamp.light_energy = 1.25
		lamp.spot_range = 9.0
		lamp.spot_angle = 42.0
		lamp.shadow_enabled = false
		add_child(lamp)

func _build_vending_machine() -> void:
	var metal := _textured_material("vending_metal",TEX.facade,0.33,0.62)
	var pos := Vector3(-8.4,0,2.1)
	_add_box(self,"NightMarketVendingMachine",pos+Vector3(0,1.2,0),Vector3(1.48,2.4,0.92),metal,true)
	_add_box(self,"VendingMachineScreen",pos+Vector3(0,1.63,0.48),Vector3(0.98,0.78,0.035),_textured_material("vending_screen",TEX.billboard,0.13,0.08),false,false)
	_add_box(self,"VendingMachineHeader",pos+Vector3(0,2.18,0.49),Vector3(0.9,0.05,0.035),_glow_material(MAGENTA,0.85),false,false)
	_add_box(self,"VendingMachineDispense",pos+Vector3(0,0.66,0.49),Vector3(0.88,0.25,0.035),metal,false,false)
	_add_text(self,"NightMarketLabel","NIGHT MARKET",pos+Vector3(0,2.63,0),25,AMBER,0.009)
	for side in [-1.0,1.0]:
		_add_box(self,"VendingStatusPixel",pos+Vector3(side*0.56,0.58,0.50),Vector3(0.08,0.08,0.04),_glow_material(TEAL,0.7),false,false)
	var market := Vector3(-13.2,0,0.6)
	_add_box(self,"NightMarketCounter",market+Vector3(0,0.72,0),Vector3(3.2,1.44,1.4),metal,true)
	_add_box(self,"NightMarketCounterTop",market+Vector3(0,1.48,0),Vector3(3.6,0.12,1.65),_textured_material("market_counter",TEX.grate,0.38,0.58),false)
	_add_box(self,"NightMarketCanopy",market+Vector3(0,3.18,-0.08),Vector3(4.0,0.20,2.05),_textured_material("market_canopy",TEX.facade,0.4,0.52),false)
	for x in [-1.7,1.7]:
		_add_box(self,"NightMarketPost",market+Vector3(x,2.34,-0.05),Vector3(0.14,1.72,0.14),metal,false)
	_add_box(self,"MarketNeonEdge",market+Vector3(0,3.04,0.96),Vector3(3.7,0.05,0.06),_glow_material(MAGENTA,0.95),false,false)
	_add_text(self,"NightMarketStallSign","NIGHT MARKET // OPEN",market+Vector3(0,2.62,1.0),30,AMBER,0.009)
	_add_box(self,"MarketHoloMenu",market+Vector3(0,2.02,0.9),Vector3(1.65,0.82,0.05),_textured_material("market_menu",TEX.billboard,0.12,0.04),false,false)

func _build_planters() -> void:
	var metal := _textured_material("planter_metal",TEX.grate,0.48,0.58)
	@warning_ignore("shadowed_variable_base_class")
	for position in [Vector3(-10.8,0,2.2),Vector3(10.6,0,-1.0),Vector3(-20.8,0,-9.5)]:
		_add_box(self,"AccentPlanter",position+Vector3(0,0.38,0),Vector3(2.5,0.76,1.6),metal,false)
		for bush_index in range(3):
			var x := -0.75 + float(bush_index)*0.75
			var sprite := Sprite3D.new()
			sprite.name = "SparsePurplePlanterFoliage"
			sprite.texture = load(TEX.bush) as Texture2D
			sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			sprite.shaded = true
			sprite.modulate = Color("#987eb8")
			sprite.pixel_size = 0.030
			sprite.position = position + Vector3(x,1.0,0)
			add_child(sprite)

func _build_mission_beacon(root: Node) -> void:
	var beacon := Node3D.new()
	beacon.name = "MissionBeaconHalden"
	beacon.position = Vector3(0,0,1.3)
	add_child(beacon)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.72
	ring_mesh.outer_radius = 0.82
	ring_mesh.rings = 3
	ring_mesh.ring_segments = 16
	var ring := MeshInstance3D.new()
	ring.name = "BeaconRing"
	ring.mesh = ring_mesh
	ring.position.y = 0.05
	ring.material_override = _glow_material(TEAL,0.75)
	beacon.add_child(ring)
	_add_box(beacon,"BeaconColumn",Vector3(0,1.3,0),Vector3(0.07,2.6,0.07),_glow_material(CYAN,0.74),false,false)
	_add_box(beacon,"BeaconCap",Vector3(0,2.68,0),Vector3(0.28,0.24,0.28),_glow_material(AMBER,0.9),false,false)
	# Keep campaign callbacks attached to their original marker reference.
	if root.get("marker") != null:
		var legacy_marker := root.get("marker") as Node3D
		if is_instance_valid(legacy_marker):
			legacy_marker.visible = false

func _build_data_motes() -> void:
	var cube := BoxMesh.new()
	cube.size = Vector3(0.055,0.055,0.055)
	var material := _glow_material(Color("#45e9f3"),1.5)
	for index in range(18):
		var mote := MeshInstance3D.new()
		mote.name = "FloatingDataMote"
		mote.mesh = cube
		mote.material_override = material
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		@warning_ignore("shadowed_global_identifier")
		var seed := float(index)*0.47
		@warning_ignore("integer_division")
		mote.position = Vector3(-10.0+float(index%6)*4.0,0.2+float(index%5)*0.22,-14.0+float(index/6)*7.0)
		add_child(mote)
		_motes.append(mote)
		_mote_seeds.append(seed)

func _build_rain() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "NeonRain"
	_rain.amount = 220
	_rain.lifetime = 1.7
	_rain.explosiveness = 0.0
	_rain.randomness = 0.9
	_rain.emitting = true
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(25,7,24)
	process_material.direction = Vector3(0.04,-1.0,0.02)
	process_material.spread = 5.0
	process_material.initial_velocity_min = 8.5
	process_material.initial_velocity_max = 12.0
	process_material.gravity = Vector3(0,-1.4,0)
	process_material.scale_min = 0.8
	process_material.scale_max = 1.2
	_rain.process_material = process_material
	var quad := QuadMesh.new()
	quad.size = Vector2(0.025,0.23)
	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_texture = load(TEX.rain) as Texture2D
	rain_material.albedo_color = Color(0.55,0.85,1.0,0.6)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	rain_material.alpha_scissor_threshold = 0.35
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	rain_material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad.material = rain_material
	_rain.draw_pass_1 = quad
	_rain.position = Vector3(0,8,0)
	add_child(_rain)
