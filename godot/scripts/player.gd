# player.gd - Player controller for HACKER ROOT
# Handles 3D movement and connects to CLI backend

extends CharacterBody3D

var speed := 5.0
var jump_velocity := 4.5
var socket: WebSocketPeer

func _ready() -> void:
	# Try to connect to Node.js backend
	var ws = WebSocketPeer.new()
	var err := ws.create_client("ws://localhost:8070")
	if err == OK:
		web_socket = var
		print("Connected to game backend")
	else:
		print("WebSocket not available - running in simulation mode")

func _process(delta: float) -> void:
	var velocity := velocity
	
	if not is_on_floor():
		velocity.y += project_settings.get("physics/3d/gravity") * delta
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if input_dir:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity
	
	velocity = move_and_slide()

func _send_command(command: String) -> void:
	if web_socket:
		web_socket.put_packet(command.to_utf8())
	else:
		print("WebSocket not connected - using simulation mode")
