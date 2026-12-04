extends SceneTree
## Captures authentic game viewport frames and reports a timed Forward+ FPS sample.

var _game: Node3D
var _player: CharacterBody3D
var _menu: Control
var _creation: Control
var _world_ui: Control
var _desktop: Control

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var destination := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://../docs/screenshots/phase2")
	var packed := load("res://scenes/main.tscn") as PackedScene
	if not is_instance_valid(packed):
		push_error("Capture failed: could not load res://scenes/main.tscn")
		quit(2)
		return
	_game = packed.instantiate() as Node3D
	root.add_child(_game)
	current_scene = _game
	await process_frame
	await process_frame
	_player = _game.get_node("Player") as CharacterBody3D
	_menu = _game.get("menu_screen") as Control
	_creation = _game.get("create_screen") as Control
	_world_ui = _game.get("world_ui") as Control
	_desktop = _game.get("desktop") as Control
	var output_dir := destination
	if destination.ends_with(".png"):
		output_dir = destination.get_base_dir()
	DirAccess.make_dir_recursive_absolute(output_dir)
	await _capture_state("title", output_dir)
	await _capture_state("plaza", output_dir)
	await _capture_state("stairs", output_dir)
	await _capture_state("run", output_dir)
	await _measure_fps()
	quit()

func _capture_state(mode: String, output_dir: String) -> void:
	Input.action_release("move_forward")
	Input.action_release("move_back")
	Input.action_release("move_left")
	Input.action_release("move_right")
	_release_shift()
	if mode == "title":
		_player.position = Vector3(0,0.1,8)
		_player.set_active(false)
		_menu.visible = true
		_creation.visible = false
		_world_ui.visible = false
		_desktop.visible = false
	else:
		_menu.visible = false
		_creation.visible = false
		_desktop.visible = false
		_world_ui.visible = true
		if mode == "plaza":
			_player.position = Vector3(0,0.1,8)
		elif mode == "stairs":
			_player.position = Vector3(10.9,0.1,2.2)
		elif mode == "run":
			_player.position = Vector3(-1.0,0.1,8.8)
		_player.set_active(true)
		if mode == "run":
			Input.action_press("move_forward")
			_press_shift()
	var camera := _player.get_node("Camera3D") as Camera3D
	if is_instance_valid(camera):
		if mode == "title":
			var title_focus := Vector3(-4.2, 3.6, -12.0)
			camera.set("focus_point",title_focus)
			camera.global_position = Vector3(2.4, 3.3, 15.6)
			camera.look_at(title_focus,Vector3.UP)
			camera.fov = 47.0
		else:
			var focus := _player.global_position + Vector3(0,1.48,0)
			camera.set("focus_point",focus)
			camera.set("yaw",0.0)
			camera.global_position = _player.global_position + Vector3(0,2.65,5.8)
			camera.look_at(focus + Vector3(0,0.48,-3.0),Vector3.UP)
	for frame in range(18 if mode == "run" else 5):
		await process_frame
	if mode == "run":
		var model := _player.get_node_or_null("Gunslinger3D") as CyberCharacter
		if is_instance_valid(model):
			model.set_motion(Vector3(0, 0, -1), true)
			var sparks := _player.get_node_or_null("GunslingerSprintSparks") as GPUParticles3D
			if is_instance_valid(sparks):
				sparks.restart()
		await process_frame
		print("RUN_STATE position=%s velocity=%s" % [_player.global_position, _player.velocity])
	var image := root.get_texture().get_image()
	var file_path := output_dir.path_join("%s.png" % mode)
	var error := image.save_png(file_path)
	if error != OK:
		push_error("Screenshot save failed for %s: %s" % [file_path,error])
	else:
		print("CAPTURED %s %s %dx%d" % [mode,file_path,image.get_width(),image.get_height()])
	if mode == "run":
		Input.action_release("move_forward")
		_release_shift()

func _press_shift() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_SHIFT
	event.physical_keycode = KEY_SHIFT
	event.pressed = true
	Input.parse_input_event(event)

func _release_shift() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_SHIFT
	event.physical_keycode = KEY_SHIFT
	event.pressed = false
	Input.parse_input_event(event)

func _measure_fps() -> void:
	var start_usec := Time.get_ticks_usec()
	var frames := 60
	for frame in range(frames):
		await process_frame
	var elapsed := float(Time.get_ticks_usec() - start_usec) / 1000000.0
	var measured := float(frames) / maxf(elapsed,0.001)
	print("FPS_MEASURED %d frames %.3f s %.1f FPS" % [frames,elapsed,measured])
