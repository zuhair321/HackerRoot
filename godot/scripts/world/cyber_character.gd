extends CharacterBody3D
class_name CyberCharacter
## Rigged & animated 3D gunslinger character powered by waifu023.glb (leather corset gunslinger)
## with procedural catwalk body mechanics (hip sway, shoulder counter-rotation,
## spine bob), and smooth idle→walk→run transitions.

const CHARACTER_SCENE := "res://assets/models/gunslinger/source/waifu023.glb"

@export_enum("operator", "mentor", "security", "gunslinger") var archetype := "gunslinger"
@export var accent_color := Color("#41eaff")
@export var primary_color := Color("#1a1a2e")
@export var idle_anim := "Idle"
@export var walk_anim := "Walk"
@export var run_anim := "Run"
@export_range(0.5, 3.0, 0.1) var model_scale := 1.7
@export_range(-2.0, 2.0, 0.1) var model_vertical_offset := 1.2
@export_range(0.5, 3.0, 0.1) var anim_speed_multiplier := 1.0
@export_range(0.0, 0.5, 0.01) var hip_sway_amount := 0.06
@export_range(0.0, 0.5, 0.01) var shoulder_counter_amount := 0.04
@export_range(0.0, 0.2, 0.01) var spine_bob_amount := 0.03
@export_range(1.0, 30.0, 0.5) var body_mechanics_speed := 14.0

# Movement
const WALK_SPEED := 3.6
const RUN_SPEED := 6.8
const ACCELERATION := 14.0
const DECELERATION := 34.0
const JUMP_SPEED := 6.0
const GRAVITY := 34.0
const FALL_GRAVITY := 52.0
const TURN_SPEED := 10.0
const AIR_CONTROL := 4.0

var _moving := false
var _running := false
var active := false
var _current_anim := ""
var _model_root: Node3D
var _anim_player: AnimationPlayer
var _mat_main: StandardMaterial3D
var _mat_accent: StandardMaterial3D
var _mat_accent_dark: StandardMaterial3D
var _mat_black: StandardMaterial3D
var _mat_visor: StandardMaterial3D

# Catwalk mechanics state
var _step_clock := 0.0
var _body_offset_y := 0.0
var _hip_offset := 0.0
var _shoulder_offset := 0.0
var _spine_offset := 0.0

# Bone references for procedural mechanics
var _hip_bone: Node3D
var _spine_bone: Node3D
var _chest_bone: Node3D
var _left_shoulder: Node3D
var _right_shoulder: Node3D

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.82
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position = Vector3(0, 0.91, 0)
	add_child(collision)
	_build_model()
	add_to_group("player")

func _build_model() -> void:
	var packed := load(CHARACTER_SCENE) as PackedScene
	if not is_instance_valid(packed):
		push_error("Could not load character model: " + CHARACTER_SCENE)
		return
	_model_root = packed.instantiate() as Node3D
	_model_root.name = "GunslingerRig"
	_model_root.scale = Vector3.ONE * model_scale
	_model_root.position = Vector3(0, model_vertical_offset * model_scale, 0)
	add_child(_model_root)

	_init_materials()
	_apply_archetype_palette()
	_configure_meshes()
	_configure_animations()
	_configure_mechanics_bones()
	if _anim_player:
		_anim_player.play(idle_anim, 0.22)

func _init_materials() -> void:
	_mat_main = StandardMaterial3D.new()
	_mat_main.roughness = 0.62
	_mat_main.metallic = 0.18
	_mat_main.metallic_specular = 0.50

	_mat_accent = StandardMaterial3D.new()
	_mat_accent.roughness = 0.28
	_mat_accent.metallic = 0.55
	_mat_accent.metallic_specular = 0.72

	_mat_accent_dark = StandardMaterial3D.new()
	_mat_accent_dark.roughness = 0.48
	_mat_accent_dark.metallic = 0.50

	_mat_black = StandardMaterial3D.new()
	_mat_black.albedo_color = Color("#0a0c14")
	_mat_black.roughness = 0.55
	_mat_black.metallic = 0.25

	_mat_visor = StandardMaterial3D.new()
	_mat_visor.roughness = 0.10
	_mat_visor.metallic = 0.60
	_mat_visor.emission_enabled = true
	_mat_visor.emission_energy_multiplier = 1.6

func _apply_archetype_palette() -> void:
	if archetype == "gunslinger":
		_mat_main.albedo_color = primary_color
		_mat_accent.albedo_color = accent_color
		_mat_accent_dark.albedo_color = Color("#0f1220")
		_mat_visor.albedo_color = accent_color.lightened(0.30)
		_mat_visor.emission = accent_color
	elif archetype == "operator":
		_mat_main.albedo_color = Color("#1f283b")
		_mat_accent.albedo_color = primary_color
		_mat_accent_dark.albedo_color = Color("#121928")
		_mat_visor.albedo_color = accent_color.lightened(0.25)
		_mat_visor.emission = accent_color
	elif archetype == "mentor":
		_mat_main.albedo_color = Color("#1d2338")
		_mat_accent.albedo_color = Color("#54389e")
		_mat_accent_dark.albedo_color = Color("#34c9ba")
		_mat_visor.albedo_color = Color("#72f8ff")
		_mat_visor.emission = Color("#45e8ff")
	else:
		_mat_main.albedo_color = Color("#182030")
		_mat_main.metallic = 0.45
		_mat_main.roughness = 0.36
		_mat_accent.albedo_color = Color("#2e3b54")
		_mat_accent_dark.albedo_color = Color("#e8a230")
		_mat_visor.albedo_color = Color("#ffbe4f")
		_mat_visor.emission = Color("#ff9f24")

func _configure_meshes() -> void:
	for node in _model_root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if not is_instance_valid(mi.mesh):
			continue
		for s in range(mi.mesh.get_surface_count()):
			var src := mi.mesh.surface_get_material(s)
			var mat_name := src.resource_name if src else ""
			match mat_name:
				"Main", "Body", "Leather", "Corset", "Outfit", "Cloth":
					mi.set_surface_override_material(s, _mat_main)
				"Accent", "Trim", "Glow", "Signal", "Neon":
					mi.set_surface_override_material(s, _mat_accent)
				"Accent_Dark", "DarkTrim":
					mi.set_surface_override_material(s, _mat_accent_dark)
				"Black", "Dark", "Shadow":
					mi.set_surface_override_material(s, _mat_black)
				"Visor", "Glass", "Lens", "Eye", "HUD":
					mi.set_surface_override_material(s, _mat_visor)
				"Material", "Default":
					mi.set_surface_override_material(s, _mat_visor)

func _configure_animations() -> void:
	_anim_player = _model_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if not is_instance_valid(_anim_player):
		push_warning("Gunslinger model has no AnimationPlayer; motion will be static.")
		return
	for anim_name in _anim_player.get_animation_list():
		var anim := _anim_player.get_animation(anim_name)
		if is_instance_valid(anim):
			anim.loop_mode = Animation.LOOP_LINEAR

func _configure_mechanics_bones() -> void:
	_hip_bone = _find_bone(["Hips", "Hip", "Pelvis", "hips", "hip"])
	_spine_bone = _find_bone(["Spine", "Spine1", "spine", "Spine2"])
	_chest_bone = _find_bone(["Chest", "UpperChest", "chest", "Thorax"])
	_left_shoulder = _find_bone(["LeftShoulder", "LeftArm", "left_shoulder", "Left_Collar"])
	_right_shoulder = _find_bone(["RightShoulder", "RightArm", "right_shoulder", "Right_Collar"])

func _find_bone(names: Array[String]) -> Node3D:
	@warning_ignore("shadowed_variable_base_class")
	for name in names:
		var node := _model_root.get_node_or_null(name)
		if node is Node3D:
			return node
	return null

func _physics_process(delta: float) -> void:
	if not active:
		velocity.x = move_toward(velocity.x, 0.0, DECELERATION * delta)
		velocity.z = move_toward(velocity.z, 0.0, DECELERATION * delta)
		if is_instance_valid(_anim_player):
			_anim_player.play(idle_anim)
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera := get_viewport().get_camera_3d()
	var move_direction := Vector3(input.x, 0, -input.y)
	if is_instance_valid(camera):
		var camera_right := camera.global_basis.x
		var camera_forward := -camera.global_basis.z
		camera_right.y = 0
		camera_forward.y = 0
		camera_right = camera_right.normalized()
		camera_forward = camera_forward.normalized()
		move_direction = camera_right * input.x + camera_forward * -input.y
	move_direction = move_direction.normalized()
	var sprinting := Input.is_key_pressed(KEY_SHIFT)
	var speed := RUN_SPEED if sprinting else WALK_SPEED
	var target_velocity := move_direction * speed
	var rate := ACCELERATION if move_direction.length_squared() > 0.001 else DECELERATION

	if not is_on_floor():
		rate = AIR_CONTROL

	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	if velocity.y < 0:
		velocity.y -= FALL_GRAVITY * delta
	else:
		velocity.y -= GRAVITY * delta

	if is_on_floor():
		velocity.y = JUMP_SPEED if Input.is_action_just_pressed("jump") else -0.15

	if move_direction.length_squared() > 0.01:
		var target_angle := atan2(move_direction.x, move_direction.z)
		var current_angle := rotation.y
		rotation.y = lerp_angle(current_angle, target_angle, delta * TURN_SPEED)

	# Drive animation speed by actual movement speed
	var move_speed := velocity.length()
	var norm_speed := move_speed / speed
	if is_instance_valid(_anim_player):
		_anim_player.speed_scale = clampf(norm_speed * 0.9, 0.0, 2.0)
		if _moving:
			_anim_player.play(run_anim if _running else walk_anim, 0.10)
		else:
			if _anim_player:
				_anim_player.play(idle_anim, 0.22)

	# Procedural catwalk body mechanics
	_update_body_mechanics()

	move_and_slide()
	global_position.x = clampf(global_position.x, -36.0, 36.0)
	global_position.z = clampf(global_position.z, -31.0, 30.0)

	_moving = move_direction.length_squared() > 0.01
	_running = sprinting and _moving

func _update_body_mechanics() -> void:
	if not _moving:
		_step_clock += 0.05 * body_mechanics_speed
		_body_offset_y = sin(_step_clock) * 0.015
		_hip_offset = 0.0
		_shoulder_offset = 0.0
		_spine_offset = sin(_step_clock * 0.5) * 0.01
	else:
		_step_clock += 0.15 * body_mechanics_speed * (1.5 if _running else 1.0)
		var speed_mult := 1.0 if not _running else 1.6
		_body_offset_y = sin(_step_clock) * spine_bob_amount * speed_mult
		_hip_offset = sin(_step_clock * 2.0) * hip_sway_amount * speed_mult
		_shoulder_offset = sin(_step_clock * 2.0 + PI) * shoulder_counter_amount * speed_mult
		_spine_offset = sin(_step_clock) * 0.015 * speed_mult

	_apply_mechanics_to_bones()

func _apply_mechanics_to_bones() -> void:
	if is_instance_valid(_hip_bone):
		_hip_bone.position.x = _hip_offset
		_hip_bone.position.y = _body_offset_y
	if is_instance_valid(_spine_bone):
		_spine_bone.position.y = _body_offset_y * 0.6
		_spine_bone.position.z = _spine_offset * 0.3
	if is_instance_valid(_chest_bone):
		_chest_bone.position.y = _body_offset_y * 0.4
	if is_instance_valid(_left_shoulder):
		_left_shoulder.rotation.z = _shoulder_offset * 0.5
	if is_instance_valid(_right_shoulder):
		_right_shoulder.rotation.z = -_shoulder_offset * 0.5

func play_oneshot(anim_name: String) -> void:
	if is_instance_valid(_anim_player) and _anim_player.has_animation(anim_name):
		_current_anim = anim_name
		_anim_player.play(anim_name, 0.12)

func set_primary_color(color: Color) -> void:
	primary_color = color
	if is_instance_valid(_mat_main):
		_mat_main.albedo_color = color

func set_accent_color(color: Color) -> void:
	accent_color = color
	if is_instance_valid(_mat_visor):
		_mat_visor.albedo_color = color.lightened(0.30)
		_mat_visor.emission = color

func set_anim_speed(speed_multiplier: float) -> void:
	if not is_instance_valid(_anim_player):
		return
	var clamped := clampf(speed_multiplier, 0.0, 2.0)
	_anim_player.speed_scale = clamped * anim_speed_multiplier

func set_body_offset(offset: Vector3) -> void:
	if is_instance_valid(_model_root):
		_model_root.position = offset + Vector3(0, model_vertical_offset * model_scale, 0)

@warning_ignore("unused_parameter")
func set_customization(new_outfit: String, primary: Color, accent: Color, new_head: String) -> void:
	set_primary_color(primary)
	set_accent_color(accent)

func set_active(value: bool) -> void:
	active = value
