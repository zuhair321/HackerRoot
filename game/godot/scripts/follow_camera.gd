extends Node3D

@export var target: Node3D
@export var distance: float = 5.0
@export var height: float = 2.0
@export var smooth_speed: float = 0.1

func _ready():
	if not target:
		target = get_node_or_null("../Player")

func _process(_delta):
	if not target:
		return
	var desired_pos = target.global_position + Vector3(0, height, -distance)
	var ray_from = target.global_position + Vector3(0, height * 0.5, 0)
	var ray_to = desired_pos
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_from, ray_to)
	var result = space_state.intersect_ray(query)
	if result.has("collider"):
		desired_pos = result.position
	global_position = global_position.lerp(desired_pos, smooth_speed)
	look_at(target.global_position + Vector3(0, height * 0.5, 0), Vector3(0, 1, 0))
