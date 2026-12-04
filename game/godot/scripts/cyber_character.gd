extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

var velocity: Vector3 = Vector3.ZERO
var camera_pivot: Node3D
var anim_player: AnimationPlayer
var skeleton: Skeleton3D
var mesh_instance: MeshInstance3D
var is_moving: bool = false

func _ready():
	camera_pivot = get_node_or_null("CameraPivot")
	if not camera_pivot:
		camera_pivot = get_node_or_null("../FollowCamera")
	
	# Find the imported cyborg model (AnimatedMesh/Skeleton)
	anim_player = get_node_or_null("AnimationPlayer")
	skeleton = get_node_or_null("Skeleton3D")
	mesh_instance = get_node_or_null("MeshInstance3D")
	
	# If cyborg is nested under a child node, search deeper
	if not anim_player:
		anim_player = get_node_or_null("%AnimationPlayer")
	if not skeleton:
		skeleton = get_node_or_null("%Skeleton3D")
	
	# Search children for animation player
	if not anim_player:
		for child in get_children():
			if child is AnimationPlayer:
				anim_player = child
				break
			if child.get_child_count() > 0:
				for grandchild in child.get_children():
					if grandchild is AnimationPlayer:
						anim_player = grandchild
						break
	
	if not skeleton:
		for child in get_children():
			if child is Skeleton3D:
				skeleton = child
				break
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Play idle animation by default
	if anim_player:
		anim_player.play("idle")

func _input(event):
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		if camera_pivot:
			camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
			camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -PI / 2, PI / 2)

func _physics_process(delta):
	var input_dir = Vector2()
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input_dir = input_dir.normalized()
	
	var was_moving = is_moving
	is_moving = input_dir.length() > 0.1
	
	# Animation state transitions
	if anim_player:
		if is_moving and not was_moving:
			anim_player.play("walk")
		elif not is_moving and was_moving:
			anim_player.play("idle")
	
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
		if anim_player:
			anim_player.play("jump")

	if not is_on_floor():
		velocity.y -= 9.8 * delta

	velocity = move_and_slide(velocity)
