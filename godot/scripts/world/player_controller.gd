extends CharacterBody3D
## Third-person movement for the leather corset gunslinger operator.
## Smooth acceleration/deceleration, camera-relative steering, and footstep dust.

const WALK_SPEED := 3.6
const RUN_SPEED := 6.8
const ACCELERATION := 14.0
const DECELERATION := 34.0
const JUMP_SPEED := 6.0
const GRAVITY := 34.0
const FALL_GRAVITY := 52.0
const TURN_SPEED := 10.0
const AIR_CONTROL := 4.0
const STEP_BOUNCE := 0.04
const WORLD_X_LIMIT := 140.0
const WORLD_Z_MIN := -220.0
const WORLD_Z_MAX := 90.0

var active := false
var character_model: CyberCharacter
var _step_clock := 0.0
var _run_dust: GPUParticles3D

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.82
	$CollisionShape3D.shape = capsule
	$CollisionShape3D.position = Vector3(0, 0.91, 0)
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(50.0)
	safe_margin = 0.025
	velocity = Vector3.ZERO
	rotation.y = PI  # Face -Z forward, matching the gunslinger model's default orientation
	character_model = CyberCharacter.new()
	character_model.name = "Gunslinger3D"
	character_model.archetype = "gunslinger"
	character_model.accent_color = Color("#41eaff")
	add_child(character_model)
	_add_contact_shadow()
	_build_run_dust()
	_add_gunslinger_rim_light()

func _add_contact_shadow() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.26
	mesh.bottom_radius = 0.32
	mesh.height = 0.012
	mesh.radial_segments = 20
	var shadow := MeshInstance3D.new()
	shadow.name = "GunslingerGroundShadow"
	shadow.mesh = mesh
	shadow.position.y = 0.015
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.02, 0.03, 0.06, 0.52)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = material
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)

func _add_gunslinger_rim_light() -> void:
	var rim := OmniLight3D.new()
	rim.name = "GunslingerCyanRim"
	rim.position = Vector3(0, 1.7, 1.2)
	rim.light_color = Color("#2eaaff")
	rim.light_energy = 1.05
	rim.omni_range = 4.5
	rim.shadow_enabled = false
	add_child(rim)

func _build_run_dust() -> void:
	_run_dust = GPUParticles3D.new()
	_run_dust.name = "GunslingerSprintSparks"
	_run_dust.amount = 16
	_run_dust.lifetime = 0.40
	_run_dust.emitting = false
	_run_dust.one_shot = true
	_run_dust.explosiveness = 0.85
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process_material.emission_sphere_radius = 0.14
	process_material.direction = Vector3(0, 0.5, 1)
	process_material.spread = 42.0
	process_material.initial_velocity_min = 0.8
	process_material.initial_velocity_max = 2.6
	process_material.gravity = Vector3(0, -2.0, 0)
	process_material.scale_min = 0.03
	process_material.scale_max = 0.07
	process_material.color = Color(0.20, 0.85, 1.0, 0.85)
	_run_dust.process_material = process_material
	var mesh := SphereMesh.new()
	mesh.radius = 0.03
	mesh.height = 0.06
	mesh.radial_segments = 6
	mesh.rings = 3
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#5eeaff")
	material.emission_enabled = true
	material.emission = Color("#2fd9f0")
	material.emission_energy_multiplier = 1.5
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = material
	_run_dust.draw_pass_1 = mesh
	_run_dust.position = Vector3(0, 0.16, 0.16)
	add_child(_run_dust)

func _physics_process(delta: float) -> void:
	if not active:
		velocity.x = move_toward(velocity.x, 0.0, DECELERATION * delta)
		velocity.z = move_toward(velocity.z, 0.0, DECELERATION * delta)
		if is_instance_valid(character_model):
			character_model.set_motion(Vector3.ZERO, false)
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

	# Apply air control when not on floor
	if not is_on_floor():
		rate = AIR_CONTROL

	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	# Gravity: stronger fall for weighty landing
	if velocity.y < 0:
		velocity.y -= FALL_GRAVITY * delta
	else:
		velocity.y -= GRAVITY * delta

	if is_on_floor():
		velocity.y = JUMP_SPEED if Input.is_action_just_pressed("jump") else -0.15

	# Smooth rotation toward movement direction (weighty turn, not snappy)
	if move_direction.length_squared() > 0.01:
		var target_angle := atan2(move_direction.x, move_direction.z)
		var current_angle := rotation.y
		rotation.y = lerp_angle(current_angle, target_angle, delta * TURN_SPEED)

	if is_instance_valid(character_model):
		# Drive animation speed by actual movement speed so feet don't slide
		var move_speed := velocity.length()
		var norm_speed := move_speed / speed
		character_model.set_motion(move_direction, sprinting)
		character_model.set_anim_speed(norm_speed * 0.9)

	# Run dust particles on footfalls (CyberCharacter handles body bob via bones)
	if move_direction.length_squared() > 0.04 and is_on_floor():
		_step_clock += delta
		if sprinting and _step_clock > 0.14 and is_instance_valid(_run_dust):
			_run_dust.restart()
			_step_clock = 0.0
	else:
		_step_clock = 0.0

	move_and_slide()
	global_position.x = clampf(global_position.x, -WORLD_X_LIMIT, WORLD_X_LIMIT)
	global_position.z = clampf(global_position.z, WORLD_Z_MIN, WORLD_Z_MAX)

func set_active(value: bool) -> void:
	active = value
	if not value:
		velocity.x = 0.0
		velocity.z = 0.0

@warning_ignore("unused_parameter")
func set_customization(new_outfit: String, primary: Color, accent: Color, new_head: String) -> void:
	if is_instance_valid(character_model):
		character_model.set_primary_color(primary)
		character_model.set_accent_color(accent)

func set_avatar_color(color: Color) -> void:
	if is_instance_valid(character_model):
		character_model.set_primary_color(color)
