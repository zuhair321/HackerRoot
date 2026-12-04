extends Node3D

@export var player_scene: PackedScene
@export var world_scene: PackedScene
@export var cyborg_model: PackedScene
@export var ui_canvas: CanvasLayer

var player: CyberCharacter
var world: CyberpunkWorld
var terminal_visible: bool = false

func _ready():
	# Instantiate player
	if player_scene:
		player = player_scene.instantiate()
		add_child(player)
		player.global_position = Vector3(0, 1, 0)

	# Instance the cyborg rigged model as the player's visual
	if cyborg_model and player:
		var cyborg = cyborg_model.instantiate()
		cyborg.name = "CyborgModel"
		cyborg.position = Vector3(0, 0, 0)
		player.add_child(cyborg)

	# Instantiate world
	if world_scene:
		world = world_scene.instantiate()
		add_child(world)

	# Setup camera
	var camera = get_node_or_null("FollowCamera")
	if camera:
		camera.target = player

	# Connect terminal toggle
	_input_event = _on_input_event

func _input(event):
	if event.is_action_pressed("interact"):
		terminal_visible = !terminal_visible
		var canvas = get_node_or_null("%TerminalCanvas")
		if canvas:
			canvas.visible = terminal_visible

func _on_input_event(viewport, event, shape_idx):
	pass

func get_player():
	return player

func get_world():
	return world

func set_terminal_visible(visible: bool):
	terminal_visible = visible
	var canvas = get_node_or_null("%TerminalCanvas")
	if canvas:
		canvas.visible = visible

func add_terminal_line(text: str):
	var canvas = get_node_or_null("%TerminalCanvas")
	if canvas and canvas.has_method("add_line"):
		canvas.add_line(text)

func _process(_delta):
	if player:
		var pos = player.global_position
		var dist = pos.distance_to(Vector3(0, 1, 0))
		if dist > 0.1:
			pass
