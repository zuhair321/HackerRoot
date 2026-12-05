extends Camera3D
## Damped over-shoulder camera for the full 3D plaza and title tableau.

@export var follow_distance := 6.8
@export var pitch := 0.40
@export_range(34.0, 52.0, 0.5) var min_fov := 36.0
@export_range(34.0, 52.0, 0.5) var max_fov := 48.0
@export var damping := 18.0
@export var look_ahead := 1.7
@export_range(0.001, 0.008, 0.0001) var mouse_sensitivity := 0.0032
@export_range(0.15, 1.1, 0.01) var min_pitch := 0.18
@export_range(0.15, 1.1, 0.01) var max_pitch := 0.96

var target: CharacterBody3D
var focus_point := Vector3.ZERO
var yaw := 0.0
var fov_goal := 42.0

func _ready() -> void:
	process_priority = 100
	# Find the CyberCharacter player (added as child of HackerRoot by hub.gd)
	var player := get_parent().get_node_or_null("Player") as CharacterBody3D
	if is_instance_valid(player):
		target = player
	else:
		# Fallback: find any CharacterBody3D in the scene
		var chars := get_tree().get_nodes_in_group("player")
		if chars.size() > 0:
			target = chars[0] as CharacterBody3D
	fov = 42.0
	fov_goal = fov
	far = 450.0
	if is_instance_valid(target):
		focus_point = target.global_position + Vector3(0, 1.58, 0)
		global_position = target.global_position + Vector3(0, 3.35, follow_distance)
		look_at(focus_point + Vector3(0, 0.15, -look_ahead), Vector3.UP)

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		var owner := get_parent()
		var late_player := owner.get_node_or_null("Player") as CharacterBody3D
		if is_instance_valid(late_player):
			target = late_player
		else:
			var players := get_tree().get_nodes_in_group("player")
			if not players.is_empty():
				target = players[0] as CharacterBody3D
		if not is_instance_valid(target):
			return
		focus_point = target.global_position + Vector3(0.0, 1.58, 0.0)
	var root := target.get_parent()
	var menu := root.get("menu_screen") as Control
	var title_mode := not bool(target.get("active")) and is_instance_valid(menu) and menu.visible
	var blend := 1.0 - exp(-damping * delta)
	if title_mode:
		# Cinematic panorama: operator visible full-body in lower-right foreground, Academy & skyline clear of left menu.
		var title_focus := Vector3(-2.0, 3.6, -19.0)
		var title_camera := Vector3(2.4, 4.0, 13.5)
		focus_point = focus_point.lerp(title_focus, blend)
		global_position = global_position.lerp(title_camera, blend)
		look_at(focus_point, Vector3.UP)
		fov = lerpf(fov, 47.0, blend)
		return
	fov = lerpf(fov, fov_goal, blend)
	var player_position := target.global_position
	var planar_velocity := Vector3(target.velocity.x, 0, target.velocity.z)
	var forward := Vector3(sin(yaw), 0, -cos(yaw))
	var desired_focus := player_position + Vector3(0, 1.58, 0) + planar_velocity.limit_length(4.0) * 0.16
	focus_point = focus_point.lerp(desired_focus, blend)
	var height := tan(pitch) * follow_distance + 0.65
	var offset := Vector3(sin(yaw) * follow_distance, height, cos(yaw) * follow_distance)
	var desired_camera := player_position + offset
	var ray := PhysicsRayQueryParameters3D.create(player_position + Vector3(0, 1.35, 0), desired_camera)
	ray.exclude = [target.get_rid()]
	ray.collision_mask = 1
	var obstruction := get_world_3d().direct_space_state.intersect_ray(ray)
	if not obstruction.is_empty():
		desired_camera = obstruction.position + obstruction.normal * 0.35
	global_position = global_position.lerp(desired_camera, blend)
	var aim_point := focus_point + forward * look_ahead + Vector3(0, 0.48, 0)
	look_at(aim_point, Vector3.UP)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(target) or not bool(target.get("active")):
		return
	# Read motion before HUD Controls can mark it handled; captured mouse motion
	# is what drives the third-person camera in normal gameplay.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw = wrapf(yaw - event.relative.x * mouse_sensitivity, -PI, PI)
		# Screen Y grows downward: moving the mouse upward lowers the camera
		# pitch angle and therefore looks up, matching standard third-person controls.
		pitch = clampf(pitch + event.relative.y * mouse_sensitivity, min_pitch, max_pitch)
	elif event is InputEventMouseButton and event.pressed:
		# Re-capture after the OS releases the pointer (for example after alt-tab).
		# Consume this click so it does not accidentally activate a HUD control.
		if event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			fov_goal = clampf(fov_goal - 1.0, min_fov, max_fov)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			fov_goal = clampf(fov_goal + 1.0, min_fov, max_fov)
