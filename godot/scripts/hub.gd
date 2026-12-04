extends Node3D

const SAVE_PATH := "user://hacker_root_save.json"

const MISSION_TASKS := [
	{"id": "whoami", "command": "whoami", "title": "Confirm your user identity", "learn": "whoami prints the account active in this simulated Linux session."},
	{"id": "pwd", "command": "pwd", "title": "Find your current directory", "learn": "pwd means print working directory. Paths tell programs where to find files."},
	{"id": "ls", "command": "ls", "title": "Inspect the home directory", "learn": "ls lists files and folders. Try it before creating anything."},
	{"id": "mkdir", "command": "mkdir lab1", "title": "Create a lab folder", "learn": "mkdir creates a directory inside the virtual filesystem."},
	{"id": "touch", "command": "touch lab1/notes.txt", "title": "Create your notes file", "learn": "touch creates an empty file. This command only changes the in-game computer."},
	{"id": "cat", "command": "cat lab1/notes.txt", "title": "Read the new file", "learn": "cat prints a file's contents. You have now completed your first workstation loop."}
]

const AVATARS := [Color("#ff6828"), Color("#4b9cff"), Color("#bd79ff"), Color("#40d9c0"), Color("#dfebf6"), Color("#ff5d7d"), Color("#ff9c48"), Color("#6cf9d5"), Color("#ff6aa5"), Color("#c5e881")]
const ACCENTS := [Color("#41eaff"), Color("#b7ff61"), Color("#ff65c8"), Color("#ffb347"), Color("#ff54d2"), Color("#46ecd2"), Color("#ffc48a"), Color("#38c6ff")]
const OUTFITS := ["Street Runner", "Network Tech", "Ghost Operative"]
const HEAD_STYLES := ["Holo Visor", "Street Hair", "Signal Hood"]
const DAY_PALETTES := [Color("#f2c98d"), Color("#c58be8"), Color("#76d5ed"), Color("#ffab73"), Color("#ed7798"), Color("#ff6828"), Color("#4b9cff"), Color("#bd79ff"), Color("#40d9c0"), Color("#dfebf6"), Color("#ff5d7d")]

const CyberCharacter := preload("res://scripts/world/cyber_character.gd")

const KIT_PLATFORMS := "res://assets/models/cyber_kit/Platforms/"
const KIT_PICKUPS := "res://assets/models/cyber_kit/Pickups and Objects/"

const AUDIO_RAIN := "res://assets/audio/rain_loop.wav"
const AUDIO_TYPING := "res://assets/audio/terminal_type.wav"
const AUDIO_ENTER := "res://assets/audio/terminal_enter.wav"
const AUDIO_ERROR := "res://assets/audio/terminal_error.wav"
const AUDIO_FOOTSTEP := "res://assets/audio/footstep_concrete.wav"
const AUDIO_MISSION_COMPLETE := "res://assets/audio/mission_complete.wav"
const AUDIO_NEON_HUM := "res://assets/audio/neon_hum.wav"

var _audio_players: Dictionary = {}

func _init_audio() -> void:
	var paths := {
		"rain": AUDIO_RAIN,
		"typing": AUDIO_TYPING,
		"enter": AUDIO_ENTER,
		"error": AUDIO_ERROR,
		"footstep": AUDIO_FOOTSTEP,
		"mission_complete": AUDIO_MISSION_COMPLETE,
		"neon_hum": AUDIO_NEON_HUM,
	}
	for key in paths.keys():
		var player := AudioStreamPlayer.new()
		player.name = "Audio_" + key
		var res := load(paths[key])
		if is_instance_valid(res):
			player.stream = res
			player.autoplay = false
			player.loop = (key == "rain" or key == "neon_hum")
		add_child(player)
		_audio_players[key] = player

func play_audio(name: String) -> void:
	var player := _audio_players.get(name)
	if is_instance_valid(player):
		player.stop()
		player.play()

func stop_audio(name: String) -> void:
	var player := _audio_players.get(name)
	if is_instance_valid(player):
		player.stop()

func set_audio_volume(name: String, volume: float) -> void:
	var player := _audio_players.get(name)
	if is_instance_valid(player):
		player.volume_db = volume

# ---- Day 1 - 5 Tasks ----
const DAY2_TASKS := [
	{"id":"d2_touch","command":"touch lab1/secret.txt","title":"Create secret.txt","learn":"New files inherit the current user's ownership."},
	{"id":"d2_chmod","command":"chmod 600 lab1/secret.txt","title":"Restrict access to the owner","learn":"Mode 600 gives the owner read/write and removes access for group and others."},
	{"id":"d2_ls","command":"ls -l lab1/","title":"Verify file permissions","learn":"Long listing shows type, permissions, owner, and size."},
	{"id":"d2_chown","command":"sudo chown root lab1/secret.txt","title":"Change owner with sudo","learn":"sudo grants elevated rights for one simulated command."}
]
const DAY3_TASKS := [
	{"id":"d3_ip","command":"ip addr eth0","title":"Inspect eth0 addressing","learn":"An interface has link state, hardware address, IP address, and subnet."},
	{"id":"d3_host","command":"hostnamectl","title":"Inspect system identity","learn":"Host identity connects the operating system to its network name."},
	{"id":"d3_ss","command":"ss","title":"Inspect listening services","learn":"Listening sockets show services waiting for network connections."},
	{"id":"d3_ping","command":"ping gateway.local","title":"Reach the local gateway","learn":"Ping checks reachability with simulated ICMP echo messages."}
]
const DAY4_TASKS := [
	{"id":"d4_ip","command":"ip addr","title":"List all interfaces","learn":"Compare wired and loopback interface addresses."},
	{"id":"d4_ss","command":"ss","title":"Review listening services","learn":"Ports identify application endpoints on a host."},
	{"id":"d4_trace","command":"traceroute scanme.hackeroot.local","title":"Trace the simulated route","learn":"Traceroute displays fictional hops selected by the game network."},
	{"id":"d4_ping","command":"ping target.local","title":"Confirm the lab target responds","learn":"This name resolves only inside the fictional network."}
]
const DAY5_TASKS := [
	{"id":"d5_start","command":"capture start","title":"Start a packet capture","learn":"The capture records events from the in-game simulator."},
	{"id":"d5_ping","command":"ping target.local","title":"Generate traffic","learn":"A simulated ping creates request and reply packet events."},
	{"id":"d5_packets","command":"packets","title":"List captured packets","learn":"A packet list summarizes addresses, protocols, and sizes."},
	{"id":"d5_inspect","command":"inspect 1","title":"Inspect the first packet","learn":"Packet details are derived from a captured event."},
	{"id":"d5_stop","command":"capture stop","title":"Stop the capture","learn":"Stopped captures remain available for review."}
]

var player: CyberCharacter
var hud: Control
var world_ui: Control
var menu_screen: Control
var create_screen: Control
var desktop: Control
var interaction_label: Label
var mission_summary: Label
var mission_header: Label
var dialogue_panel: PanelContainer
var marker: Node3D
var toast_panel: PanelContainer
var toast_label: Label
var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D
var city_art: Node3D
var parallax_far: Node3D
var parallax_mid: Node3D
var rain_layer: Node3D
var world_camera: Camera3D
var world_time := 0.0
var profile_name := "Operator"
var avatar_color := AVATARS[0]
var accent_color := ACCENTS[0]
var outfit_style := OUTFITS[0]
var head_style := HEAD_STYLES[0]
var completed: Array[String] = []
var campaign_day := 1
var capture_active := false
var packet_events: Array[Dictionary] = []
var current_app := "mission"
var terminal_output: RichTextLabel
var terminal_input: LineEdit
var terminal_lines: Array[String] = []
var terminal_history: Array[String] = []
var history_cursor := 0
var files: Dictionary = {}
var save_exists := false

func _ready() -> void:
	world_camera = $Camera3D
	player = CyberCharacter.new()
	player.name = "Player"
	add_child(player)
	player.active = true
	_build_world()
	_build_interface()
	_load_save()
	_show_title()
	_init_audio()

func _build_world() -> void:
	_build_ground_and_paths()
	_build_landmark_home(Vector3(-15,0,-12),Color("#46d9d2"),"HAB-09  /  SAFEHOUSE")
	_build_landmark_home(Vector3(-22,0,0),Color("#e986bd"),"HAB-12  /  RESIDENTIAL")
	_build_landmark_server(Vector3(8.2,0,-12),Color("#66edc3"))
	_build_landmark_station(Vector3(0,0,-23),Color("#ffbb68"))
	_build_mentor(Vector3(3.5,0,4.0))
	_build_street_console(Vector3(-2.8,0,3.6))
	_build_mission_marker()
	_build_trees_and_bushes()
	_apply_day_look()
	world_camera.fov = 42.0
	world_camera.current = true
	world_camera.global_position = player.global_position + Vector3(0,18,20)
	world_camera.look_at(player.global_position+Vector3(0,2.3,-4.5),Vector3.UP)

func _apply_day_look() -> void:
	if not is_instance_valid(world_environment): return
	var index := clampi(campaign_day-1,0,DAY_PALETTES.size()-1)
	var tint: Color = DAY_PALETTES[index]
	sun_light.light_color = tint
	world_environment.environment.ambient_light_color = Color("#788273").lerp(tint,0.16)
	world_environment.environment.fog_light_color = tint.darkened(0.55).lerp(Color("#7d8d86"),0.58)
	for lamp in get_tree().get_nodes_in_group("day_neon"):
		var material := (lamp as MeshInstance3D).material_override as StandardMaterial3D
		if material: material.emission = tint

func _world_material(color: Color, roughness: float = 0.8, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if color.a < 0.99: material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = 0.65
	return material

func _world_box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color, solid: bool = false, glow: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = _world_material(color,0.76,color if glow else Color.BLACK)
	parent.add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		body.name = label+"Collision"
		body.position = pos
		parent.add_child(body)
		var collider := BoxShape3D.new()
		collider.size = size
		var shape := CollisionShape3D.new()
		shape.shape = collider
		body.add_child(shape)
	if glow: visual.add_to_group("day_neon")
	return visual

func _world_sphere(parent: Node3D, label: String, pos: Vector3, radius: float, color: Color, glow: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = _world_material(color,0.8,color if glow else Color.BLACK)
	parent.add_child(visual)
	if glow: visual.add_to_group("day_neon")
	return visual

func _world_cylinder(parent: Node3D, label: String, pos: Vector3, top: float, bottom: float, height: float, color: Color, sides: int = 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = _world_material(color,0.86)
	parent.add_child(visual)
	return visual

func _build_ground_and_paths() -> void:
	var concrete := _world_material(Color("#0f1424"), 0.72)
	concrete.normal_texture = load("res://assets/textures/wet_pavers_normal.png") as Texture2D
	concrete.normal_enabled = true
	concrete.uv1_triplanar = true
	concrete.uv1_world_triplanar = true
	concrete.uv1_scale = Vector3(0.10, 0.10, 0.10)

	var floor := _world_box(self, "PlazaFloor", Vector3(0, -0.08, -8), Vector3(130, 0.16, 120), Color.WHITE, true)
	floor.material_override = concrete
	var floor_col := StaticBody3D.new()
	floor_col.name = "PlazaFloorCollision"
	floor_col.position = Vector3(0, -0.08, -8)
	var col := BoxShape3D.new()
	col.size = Vector3(130, 0.16, 120)
	var cshape := CollisionShape3D.new()
	cshape.shape = col
	floor_col.add_child(cshape)
	add_child(floor_col)

	var joint := _world_material(Color("#0a0e1c"), 0.85)
	for i in range(-6, 7):
		jx := float(i) * 10.0
		if jx == 0:
			continue
		_box("ExpansionJoint", Vector3(jx, -0.075, 0), Vector3(0.04, 0.04, 120), joint, false, false)
		_box("ExpansionJointZ", Vector3(0, -0.075, -24 + float(i) * 8.0), Vector3(130, 0.04, 0.04), joint, false, false)

	var grating := _world_material(Color("#161e32"), 0.45)
	grating.metallic = 0.75
	grating.metallic_specular = 0.80
	for side in [-1.0, 1.0]:
		_box("GratingEdge", Vector3(side * 5.6, -0.072, 0), Vector3(0.30, 0.04, 124), grating, true, false)

	var floor_neon := _glow_mat(CYAN, 1.4)
	for i in range(-4, 5):
		lz := -16 + float(i) * 8.0
		if absf(lz) > 16:
			continue
		for side in [-1.0, 1.0]:
			_box("FloorNeon", Vector3(side * 4.6, -0.062, lz), Vector3(0.06, 0.03, 0.9), floor_neon, false, false)

	var plinth := _world_material(Color("#121a30"), 0.68)
	plinth.metallic = 0.15
	plinth.metallic_specular = 0.55
	plinth.normal_texture = load("res://assets/textures/wet_pavers_normal.png") as Texture2D
	plinth.normal_enabled = true
	plinth.uv1_triplanar = true
	plinth.uv1_world_triplanar = true
	plinth.uv1_scale = Vector3(0.15, 0.15, 0.15)

	for cx in [-12.0, 12.0]:
		for cz in [-12.0, -4.0, 4.0, 12.0]:
			_box("ConcretePlinth", Vector3(cx, 1.0, cz), Vector3(2.2, 2.0, 2.2), plinth, true, false)
			_box("PlinthCap", Vector3(cx, 2.0, cz), Vector3(2.4, 0.04, 2.4), _glow_mat(Color("#2a3a5e"), 0.3), false, false)

	var puddle := _world_material(Color("#050814"), 0.06)
	puddle.metallic = 0.98
	puddle.metallic_specular = 1.0
	puddle.normal_texture = load("res://assets/textures/wet_pavers_normal.png") as Texture2D
	puddle.normal_enabled = true
	puddle.normal_scale = 0.05
	puddle.uv1_triplanar = true
	puddle.uv1_world_triplanar = true
	puddle.uv1_scale = Vector3(0.06, 0.06, 0.06)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	for _ in range(10):
		px := rng.randf_range(-30, 30)
		pz := rng.randf_range(-22, 14)
		if absf(px) < 9 and absf(pz + 8) < 10:
			continue
		pd := _box("RainPuddle", Vector3(px, -0.074, pz), Vector3(rng.randf_range(1.0, 2.2), 0.02, rng.randf_range(1.0, 2.2)), puddle, false, false)
		pd.rotation.y = rng.randf_range(0, TAU)

	var pipe := _world_material(Color("#1a2236"), 0.50)
	pipe.metallic = 0.60
	pipe.metallic_specular = 0.70
	for z in [-6.0, 0.0, 6.0]:
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipe", Vector3(-6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), true, CYAN, Color("#2988b8"))
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipeEast", Vector3(6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), true, CYAN, Color("#2988b8"))

func _build_landmark_home(origin: Vector3, neon: Color, sign_text: String) -> void:
	var root := Node3D.new()
	root.name = "ResidentialSafehouse"
	root.position = origin
	add_child(root)
	_world_box(root,"Home Foundation",Vector3(0,0.22,0),Vector3(10.2,0.45,7.8),Color("#75664f"),true)
	_world_box(root,"Home Main Floor",Vector3(0,2.25,0),Vector3(9.5,4.0,7.1),Color("#b4a27e"),true)
	_world_box(root,"Home Side Wall",Vector3(4.79,2.25,0),Vector3(0.06,3.7,6.8),Color("#6b7780"))
	_world_box(root,"Home Lower Trim",Vector3(0,0.55,-3.58),Vector3(9.5,0.18,0.18),Color("#d9c9a2"))
	var left_roof := _world_box(root,"Roof Left",Vector3(-2.25,4.8,0),Vector3(5.3,0.35,8.0),Color("#344b61"))
	left_roof.rotation.z = -0.42
	var right_roof := _world_box(root,"Roof Right",Vector3(2.25,4.8,0),Vector3(5.3,0.35,8.0),Color("#40576a"))
	right_roof.rotation.z = 0.42
	_world_box(root,"Roof Ridge",Vector3(0,5.95,0),Vector3(0.24,0.3,8.15),Color("#eb825c"))
	_world_box(root,"Home Door",Vector3(-1.15,1.35,-3.64),Vector3(1.3,2.3,0.15),Color("#603d47"))
	_world_box(root,"Door Insert",Vector3(-1.15,1.48,-3.74),Vector3(0.9,1.65,0.05),Color("#bb7757"))
	_world_sphere(root,"Door Handle",Vector3(-0.81,1.32,-3.81),0.08,Color("#efca76"),true)
	for x in [-3.15,1.55,3.15]:
		_world_box(root,"Window Frame",Vector3(x,2.15,-3.65),Vector3(1.48,1.75,0.2),Color("#d9cfad"))
		_world_box(root,"Glowing Window",Vector3(x,2.18,-3.77),Vector3(1.16,1.42,0.07),Color("#79c9d0"),false,true)
		_world_box(root,"Window Mullion",Vector3(x,2.18,-3.82),Vector3(0.07,1.42,0.04),Color("#627c84"))
		_world_box(root,"Window Crossbar",Vector3(x,2.18,-3.82),Vector3(1.16,0.06,0.04),Color("#627c84"))
		_world_box(root,"Balcony Rail",Vector3(x,1.28,-4.12),Vector3(1.65,0.1,0.13),Color("#d9d5bd"))
	_world_box(root,"Neon Sign Board",Vector3(0,5.42,-4.12),Vector3(7.7,0.62,0.12),Color("#172437"))
	_world_box(root,"Neon Sign Edge",Vector3(0,5.42,-4.2),Vector3(7.3,0.08,0.045),neon,false,true)
	_add_3d_sign(root,Vector3(-3.3,5.3,-4.3),sign_text,neon,0.46)
	_world_box(root,"AC Unit",Vector3(4.4,1.02,3.72),Vector3(1.3,1.1,0.8),Color("#687984"))
	for i in range(5): _world_box(root,"AC Vent",Vector3(3.9+i*0.2,1.02,3.3),Vector3(0.04,0.7,0.04),Color("#344550"))
	_world_box(root,"Porch Awning",Vector3(-1.15,3.0,-4.45),Vector3(3.2,0.18,1.3),Color("#46677b"))
	_world_box(root,"Porch Glow",Vector3(-1.15,2.88,-4.7),Vector3(2.8,0.04,0.07),neon,false,true)
	for step in range(3): _world_box(root,"Home Front Step",Vector3(-1.15,0.11+step*0.13,-4.55-step*0.4),Vector3(3.0,0.22+step*0.08,0.55),Color("#9c9279"),true)

func _build_landmark_server(origin: Vector3, neon: Color) -> void:
	var root := Node3D.new()
	root.name = "NexusDataVault"
	root.position = origin
	add_child(root)
	_world_box(root,"Data Vault Foundation",Vector3(0,0.25,0),Vector3(12,0.5,9),Color("#596775"),true)
	_world_box(root,"Data Vault Rear Wall",Vector3(0,3.3,4.18),Vector3(11.5,6.0,0.3),Color("#334255"),true)
	_world_box(root,"Vault Glass Side",Vector3(-5.65,3.3,0),Vector3(0.12,5.7,8.0),Color(0.22,0.58,0.62,0.16))
	_world_box(root,"Data Vault East Wall",Vector3(5.65,3.3,0),Vector3(0.3,6.0,8.4),Color("#334255"),true)
	_world_box(root,"Vault Roof",Vector3(0,6.42,0),Vector3(12.1,0.28,9.1),Color("#4e6575"))
	_world_box(root,"Vault Front Glass",Vector3(0,3.25,-4.3),Vector3(9.9,4.1,0.11),Color(0.16,0.44,0.52,0.24))
	for window_row in range(2):
		for window_col in range(4):
			var px := -3.75+window_col*2.5
			var py := 2.15+window_row*1.9
			_world_box(root,"Vault Front Glass Panel",Vector3(px,py,-4.38),Vector3(1.85,1.25,0.035),Color(0.08,0.22,0.3,0.48))
			_world_box(root,"Vault Panel Inner Glow",Vector3(px,py,-4.415),Vector3(1.63,1.03,0.025),Color("#265b65"))
			for led in range(4):
				var c: Color = [Color("#54ecc5"),Color("#69c9ff"),Color("#ee83b5"),Color("#c5e881")][(window_row+window_col+led)%4]
				_world_box(root,"Vault Window Telemetry",Vector3(px-0.49+led*0.15,py-0.42,-4.44),Vector3(0.07,0.07,0.018),c,false,true)
	for side_window in range(5):
		var wz := -3.2+side_window*1.45
		_world_box(root,"Vault Side Window",Vector3(-5.59,3.25,wz),Vector3(0.035,1.48,0.92),Color("#318b8b"),false,true)
		_world_box(root,"Vault Side Window Divider",Vector3(-5.55,3.25,wz),Vector3(0.04,0.07,0.96),Color("#b7c5a3"))
		_world_box(root,"Vault East Window",Vector3(5.49,3.25,wz),Vector3(0.035,1.48,0.92),Color("#32817f"),false,true)
	_world_box(root,"Vault Left Frame",Vector3(-5.2,3.3,-4.42),Vector3(0.25,5.7,0.24),neon,false,true)
	_world_box(root,"Vault Right Frame",Vector3(5.2,3.3,-4.42),Vector3(0.25,5.7,0.24),neon,false,true)
	_world_box(root,"Data Vault Sign",Vector3(0,6.8,-4.7),Vector3(8.1,0.65,0.15),Color("#142536"))
	_add_3d_sign(root,Vector3(0,6.69,-4.82),"NEXUS  /  SERVER VAULT",neon,0.48)
	for rack in range(5):
		var x := -4.0+rack*2.0
		_world_box(root,"Server Rack",Vector3(x,2.55,-2.0),Vector3(1.15,4.4,1.25),Color("#16212c"))
		for shelf in range(7):
			var y := 0.75+shelf*0.52
			_world_box(root,"Rack Drawer",Vector3(x,y,-2.68),Vector3(0.9,0.38,0.08),Color("#344350"))
			for led in range(3):
				var light_color: Color = [Color("#54ecc5"),Color("#72caff"),Color("#ee83b5"),Color("#c5e881")][(rack+shelf+led)%3]
				_world_box(root,"Server LED",Vector3(x-0.26+led*0.25,y,-2.74),Vector3(0.07,0.055,0.035),light_color,false,true)
	_world_box(root,"Cooling Tower",Vector3(7.0,1.5,-2.0),Vector3(1.5,3.0,2.0),Color("#526778"))
	for i in range(5): _world_box(root,"Cooling Vent",Vector3(6.25+i*0.31,1.5,-3.06),Vector3(0.08,2.4,0.04),Color("#a2b1b6"))
	for side in [-1.0,1.0]:
		for row in range(4):
			for bay in range(5):
				var wz := -3.25+bay*1.55
				var wy := 1.1+row*1.0
				var panel_color: Color = [Color("#1a2937"),Color("#263948"),Color("#182b38")][(row+bay)%3]
				_world_box(root,"Server Side Panel",Vector3(side*5.47,wy,wz),Vector3(0.055,0.72,0.92),panel_color)
				_world_box(root,"Server Side Status",Vector3(side*5.43,wy,wz-0.3),Vector3(0.035,0.055,0.32),[Color("#56e7c4"),Color("#70c9ff"),Color("#ef7eaf")][(row+bay)%3],false,true)
	root.scale = Vector3.ONE*0.78
	for i in range(3): _world_box(root,"Entrance Step",Vector3(0,0.14+i*0.16,-5.0-i*0.42),Vector3(4.5,0.28+i*0.1,0.48),Color("#73848a"),true)
	root.scale = Vector3.ONE*0.78

func _build_landmark_station(origin: Vector3, neon: Color) -> void:
	var root := Node3D.new()
	root.name = "NightlineTransit"
	root.position = origin
	add_child(root)
	_world_box(root,"Station Platform",Vector3(0,0.28,1.0),Vector3(19,0.55,7),Color("#68726d"),true)
	_world_box(root,"Station Platform Edge",Vector3(0,0.6,-2.58),Vector3(18,0.08,0.12),neon,false,true)
	_world_box(root,"Station Back Wall",Vector3(0,2.7,-4.4),Vector3(17,5.0,0.45),Color("#4d5d66"),true)
	_world_box(root,"Station Roof",Vector3(0,5.5,-1.9),Vector3(18,0.35,5.2),Color("#384e5d"))
	for x in [-7.0,-3.5,0.0,3.5,7.0]:
		_world_box(root,"Station Column",Vector3(x,2.65,-2.2),Vector3(0.34,5.0,0.34),Color("#a3aaa0"),true)
		_world_box(root,"Station Platform Light",Vector3(x,5.25,-2.0),Vector3(1.9,0.08,0.45),neon,false,true)
	for x in [-5.4,0,5.4]:
		_world_box(root,"Arrival Screen",Vector3(x,3.5,-4.15),Vector3(2.5,1.2,0.12),Color("#152a37"))
		_world_box(root,"Arrival Display",Vector3(x,3.55,-4.24),Vector3(2.0,0.72,0.04),Color("#43d4c3"),false,true)
	_world_box(root,"Station Bench",Vector3(0,0.82,0.0),Vector3(5.0,0.18,0.65),Color("#875c55"))
	_world_box(root,"Bench Legs",Vector3(0,0.46,0.0),Vector3(4.5,0.65,0.16),Color("#49555b"))
	for x in [-8.5,8.5]:
		_world_cylinder(root,"Station Sign Post",Vector3(x,3.5,-3.0),0.11,0.15,7.0,Color("#cf9d66"))
	_world_box(root,"Station Neon Name",Vector3(0,6.0,-4.12),Vector3(8.4,0.7,0.16),Color("#152638"))
	_add_3d_sign(root,Vector3(0,5.88,-4.24),"NIGHTLINE  /  PLATFORM 03",neon,0.46)

func _add_3d_sign(parent: Node3D, pos: Vector3, text: String, tint: Color, size: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = pos
	label.pixel_size = 0.026
	label.font_size = 44
	label.modulate = tint
	label.outline_size = 5
	label.outline_modulate = Color("#142238")
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.scale = Vector3.ONE*size
	parent.add_child(label)

func _build_mentor(pos: Vector3) -> void:
	var npc := Node3D.new()
	npc.name = "MentorMira"
	npc.position = pos
	add_child(npc)
	_world_cylinder(npc,"Mira Shadow",Vector3(0,0.025,0),0.48,0.48,0.03,Color(0.02,0.03,0.06,0.35),16)
	_world_box(npc,"Mira Coat",Vector3(0,0.94,0),Vector3(0.76,1.25,0.52),Color("#624587"))
	_world_box(npc,"Mira Hem",Vector3(0,0.39,0),Vector3(0.98,0.18,0.6),Color("#4b3668"))
	_world_sphere(npc,"Mira Face",Vector3(0,1.78,-0.02),0.28,Color("#d7a18d"))
	_world_sphere(npc,"Mira Hair",Vector3(0,1.98,0.04),0.31,Color("#251c2f"))
	_world_box(npc,"Mira Visor",Vector3(0,1.79,-0.28),Vector3(0.45,0.1,0.045),Color("#6cf9d5"),false,true)
	_world_box(npc,"Mira Badge",Vector3(0.23,1.1,-0.28),Vector3(0.15,0.17,0.04),Color("#ffcf7b"),false,true)
	var name_tag := Label3D.new()
	name_tag.text = "MIRA  /  MENTOR"
	name_tag.position = Vector3(0,2.45,0)
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.font_size = 38
	name_tag.modulate = Color("#bdffe7")
	npc.add_child(name_tag)

func _build_street_console(pos: Vector3) -> void:
	var kiosk := Node3D.new()
	kiosk.name = "WorkstationKiosk"
	kiosk.position = pos
	add_child(kiosk)
	_world_box(kiosk,"Kiosk Base",Vector3(0,0.72,0),Vector3(0.8,1.4,0.56),Color("#253a4c"),true)
	_world_box(kiosk,"Kiosk Screen Frame",Vector3(0,1.63,-0.03),Vector3(0.92,0.78,0.13),Color("#111d2d"))
	_world_box(kiosk,"Kiosk Screen",Vector3(0,1.63,-0.105),Vector3(0.73,0.59,0.035),Color("#38dbc8"),false,true)
	for i in range(4): _world_box(kiosk,"Kiosk Terminal Line",Vector3(-0.18,1.81-i*0.12,-0.13),Vector3(0.36,0.025,0.02),Color("#123843"))
	_world_box(kiosk,"Kiosk Foot",Vector3(0,0.12,0),Vector3(1.0,0.2,0.7),Color("#697981"))

func _build_mission_marker() -> void:
	marker = Node3D.new()
	marker.name = "MissionBeacon"
	marker.position = Vector3(0,0.3,-3.8)
	add_child(marker)
	_world_cylinder(marker,"Beacon Column",Vector3(0,1.25,0),0.035,0.11,2.5,Color("#55ecd0"),10)
	_world_sphere(marker,"Beacon Orb",Vector3(0,2.8,0),0.22,Color("#b9ff68"),true)
	_world_sphere(marker,"Beacon Halo",Vector3(0,2.8,0),0.43,Color(0.2,0.9,0.7,0.2),true)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.45
	ring_mesh.outer_radius = 0.53
	var ring := MeshInstance3D.new()
	ring.mesh = ring_mesh
	ring.position = Vector3(0,0.08,0)
	ring.material_override = _world_material(Color("#55efd2"),0.32,Color("#55efd2"))
	marker.add_child(ring)

func _build_trees_and_bushes() -> void:
	var conduit := _world_material(Color("#1a2236"), 0.50)
	conduit.metallic = 0.60
	conduit.metallic_specular = 0.70
	for z in [-6.0, 0.0, 6.0]:
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipe", Vector3(-6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), true, CYAN, Color("#2988b8"))
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipeEast", Vector3(6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), true, CYAN, Color("#2988b8"))

func _build_foliage() -> void:
	pass

func _update_3d_world(delta: float) -> void:
	if is_instance_valid(world_camera) and player.active:
		var desired := player.global_position+Vector3(0,18,20)
		world_camera.global_position = world_camera.global_position.lerp(desired,1.0-exp(-delta*3.8))
		world_camera.look_at(player.global_position+Vector3(0,2.3,-4.5),Vector3.UP)
	if is_instance_valid(marker):
		marker.rotation.y += delta*0.4
		marker.position.y = 0.3+sin(Time.get_ticks_msec()/500.0)*0.12

func _build_interface() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$CanvasLayer.add_child(hud)
	_build_title_screen()
	_build_character_screen()
	world_ui = Control.new()
	world_ui.name = "WorldHUD"
	world_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(world_ui)
	_build_hud()
	_build_desktop()
	_build_dialogue()
	_build_toast()

func _build_title_screen() -> void:
	menu_screen = _screen_layer("TitleScreen")
	var card := _card(menu_screen, Vector2(550, 0.0), Vector2(0.5, 0.5), Vector2(550, 480))
	var box := _vbox(card, 24)
	_label(box, "HACKER ROOT", 42, Color("#59e6bd"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "LEARN  •  EXPLORE  •  BUILD YOUR LEGACY", 13, Color("#9eb9cb"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "A cybersecurity learning RPG prototype", 18, Color("#e4f0f7"), HORIZONTALALIGNMENT_CENTER)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 18
	box.add_child(spacer)
	_button(box, "NEW OPERATOR", _show_character_creation)
	var continue_button := _button(box, "CONTINUE CAMPAIGN", _continue_campaign)
	continue_button.disabled = not save_exists
	_label(box, "Prototype build  •  Single player  •  Offline simulation", 13, Color("#7890a4"), HORIZONTALALIGNMENT_CENTER)

func _build_character_screen() -> void:
	create_screen = _screen_layer("CharacterCreation")
	var card := _card(create_screen, Vector2(640, 0.0), Vector2(0.5, 0.5), Vector2(640, 650))
	var box := _vbox(card, 11)
	_label(box, "BUILD YOUR OPERATOR", 30, Color("#59e6bd"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "Choose a callsign, field kit, headwear, suit tone, and signal color.", 14, Color("#a9bfd0"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "CALLSIGN", 13, Color("#70d8c3"))
	var name_field := LineEdit.new()
	name_field.name = "Callsign"
	name_field.placeholder_text = "Enter a callsign"
	name_field.text = "Operator"
	name_field.custom_minimum_size.y = 44
	box.add_child(name_field)
	var style_row := HBoxContainer.new()
	style_row.add_theme_constant_override("separation", 12)
	box.add_child(style_row)
	_label(style_row, "FIELD KIT", 13, Color("#70d8c3"))
	var outfit_select := OptionButton.new()
	outfit_select.name = "OutfitStyle"
	outfit_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for style in OUTFITS: outfit_select.add_item(style)
	style_row.add_child(outfit_select)
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 12)
	box.add_child(head_row)
	_label(head_row, "HEADWEAR", 13, Color("#70d8c3"))
	var head_select := OptionButton.new()
	head_select.name = "HeadStyle"
	head_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for style in HEAD_STYLES: head_select.add_item(style)
	head_row.add_child(head_select)
	_label(box, "SUIT COLOR", 12, Color("#70d8c3"))
	var avatar_row := HBoxContainer.new()
	avatar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	avatar_row.add_theme_constant_override("separation", 22)
	box.add_child(avatar_row)
	for i in range(AVATARS.size()):
		var avatar_button := Button.new()
		avatar_button.custom_minimum_size = Vector2(62, 62)
		avatar_button.text = "●"
		avatar_button.add_theme_font_size_override("font_size", 34)
		avatar_button.add_theme_color_override("font_color", AVATARS[i])
		avatar_button.tooltip_text = "Suit tone %d" % (i + 1)
		avatar_button.pressed.connect(_select_avatar.bind(i))
		avatar_row.add_child(avatar_button)
	_label(box, "SIGNAL COLOR", 12, Color("#70d8c3"))
	var accent_row := HBoxContainer.new()
	accent_row.alignment = BoxContainer.ALIGNMENT_CENTER
	accent_row.add_theme_constant_override("separation", 22)
	box.add_child(accent_row)
	for i in range(ACCENTS.size()):
		var accent_button := Button.new()
		accent_button.custom_minimum_size = Vector2(42, 42)
		accent_button.text = "◆"
		accent_button.add_theme_font_size_override("font_size", 24)
		accent_button.add_theme_color_override("font_color", ACCENTS[i])
		accent_button.tooltip_text = "Signal color %d" % (i + 1)
		accent_button.pressed.connect(_select_accent.bind(i))
		accent_row.add_child(accent_button)
	var note := _label(box, "You can change your appearance later. Campaign progress saves locally.", 13, Color("#8199ab"), HORIZONTAL_ALIGNMENT_CENTER)
	note.name = "SaveNote"
	var begin := _button(box, "ENTER THE CITY", _start_new_campaign)
	begin.name = "Begin"
	_button(box, "BACK", _show_title)

func _select_avatar(index: int) -> void:
	avatar_color = AVATARS[index]
	if is_instance_valid(player):
		_apply_character_look()

func _select_accent(index: int) -> void:
	accent_color = ACCENTS[index]
	_apply_character_look()

func _apply_character_look() -> void:
	if is_instance_valid(player):
		player.set_customization(outfit_style, avatar_color, accent_color, head_style)
	if is_instance_valid(hud):
		var portrait := hud.find_child("PortraitOperator", true, false) as CyberCharacter
		if is_instance_valid(portrait):
			portrait.set_primary_color(avatar_color)
			portrait.set_accent_color(accent_color)

func _build_hud() -> void:
	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 58
	top.add_theme_stylebox_override("panel", _panel_style(Color("#091320ed"), Color("#24777a")))
	world_ui.add_child(top)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 18)
	top.add_child(bar)
	_label(bar, "HACKER ROOT  /  NEON HARBOR", 17, Color("#5ce5c4"))
	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(fill)
	var callsign := _label(bar, profile_name, 15, Color("#d6e4ef"))
	callsign.name = "CallsignHud"
	var menu := _button(bar, "MENU", _show_title)
	menu.custom_minimum_size = Vector2(100, 38)

	var mission_card := PanelContainer.new()
	mission_card.position = Vector2(22, 84)
	mission_card.custom_minimum_size = Vector2(310, 228)
	mission_card.add_theme_stylebox_override("panel", _panel_style(Color("#0a1625e8"), Color("#1d5060")))
	world_ui.add_child(mission_card)
	var mission_box := _vbox(mission_card, 10)
	_label(mission_box, "ACTIVE OBJECTIVE", 12, Color("#50d8bd"))
	mission_header = _label(mission_box, "DAY 01  /  FIRST CONTACT", 18, Color("#f0f7fc"))
	mission_summary = _label(mission_box, "Meet your mentor at the workstation and learn the basics of a Linux shell.", 14, Color("#acc1d1"))
	mission_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var tasks := _button(mission_box, "OPEN MISSION BRIEF  →", func(): open_workstation("mission"))
	tasks.custom_minimum_size.y = 42
	interaction_label = _label(world_ui, "", 20, Color("#80f4d1"), HORIZONTAL_ALIGNMENT_CENTER)
	interaction_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	interaction_label.offset_left = -260
	interaction_label.offset_top = -92
	interaction_label.offset_right = 260
	interaction_label.offset_bottom = -56
	var footer := _label(world_ui, "WASD move    Shift sprint    Space jump    E interact    Esc menu", 13, Color("#8ba4b7"), HORIZONTAL_ALIGNMENT_CENTER)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -34

func _build_desktop() -> void:
	desktop = PanelContainer.new()
	desktop.name = "InGameDesktop"
	desktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desktop.offset_left = 36
	desktop.offset_top = 28
	desktop.offset_right = -36
	desktop.offset_bottom = -28
	desktop.add_theme_stylebox_override("panel", _panel_style(Color("#091321f7"), Color("#257b7b")))
	hud.add_child(desktop)
	desktop.visible = false
	var shell := HBoxContainer.new()
	shell.add_theme_constant_override("separation", 0)
	desktop.add_child(shell)
	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size.x = 188
	sidebar.add_theme_stylebox_override("panel", _panel_style(Color("#0c1a2a"), Color("#18374a")))
	shell.add_child(sidebar)
	var sidebox := _vbox(sidebar, 8)
	_label(sidebox, "VIRTUAL DESKTOP", 15, Color("#53e2bf"))
	_label(sidebox, "KALI // PLAYER SESSION", 11, Color("#7e9aae"))
	for app in ["mission", "terminal", "files", "network", "packets"]:
		var app_button := _button(sidebox, app.to_upper(), _show_app.bind(app))
		app_button.custom_minimum_size.y = 44
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebox.add_child(spacer)
	_button(sidebox, "RETURN TO HUB", _close_workstation)
	var content_panel := PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0b1726"), Color("#18374a")))
	shell.add_child(content_panel)
	var content_margin := MarginContainer.new()
	content_margin.add_theme_constant_override("margin_left", 24)
	content_margin.add_theme_constant_override("margin_right", 24)
	content_margin.add_theme_constant_override("margin_top", 20)
	content_margin.add_theme_constant_override("margin_bottom", 20)
	content_panel.add_child(content_margin)
	var app_column := VBoxContainer.new()
	app_column.name = "AppContent"
	app_column.add_theme_constant_override("separation", 14)
	content_margin.add_child(app_column)
	_show_app("mission")

func _build_dialogue() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dialogue_panel.offset_left = -330
	dialogue_panel.offset_right = 330
	dialogue_panel.offset_top = -170
	dialogue_panel.offset_bottom = 172
	dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color("#091522f5"), Color("#53d9c2")))
	hud.add_child(dialogue_panel)
	dialogue_panel.visible = false
	var dialogue_box := _vbox(dialogue_panel, 16)
	_label(dialogue_box, "NEON HARBOR  /  MENTOR CHANNEL", 12, Color("#57dec0"))
	_label(dialogue_box, "Mira", 30, Color("#eff8fc"))
	var message := _label(dialogue_box, "You made it. The city looks complicated, but every system has a place to start. Come over to the workstation and we'll take it one step at a time.", 16, Color("#b5c9d8"))
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(dialogue_box, "VIEW TODAY'S MISSION", _dialogue_open_mission)
	_button(dialogue_box, "BACK TO THE HUB", _close_dialogue)

func _build_toast() -> void:
	toast_panel = PanelContainer.new()
	toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	toast_panel.offset_left = -270
	toast_panel.offset_right = 270
	toast_panel.offset_top = 76
	toast_panel.offset_bottom = 142
	toast_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0a1b29f2"), Color("#63eac2")))
	hud.add_child(toast_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	toast_panel.add_child(margin)
	toast_label = _label(margin, "MISSION COMPLETE", 18, Color("#a9ffdd"), HORIZONTAL_ALIGNMENT_CENTER)
	toast_panel.visible = false

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_panel.visible = true
	toast_panel.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast_panel, "modulate:a", 1.0, 0.2)
	tween.tween_interval(2.8)
	tween.tween_property(toast_panel, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func(): toast_panel.visible = false)

func _dialogue_open_mission() -> void:
	_close_dialogue()
	open_workstation("mission")

func _close_dialogue() -> void:
	dialogue_panel.visible = false
	world_ui.visible = true
	player.set_active(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _open_dialogue() -> void:
	dialogue_panel.visible = true
	world_ui.visible = false
	player.set_active(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _show_app(app: String) -> void:
	current_app = app
	var column := desktop.find_child("AppContent", true, false) as VBoxContainer
	if not is_instance_valid(column):
		return
	for child in column.get_children():
		child.queue_free()
	match app:
		"mission": _render_mission(column)
		"terminal": _render_terminal(column)
		"files": _render_files(column)
		"network": _render_network(column)
		"packets": _render_packets(column)

func _render_mission(column: VBoxContainer) -> void:
	var mission := _mission_data()
	_label(column, "MISSION BRIEF  /  DAY %02d" % campaign_day, 13, Color("#57dec0"))
	_label(column, mission.title if mission else "Campaign Complete", 30, Color("#eef6fc"))
	var desc := _label(column, mission.objective if mission else "You completed the five-day Linux and networking investigation. Your next chapter will expand the network lab.", 15, Color("#a9bfd0"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var tasks: Array = _current_tasks()
	var progress := _label(column, "Progress: %d / %d tasks" % [_count_completed(tasks), tasks.size()], 15, Color("#74e3bc"))
	progress.name = "MissionProgress"
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	column.add_child(list)
	for task in tasks:
		var row := HBoxContainer.new()
		var mark := "✓" if completed.has(task.id) else "○"
		var color := Color("#60e9b2") if completed.has(task.id) else Color("#849aaa")
		_label(row, mark, 18, color)
		var title := _label(row, task.title, 15, Color("#d8e4ee"))
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(row)
	var lesson := _panel_style(Color("#102337"), Color("#1b5960"))
	var learning_panel := PanelContainer.new()
	learning_panel.add_theme_stylebox_override("panel", lesson)
	column.add_child(learning_panel)
	var learn_label := _label(learning_panel, _next_learning_text(), 14, Color("#b4cddd"))
	learn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var action := _button(column, "OPEN SIMULATED TERMINAL", func(): _show_app("terminal"))
	action.custom_minimum_size.y = 46

func _next_learning_text() -> String:
	for task in _current_tasks():
		if not completed.has(task.id):
			return "LEARNING TIP\n" + task.learn
	return "MISSION COMPLETE\nYou completed this chapter. The next mission is ready."

func _mission_data() -> Dictionary:
	if campaign_day < 1 or campaign_day > 10: return {}
	if campaign_day == 1: return {"title":"First Contact", "objective":"Identify yourself and create a small notes folder on the virtual workstation."}
	if campaign_day == 2: return {"title":"System Explorer", "objective":"Create a private file, set its permissions, inspect them, then change its owner with simulated sudo."}
	if campaign_day == 3: return {"title":"The Network", "objective":"Inspect your workstation network identity and confirm that the local gateway responds."}
	if campaign_day == 4: return {"title":"Network Tools", "objective":"Use ip, ss, traceroute, and network diagnostic tools."}
	if campaign_day == 5: return {"title":"Packet Hunter", "objective":"Capture simulated traffic, inspect a packet, and stop the capture."}
	return {}

func _current_tasks() -> Array:
	match campaign_day:
		1: return MISSION_TASKS
		2: return DAY2_TASKS
		3: return DAY3_TASKS
		4: return DAY4_TASKS
		5: return DAY5_TASKS
		6: return DAY6_TASKS
		7: return DAY7_TASKS
		8: return DAY8_TASKS
		9: return DAY9_TASKS
		10: return DAY10_TASKS
	return []

func _all_tasks() -> Array:
	var result: Array = []
	result.append_array(MISSION_TASKS)
	result.append_array(DAY2_TASKS)
	result.append_array(DAY3_TASKS)
	result.append_array(DAY4_TASKS)
	result.append_array(DAY5_TASKS)
	result.append_array(DAY6_TASKS)
	result.append_array(DAY7_TASKS)
	result.append_array(DAY8_TASKS)
	result.append_array(DAY9_TASKS)
	result.append_array(DAY10_TASKS)
	return result

func _count_completed(tasks: Array) -> int:
	var count := 0
	for task in tasks:
		if completed.has(task.id): count += 1
	return count

func _refresh_mission_hud() -> void:
	var mission := _mission_data()
	if mission_header:
		mission_header.text = "CAMPAIGN COMPLETE" if mission.is_empty() else "DAY %02d  /  %s" % [campaign_day, mission.title.to_upper()]
	if mission_summary:
		mission_summary.text = "You completed the five-day Linux and networking investigation." if mission.is_empty() else "%s  •  %d/%d tasks complete" % [mission.objective, _count_completed(_current_tasks()), _current_tasks().size()]

func _render_terminal(column: VBoxContainer) -> void:
	_label(column, "SIMULATED SHELL  /  player@kali", 13, Color("#57dec0"))
	_label(column, "Terminal", 29, Color("#eef6fc"))
	terminal_output = RichTextLabel.new()
	terminal_output.bbcode_enabled = true
	terminal_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_output.custom_minimum_size.y = 280
	terminal_output.add_theme_stylebox_override("normal", _panel_style(Color("#06101a"), Color("#193748")))
	if terminal_lines.is_empty():
		terminal_lines.append("[color=#59e6bd]Welcome, %s.[/color]\nType [color=#7bd7ff]help[/color]. This environment simulates a Kali workstation for learning purposes only." % profile_name)
	terminal_output.text = "\n\n".join(terminal_lines)
	column.add_child(terminal_output)
	var form := HBoxContainer.new()
	column.add_child(form)
	terminal_input = LineEdit.new()
	terminal_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	terminal_input.placeholder_text = "Type a mission command, such as whoami"
	terminal_input.text_submitted.connect(_run_command)
	terminal_input.gui_input.connect(_handle_terminal_history)
	form.add_child(terminal_input)
	var run := _button(form, "RUN", func(): _run_command(terminal_input.text))
	run.custom_minimum_size = Vector2(110, 44)
	_label(column, "Type help to see supported commands for the current mission.", 13, Color("#8299aa"))

func _run_command(raw: String) -> void:
	var command := raw.strip_edges().to_lower().replace("  ", " ")
	if command.is_empty():
		return
	if not is_instance_valid(terminal_output):
		return
	if is_instance_valid(terminal_input): terminal_input.clear()
	terminal_history.append(raw)
	history_cursor = terminal_history.size()
	var output := ""
	match command:
		"help": output = _help_text()
		"whoami": output = profile_name.to_lower()
		"pwd": output = "/home/%s" % profile_name.to_lower()
		"ls": output = _list_directory(false)
		"ls -l lab1/": output = _list_directory(true)
		"mkdir lab1":
			if files.has("lab1"): output = "mkdir: cannot create directory 'lab1': File exists"
			else:
				files["lab1"] = {"type":"dir", "mode":"0755", "owner":profile_name.to_lower()}
				output = "Created /home/%s/lab1" % profile_name.to_lower()
		"touch lab1/notes.txt", "touch lab1/secret.txt":
			if not files.has("lab1"): output = "touch: lab1: No such directory. Create it first."
			else:
				var file_name := command.trim_prefix("touch lab1/")
				files["lab1/" + file_name] = {"type":"file", "content":"", "mode":"0644", "owner":profile_name.to_lower()}
				output = "Created /home/%s/lab1/%s" % [profile_name.to_lower(), file_name]
		"cat lab1/notes.txt":
			output = String(files.get("lab1/notes.txt", {}).get("content", "cat: lab1/notes.txt: No such file. Create it first."))
		"chmod 600 lab1/secret.txt":
			if not files.has("lab1/secret.txt"): output = "chmod: cannot access 'lab1/secret.txt': No such file"
			else:
				files["lab1/secret.txt"].mode = "0600"
				output = "Permissions updated: 0600"
		"sudo chown root lab1/secret.txt":
			if not files.has("lab1/secret.txt"): output = "chown: cannot access 'lab1/secret.txt': No such file"
			elif files["lab1/secret.txt"].mode != "0600": output = "Complete chmod 600 first."
			else:
				files["lab1/secret.txt"].owner = "root"
				output = "[sudo] simulated privilege escalation granted for this command\nOwner changed to root; session returned to %s." % profile_name.to_lower()
		"ip addr", "ip addr eth0": output = _network_interfaces(command.ends_with("eth0"))
		"hostnamectl": output = "Static hostname: kali\nOperating System: HACKER ROOT simulated Linux\nKernel: 6.6.0-game\nArchitecture: x86_64"
		"ss": output = "State  Local Address:Port  Service\nLISTEN 192.168.1.10:22  ssh\nLISTEN 192.168.1.60:80  http"
		"ping gateway.local": output = _simulate_ping("gateway.local", "192.168.1.1", 2)
		"ping target.local": output = _simulate_ping("target.local", "192.168.1.60", 42)
		"traceroute scanme.hackeroot.local": output = "traceroute to scanme.hackeroot.local (192.168.1.50)\n1  192.168.1.1  2 ms\n2  192.168.1.50  15 ms"
		"capture start":
			capture_active = true
			packet_events.clear()
			output = "Capture started on simulated eth0. No host traffic is observed."
		"capture stop":
			capture_active = false
			output = "%d simulated packets captured." % packet_events.size()
		"packets": output = _packet_listing()
		"inspect 1": output = _inspect_packet(0)
		_: output = "%s: command not found. Type help for supported simulated commands." % command.split(" ")[0]
	var task := _current_tasks().filter(func(item): return item.command == command)
	if not task.is_empty() and not output.begins_with("chmod:") and not output.begins_with("touch:") and not output.begins_with("cat:") and not output.begins_with("chown:") and not output.begins_with("Complete") and not output.begins_with("inspect:") and not output.begins_with("packets:"):
		var task_id: String = task[0].id
		if not completed.has(task_id) and _validate_task_result(command):
			completed.append(task_id)
			var current_tasks := _current_tasks()
			if _count_completed(current_tasks) == current_tasks.size():
				var completed_title: String = _mission_data().title
				output += "\n\nMISSION COMPLETE — %s" % completed_title
				campaign_day = mini(campaign_day + 1, 6)
				_apply_day_look()
				if campaign_day == 6:
					output += "\nCAMPAIGN DAYS 1–5 COMPLETE"
					_show_toast("FIVE DAY CAMPAIGN COMPLETE  •  NICE WORK")
				else:
					_show_toast("%s COMPLETE  •  DAY %02d UNLOCKED" % [completed_title.to_upper(), campaign_day])
			_save_game()
			_refresh_mission_hud()
			if current_app == "mission": _show_app("mission")
		else:
			_save_game()
	_append_terminal("[color=#6be5be]%s@kali:~$[/color] %s\n%s" % [profile_name.to_lower(), raw, output])
	if current_app == "packets": _show_app("packets")

func _validate_task_result(command: String) -> bool:
	if command == "packets": return not packet_events.is_empty()
	if command == "inspect 1": return not packet_events.is_empty()
	if command == "ping target.local" and campaign_day == 5: return capture_active and not packet_events.is_empty()
	if command == "ls -l lab1/": return files.has("lab1/secret.txt") and files["lab1/secret.txt"].mode == "0600"
	return true

func _help_text() -> String:
	var lines := ["Supported simulated commands:"]
	for task in _current_tasks(): lines.append("  " + task.command)
	lines.append("  help")
	return "\n".join(lines)

func _list_directory(long: bool) -> String:
	var entries := ["Desktop/", "Documents/"]
	if files.has("lab1"): entries.append("lab1/")
	if files.has("lab1/notes.txt"): entries.append("lab1/notes.txt")
	if files.has("lab1/secret.txt"): entries.append("lab1/secret.txt")
	if not long: return "    ".join(entries)
	var rows := []
	for entry in entries:
		if entry == "lab1/secret.txt": rows.append("-%s  %s  %s" % [files[entry].mode, files[entry].owner, entry.get_file()])
		else: rows.append("drwxr-xr-x  player  %s" % entry if entry.ends_with("/") else "-rw-r--r--  player  %s" % entry)
	return "\n".join(rows)

func _network_interfaces(single: bool) -> String:
	if single: return "eth0: UP\n  inet 192.168.1.10/24\n  ether 00:1a:2b:3c:4d:5e"
	return "eth0: UP  192.168.1.10/24  00:1a:2b:3c:4d:5e\nlo: UP  127.0.0.1/8"

func _simulate_ping(host: String, address: String, latency: int) -> String:
	if capture_active:
		packet_events.append({"protocol":"ICMP", "src":"192.168.1.10", "dst":address, "size":64})
		packet_events.append({"protocol":"ICMP", "src":address, "dst":"192.168.1.10", "size":64})
	return "PING %s (%s)\n64 bytes from %s: icmp_seq=1 ttl=64 time=%dms\n1 packet transmitted, 1 received" % [host, address, address, latency]

func _packet_listing() -> String:
	if packet_events.is_empty(): return "packets: no packets captured. Start capture and generate a simulated ping first."
	var rows := []
	for index in range(packet_events.size()):
		var packet: Dictionary = packet_events[index]
		rows.append("%d  %s  %s → %s  %d bytes" % [index + 1, packet.protocol, packet.src, packet.dst, packet.size])
	return "\n".join(rows)

func _inspect_packet(index: int) -> String:
	if index < 0 or index >= packet_events.size(): return "inspect: packet not found"
	var packet: Dictionary = packet_events[index]
	return "Frame %d\nEthernet II\nIPv4: %s → %s\nProtocol: %s\nLength: %d bytes" % [index + 1, packet.src, packet.dst, packet.protocol, packet.size]

func _render_files(command: String) -> void:
	_list(command, terminal_output)

func _render_network(command: String) -> void:
	var output := ""
	match command:
		"ip addr":
			output = "eth0: UP\n  inet 192.168.1.10/24\n  ether 00:1a:2b:3c:4d:5e"
		"ping gateway.local":
			output = _simulate_ping("gateway.local", "192.168.1.1", 2)
		"ss":
			output = "LISTEN 0    128    0.0.0.0:22   0.0.0.0:*\nLISTEN 0    128    127.0.0.1:3306   0.0.0.0:*"
		"traceroute scanme.hackeroot.local": output = "traceroute to scanme.hackeroot.local (192.168.1.50), 30 hops max\n1  192.168.1.1 (192.168.1.1)  2.123 ms\n2  192.168.1.50 (192.168.1.50)  15 ms"
		_else:
			output = "network: command not found. Use: ip addr, ping, ss, traceroute"
		terminal_output.add_text("\n>" + command + "\n" + output + "\n")
		if not output.begins_with("Error") and not output.begins_with("Usage") and not output.begins_with("Usage"):
			_check_mission_task("ip", input)
			_refresh_mission_hud()

func _render_packets(column: VBoxContainer) -> void:
	_label(column, "PACKET INSPECTOR  /  SIMULATED TRAFFIC", 13, Color("#57dec0"))
	_label(column, "Packet lab", 29, Color("#eef6fc"))
	_label(column, "Run a simulated ping to capture packets. Packet headers will be derived from simulated traffic.", 15, Color("#a9bfd0"))
	var table := PanelContainer.new()
	table.add_theme_stylebox_override("panel", _panel_style(Color("#07111d"), Color("#17364a")))
	table.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(table)
	var data := _vbox(table, 12)
	if packet_events.is_empty():
		_label(data, "No packets captured yet. Use `capture start` and `ping` to capture packets.", 16, Color("#8098aa"))
	else:
		for index in range(packet_events.size()):
			var packet: Dictionary = packet_events[index]
			_label(data, "%d   %s   %s → %s   %d bytes" % [index + 1, packet.protocol, packet.src, packet.dst, packet.size], 15, Color("#91e7cf"))
	_button(column, "GENERATE SAFE PING", _generate_safe_ping)

func _generate_safe_ping() -> void:
	_run_command("ping gateway.local")
	_show_app("packets")

func _append_terminal(text: String) -> void:
	terminal_lines.append(text)
	if terminal_lines.size() > 100:
		terminal_lines.pop_front()
	terminal_output.append_text("\n\n" + text)
	terminal_output.scroll_to_line(terminal_output.get_line_count())

func _handle_terminal_history(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_UP and not terminal_history.is_empty():
		history_cursor = maxi(0, history_cursor - 1)
		terminal_input.text = terminal_history[history_cursor]
		terminal_input.caret_column = terminal_input.text.length()
	elif event.keycode == KEY_DOWN and not terminal_history.is_empty():
		history_cursor = mini(terminal_history.size(), history_cursor + 1)
		terminal_input.text = "" if history_cursor >= terminal_history.size() else terminal_history[history_cursor]
		terminal_input.caret_column = terminal_input.text.length()

func _open_workstation() -> void:
	if not desktop.visible:
		desktop.visible = true
		world_ui.visible = false
		_show_app("mission")
		player.set_active(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func open_workstation(app: String = "mission") -> void:
	_open_workstation()
	_show_app(app)

func _close_workstation() -> void:
	desktop.visible = false
	world_ui.visible = true
	player.set_active(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _show_title() -> void:
	if save_exists and is_instance_valid(player):
		_save_game()
	menu_screen.visible = true
	create_screen.visible = false
	desktop.visible = false
	player.set_active(false)
	world_ui.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var continue_button := _find_button(menu_screen, "CONTINUE CAMPAIGN")
	if continue_button: continue_button.disabled = not save_exists

func _show_character_creation() -> void:
	menu_screen.visible = false
	create_screen.visible = true
	player.set_active(false)
	world_ui.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _start_new_campaign() -> void:
	var name_field := create_screen.find_child("Callsign", true, false) as LineEdit
	var outfit_select := create_screen.find_child("OutfitStyle", true, false) as OptionButton
	var head_select := create_screen.find_child("HeadStyle", true, false) as OptionButton
	profile_name = name_field.text.strip_edges()
	if profile_name.is_empty(): profile_name = "Operator"
	profile_name = profile_name.left(20)
	outfit_style = OUTFITS[outfit_select.selected]
	head_style = HEAD_STYLES[head_select.selected]
	completed.clear()
	files.clear()
	terminal_lines.clear()
	terminal_history.clear()
	history_cursor = 0
	campaign_day = 1
	capture_active = false
	packet_events.clear()
	player.position = Vector3(0,0.1,8)
	_apply_character_look()
	_update_hud_name()
	create_screen.visible = false
	menu_screen.visible = false
	world_ui.visible = true
	player.set_active(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_save_game()

func _continue_campaign() -> void:
	menu_screen.visible = false
	create_screen.visible = false
	world_ui.visible = true
	_apply_character_look()
	_update_hud_name()
	player.set_active(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_save_game()

func _update_hud_name() -> void:
	var label := hud.find_child("CallsignHud", true, false) as Label
	if label: label.text = profile_name

func _process(_delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(interaction_label):
		return
	_update_3d_world(_delta)
	var player_ground := Vector2(player.global_position.x,player.global_position.z)
	var near_mentor := player_ground.distance_to(Vector2(3.5,4.0)) < 2.7
	var near_console := player_ground.distance_to(Vector2(-2.8,3.6)) < 2.7
	if near_mentor and player.active and not desktop.visible:
		interaction_label.text = "[E]  TALK TO MIRA"
	elif near_console and player.active and not desktop.visible:
		interaction_label.text = "[E]  ACCESS VIRTUAL WORKSTATION"
	else:
		interaction_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not desktop.visible and player.active:
		var player_ground := Vector2(player.global_position.x,player.global_position.z)
		if player_ground.distance_to(Vector2(3.5,4.0)) < 2.7:
			_open_dialogue()
		elif player_ground.distance_to(Vector2(-2.8,3.6)) < 2.7:
			_open_workstation()
	elif event.is_action_pressed("pause_menu"):
		if dialogue_panel.visible:
			_close_dialogue()
		elif desktop.visible:
			_close_workstation()
		elif not menu_screen.visible and not create_screen.visible:
			_show_title()

func _save_game() -> void:
	var payload := {
		"version": 2,
		"profile": {
			"name": profile_name,
			"avatar": avatar_color.to_html(),
			"accent": accent_color.to_html(),
			"outfit": outfit_style,
			"head": head_style
		},
		"position": [player.position.x, player.position.y, player.position.z],
		"completed": completed,
		"files": files,
		"campaign_day": campaign_day,
		"capture_active": capture_active,
		"packet_events": packet_events
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(payload))
		save_exists = true

func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not [1,2].has(int(parsed.get("version",0))):
		return
	var profile: Dictionary = parsed.get("profile", {})
	profile_name = String(profile.get("name", "Operator"))
	avatar_color = Color.from_string(String(profile.get("avatar", "#40d9c0")), AVATARS[0])
	accent_color = Color.from_string(String(profile.get("accent", ACCENTS[0].to_html())), ACCENTS[0])
	var saved_outfit := String(profile.get("outfit", OUTFITS[0]))
	var saved_head := String(profile.get("head", HEAD_STYLES[0]))
	outfit_style = saved_outfit if OUTFITS.has(saved_outfit) else OUTFITS[0]
	head_style = saved_head if HEAD_STYLES.has(saved_head) else HEAD_STYLES[0]
	_apply_character_look()
	completed.clear()
	for task_id in parsed.get("completed", []):
		if _all_tasks().any(func(task): return task.id == task_id) and not completed.has(task_id):
			completed.append(task_id)
	files = parsed.get("files", {}) if typeof(parsed.get("files", {})) == TYPE_DICTIONARY else {}
	campaign_day = clampi(int(parsed.get("campaign_day", 1)), 1, 6)
	capture_active = bool(parsed.get("capture_active", false))
	packet_events.clear()
	for packet in parsed.get("packet_events", []):
		if typeof(packet) == TYPE_DICTIONARY and packet.has("src") and packet.has("dst"):
			packet_events.append(packet)
	var saved_position: Array = parsed.get("position", [0,0.1,8])
	if int(parsed.get("version",1)) == 2 and saved_position.size() == 3:
		player.position = Vector3(clampf(float(saved_position[0]),-33.0,33.0),maxf(float(saved_position[1]),0.1),clampf(float(saved_position[2]),-27.0,27.0))
	else:
		player.position = Vector3(0,0.1,8)
	save_exists = true
	_refresh_mission_hud()
	_apply_day_look()

func _screen_layer(node_name: String) -> Control:
	var root := Control.new()
	root.name = node_name
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)
	return root

func _card(parent: Control, size: Vector2, anchor: Vector2, minimum: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.anchor_left = anchor.x
	panel.anchor_right = anchor.x
	panel.anchor_top = anchor.y
	panel.anchor_bottom = anchor.y
	panel.offset_left = -size.x / 2
	panel.offset_right = size.x / 2
	panel.offset_top = -minimum.y / 2
	panel.offset_bottom = -minimum.y / 2
	panel.custom_minimum_size = minimum
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#091522ed"), Color("#24777a")))
	parent.add_child(panel)
	return panel

func _vbox(parent: Control, separation: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	parent.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	margin.add_child(box)
	return box

func _label(parent: Control, text: String, size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	result.horizontal_alignment = alignment
	parent.add_child(result)
	return result

func _button(parent: Control, text: String, action: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size.y = 48
	result.add_theme_font_size_override("font_size", 14)
	result.add_theme_color_override("font_color", Color("#e5f3fa"))
	result.add_theme_stylebox_override("normal", _panel_style(Color("#123348"), Color("#236a76")))
	result.add_theme_stylebox_override("hover", _panel_style(Color("#18516a"), Color("#52d9c2")))
	result.add_theme_stylebox_override("pressed", _panel_style(Color("#0d293a"), Color("#52d9c2")))
	result.pressed.connect(action)
	parent.add_child(result)
	return result

func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _find_button(root: Node, text: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.text == text: return button
	return null