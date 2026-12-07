extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const JUMP_SPEED := 7.2
const GRAVITY := 20.0
const WORLD_X_LIMIT := 140.0
const WORLD_Z_MIN := -220.0
const WORLD_Z_MAX := 90.0

var active := false
var outfit := "Street Runner"
var head_style := "Holo Visor"
var body_color := Color("#36c8c3")
var accent_color := Color("#bdff65")
var anim_time := 0.0
var visual_root: Node3D
var suit_material: StandardMaterial3D
var accent_materials: Array[StandardMaterial3D] = []
var head_parts: Dictionary = {}

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.31
	capsule.height = 1.55
	$CollisionShape3D.shape = capsule
	$CollisionShape3D.position.y = 0.78
	visual_root = Node3D.new()
	visual_root.name = "OperatorModel"
	add_child(visual_root)
	_build_model()
	set_customization(outfit, body_color, accent_color, head_style)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_model() -> void:
	var boot_mat := _mat(Color("#18243a"), 0.55)
	var trim_mat := _mat(Color("#53677d"), 0.5)
	var face_mat := _mat(Color("#d7a28f"), 0.78)
	var helmet_mat := _mat(Color("#172538"), 0.34)
	suit_material = _mat(body_color, 0.64)
	_add_box("LeftBoot", Vector3(-0.17,0.12,-0.05), Vector3(0.27,0.22,0.4), boot_mat)
	_add_box("RightBoot", Vector3(0.17,0.12,-0.05), Vector3(0.27,0.22,0.4), boot_mat)
	_add_box("LeftLeg", Vector3(-0.16,0.48,0), Vector3(0.25,0.55,0.28), trim_mat)
	_add_box("RightLeg", Vector3(0.16,0.48,0), Vector3(0.25,0.55,0.28), trim_mat)
	_add_capsule("Torso", Vector3(0,1.0,0), 0.39, 0.78, suit_material)
	_add_box("ChestPanel", Vector3(0,1.05,-0.34), Vector3(0.43,0.31,0.045), _mat(body_color.lightened(0.18),0.4))
	_add_box("ChestSignal", Vector3(0,1.03,-0.372), Vector3(0.22,0.07,0.025), _accent_mat())
	_add_capsule("LeftArm", Vector3(-0.48,1.02,0), 0.14, 0.68, suit_material)
	_add_capsule("RightArm", Vector3(0.48,1.02,0), 0.14, 0.68, suit_material)
	_add_box("Backpack", Vector3(0,1.0,0.37), Vector3(0.53,0.62,0.3), _mat(Color("#283d53"),0.68))
	_add_box("PackSignal", Vector3(0,1.02,0.535), Vector3(0.28,0.07,0.025), _accent_mat())
	_add_capsule("Neck", Vector3(0,1.48,0), 0.13, 0.23, face_mat)
	_add_sphere("Face", Vector3(0,1.74,-0.015), Vector3(0.27,0.31,0.25), face_mat)
	_add_sphere("Hair", Vector3(0,1.91,0.025), Vector3(0.285,0.18,0.27), _mat(Color("#201b2b"),0.88))
	var helmet := _add_sphere("Helmet", Vector3(0,1.78,0), Vector3(0.31,0.34,0.31), helmet_mat)
	var visor := _add_box("Visor", Vector3(0,1.78,-0.276), Vector3(0.43,0.13,0.04), _accent_mat())
	var hood := _add_sphere("Hood", Vector3(0,1.8,0.035), Vector3(0.36,0.42,0.34), _mat(Color("#45345f"),0.72))
	head_parts = {"Helmet":helmet,"Visor":visor,"Hair":visual_root.get_node("Hair"),"Face":visual_root.get_node("Face"),"Hood":hood}
	_add_box("LeftShoulder", Vector3(-0.41,1.29,0), Vector3(0.27,0.24,0.33), _mat(body_color.darkened(0.18),0.58))
	_add_box("RightShoulder", Vector3(0.41,1.29,0), Vector3(0.27,0.24,0.33), _mat(body_color.darkened(0.18),0.58))
	_add_box("WristLink", Vector3(0.51,0.83,-0.025), Vector3(0.17,0.12,0.2), _accent_mat())
	# Ground shadow is a transparent flat disk, giving the character a firm contact point.
	var shadow := _add_cylinder("GroundShadow", Vector3(0,0.015,0), 0.51, 0.018, _mat(Color(0.015,0.025,0.04,0.42),1.0))
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _add_box(label: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)
	return instance

func _add_sphere(label: String, pos: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 8
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	instance.material_override = material
	visual_root.add_child(instance)
	return instance

func _add_capsule(label: String, pos: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 4
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)
	return instance

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)
	return instance

func _mat(color: Color, roughness: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if color.a < 0.99: material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.metallic = 0.0
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = 0.7
	return material

func _accent_mat() -> StandardMaterial3D:
	var material := _mat(accent_color,0.35,accent_color)
	accent_materials.append(material)
	return material

func _physics_process(delta: float) -> void:
	if not active:
		velocity = Vector3.ZERO
		return
	var raw := Input.get_vector("move_left","move_right","move_forward","move_back")
	var direction := Vector3.ZERO
	if raw.length_squared() > 0.001:
		var camera := get_viewport().get_camera_3d()
		if is_instance_valid(camera):
			var camera_forward := -camera.global_basis.z
			var camera_right := camera.global_basis.x
			camera_forward.y = 0.0
			camera_right.y = 0.0
			camera_forward = camera_forward.normalized()
			camera_right = camera_right.normalized()
			direction = (camera_right * raw.x - camera_forward * raw.y).normalized()
		else:
			direction = Vector3(raw.x,0.0,raw.y).normalized()
	var speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_SPEED
		else:
			velocity.y = -0.1
	else:
		velocity.y -= GRAVITY * delta
	if direction.length_squared() > 0.01:
		anim_time += delta * (13.0 if speed == RUN_SPEED else 9.0)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(direction.x,direction.z), delta*10.0)
		visual_root.position.y = absf(sin(anim_time))*0.055
		visual_root.get_node("LeftLeg").rotation.x = sin(anim_time)*0.42
		visual_root.get_node("RightLeg").rotation.x = -sin(anim_time)*0.42
		visual_root.get_node("LeftArm").rotation.x = -sin(anim_time)*0.3
		visual_root.get_node("RightArm").rotation.x = sin(anim_time)*0.3
	else:
		visual_root.position.y = move_toward(visual_root.position.y,0.0,delta*0.3)
		for limb in ["LeftLeg","RightLeg","LeftArm","RightArm"]:
			var part := visual_root.get_node(limb) as MeshInstance3D
			part.rotation.x = move_toward(part.rotation.x,0.0,delta*2.5)
	move_and_slide()
	global_position.x = clampf(global_position.x,-WORLD_X_LIMIT,WORLD_X_LIMIT)
	global_position.z = clampf(global_position.z,WORLD_Z_MIN,WORLD_Z_MAX)

func set_active(value: bool) -> void:
	active = value
	if not value:
		velocity = Vector3.ZERO

func set_customization(new_outfit: String, primary: Color, accent: Color, new_head: String) -> void:
	outfit = new_outfit
	body_color = primary
	accent_color = accent
	head_style = new_head
	if not is_instance_valid(visual_root):
		return
	if is_instance_valid(suit_material):
		suit_material.albedo_color = primary
	for material in accent_materials:
		material.albedo_color = accent
		material.emission = accent
	if not head_parts.is_empty():
		head_parts["Helmet"].visible = new_head == "Holo Visor"
		head_parts["Visor"].visible = new_head == "Holo Visor"
		head_parts["Hair"].visible = new_head == "Street Hair"
		head_parts["Face"].visible = new_head == "Street Hair"
		head_parts["Hood"].visible = new_head == "Signal Hood"
	visual_root.scale = Vector3(1.18,1.18,1.18) if new_outfit == "Street Runner" else Vector3(1.24,1.22,1.2) if new_outfit == "Network Tech" else Vector3(1.1,1.24,1.14)

func set_avatar_color(color: Color) -> void:
	set_customization(outfit,color,accent_color,head_style)
