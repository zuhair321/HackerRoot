extends Node3D

const KALI_VM_SCRIPT := preload("res://scripts/workstation/kali_vm_controller.gd")

const SAVE_PATH := "user://hacker_root_save.json"
const CYAN := Color("#41eaff")
const MAGENTA := Color("#f24cd8")
const TEAL := Color("#4cf2cf")
const AMBER := Color("#ffb952")
const VIOLET := Color("#9364ff")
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

const KIT_PLATFORMS := "res://assets/models/cyber_kit/Platforms/"
const KIT_PICKUPS := "res://assets/models/cyber_kit/Pickups and Objects/"
const ENVIRONMENT_MODELS := "res://assets/models/environment/"

const CYBER_DRONE := preload("res://assets/models/freegameui/cyber_drone/cyber-drone-kit.glb")
const HOLO_PROJECTOR := preload("res://assets/models/freegameui/hologram_projector/cyber-hologram-projector-kit.glb")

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
		var res: Resource = load(paths[key]) if ResourceLoader.exists(paths[key]) else null
		if is_instance_valid(res):
			player.stream = res
			player.autoplay = false
			player.loop = (key == "rain" or key == "neon_hum")
		add_child(player)
		_audio_players[key] = player

func play_audio(name: String) -> void:
	var player: AudioStreamPlayer = _audio_players.get(name) as AudioStreamPlayer
	if is_instance_valid(player):
		player.stop()
		player.play()

func stop_audio(name: String) -> void:
	var player: AudioStreamPlayer = _audio_players.get(name) as AudioStreamPlayer
	if is_instance_valid(player):
		player.stop()

func set_audio_volume(name: String, volume: float) -> void:
	var player: AudioStreamPlayer = _audio_players.get(name) as AudioStreamPlayer
	if is_instance_valid(player):
		player.volume_db = volume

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
const DAY6_TASKS := [
	{"id":"d6_nmap","command":"nmap -sV scanme.hackeroot.local","title":"Service version scan","learn":"Nmap -sV probes open ports to identify service versions."},
	{"id":"d6_nmap_ping","command":"nmap -sn 192.168.1.0/24","title":"Ping-scan subnet","learn":"nmap -sn discovers live hosts without port scanning."},
	{"id":"d6_nmap_ports","command":"nmap -p 1-1000 target.local","title":"Port scan target.local","learn":"Scan the first 1000 TCP ports on a target host."},
	{"id":"d6_nmap_os","command":"nmap -O scanme.hackeroot.local","title":"OS fingerprinting","learn":"nmap -O attempts to guess the target operating system."}
]
const DAY7_TASKS := [
	{"id":"d7_recon_list","command":"nmap -sV -p- scanme.hackeroot.local","title":"Full port version scan","learn":"Scan all 65535 ports with service version detection."},
	{"id":"d7_recon_dns","command":"nslookup scanme.hackeroot.local","title":"DNS resolution","learn":"nslookup queries DNS records for a hostname."},
	{"id":"d7_recon_whois","command":"whois scanme.hackeroot.local","title":"WHOIS lookup","learn":"WHOIS returns registration data for a domain."},
	{"id":"d7_recon_report","command":"cat lab1/recon_notes.txt","title":"Read recon notes","learn":"cat displays file contents to the terminal."}
]
const DAY8_TASKS := [
	{"id":"d8_web_http","command":"curl -I http://scanme.hackeroot.local","title":"Fetch HTTP headers","learn":"curl -I retrieves only the HTTP response headers."},
	{"id":"d8_web_https","command":"curl -kI https://scanme.hackeroot.local","title":"Fetch HTTPS headers","learn":"curl -k ignores certificate errors for HTTPS."},
	{"id":"d8_web_status","command":"curl -s -o /dev/null -w \"%{http_code}\" http://target.local","title":"Check HTTP status code","learn":"curl -w prints custom output on request completion."},
	{"id":"d8_web_header","command":"curl -sI http://scanme.hackeroot.local | grep -i server","title":"Extract Server header","learn":"grep filters command output for matching lines."}
]
const DAY9_TASKS := [
	{"id":"d9_web_elements","command":"cat lab1/web_elements.html","title":"Read DOM snapshot","learn":"cat displays the contents of an HTML snapshot file."},
	{"id":"d9_web_network","command":"cat lab1/web_network.log","title":"Read network log","learn":"Network logs record request timing and response codes."},
	{"id":"d9_web_cookies","command":"cat lab1/web_cookies.txt","title":"Read cookie values","learn":"Cookies are small data stores sent by servers."},
	{"id":"d9_web_storage","command":"cat lab1/web_storage.json","title":"Read browser storage","learn":"JSON is a common format for browser storage data."}
]
const DAY10_TASKS := [
	{"id":"d10_web_dir","command":"gobuster dir -u http://scanme.hackeroot.local -w /usr/share/wordlists/dirb/common.txt","title":"Directory discovery","learn":"gobuster enumerates hidden directories and files."},
	{"id":"d10_web_robots","command":"curl -s http://scanme.hackeroot.local/robots.txt","title":"Fetch robots.txt","learn":"robots.txt tells crawlers which paths to avoid."},
	{"id":"d10_web_sitemap","command":"curl -s http://scanme.hackeroot.local/sitemap.xml","title":"Fetch sitemap.xml","learn":"sitemap.xml lists a site's public pages."},
	{"id":"d10_web_hidden","command":"curl -sI http://scanme.hackeroot.local/.hidden","title":"Probe hidden directory","learn":"Hidden directories often expose admin or dev pages."}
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
var recon_drone: Node3D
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
var terminal_prompt_label: RichTextLabel
var terminal_title_label: Label
var kali_vm: Node
var kali_vm_status: Label
var kali_vm_progress: Label
var kali_vm_screen: TextureRect
var kali_vm_download_button: Button
var kali_vm_boot_button: Button
var kali_vm_stop_button: Button
var terminal_lines: Array[String] = []
var terminal_history: Array[String] = []
var history_cursor := 0
var files: Dictionary = {}
var terminal_cwd := ""
var terminal_previous_cwd := ""
var save_exists := false

func _ready() -> void:
	kali_vm = KALI_VM_SCRIPT.new()
	add_child(kali_vm)
	kali_vm.status_changed.connect(_on_kali_vm_status)
	kali_vm.download_progress.connect(_on_kali_vm_download_progress)
	kali_vm.framebuffer_changed.connect(_on_kali_vm_framebuffer)
	kali_vm.vm_state_changed.connect(_refresh_kali_vm_controls)
	world_camera = $Camera3D
	player = CyberCharacter.new()
	player.name = "Player"
	add_child(player)
	player.active = true
	_build_world()
	_batch_static_boxes_under(self)
	_build_interface()
	_load_save()
	_ensure_virtual_home()
	_show_title()
	_init_audio()

func _build_world() -> void:
	_build_ground_and_paths()
	_build_perimeter_wall()
	_build_landmark_home(Vector3(0, 0, -10), CYAN, "HACKER ROOT")
	_build_landmark_server(Vector3(0, 0, -30), CYAN)
	_build_city_wings()
	_build_landmark_station(Vector3(20, 0, -8), TEAL)
	_build_mentor(Vector3(2.8, 0, -1.8))
	_build_street_console(Vector3(-3.2, 0, -5.6))
	_build_training_gate(Vector3(11.3, 0, -11.2))
	_build_mission_marker()
	_build_trees_and_bushes()
	_build_foliage()
	_build_side_network_nodes()
	_build_side_signage()

func _build_perimeter_wall() -> void:
	# Circular skyline barrier around the full playable plaza. Keep it open at
	# the top so the city sky and distant towers remain visible.
	var wall_root := Node3D.new()
	wall_root.name = "TexturedPerimeterWall"
	wall_root.position = Vector3(0.0,0.0,-8.0)
	add_child(wall_root)
	var radius := 46.0
	var wall_height := 10.5
	var wall_mesh := CylinderMesh.new()
	wall_mesh.top_radius = radius
	wall_mesh.bottom_radius = radius
	wall_mesh.height = wall_height
	wall_mesh.radial_segments = 96
	wall_mesh.cap_top = false
	wall_mesh.cap_bottom = false
	var wall := MeshInstance3D.new()
	wall.name = "CircularFacade"
	wall.mesh = wall_mesh
	wall.position.y = wall_height * 0.5
	var wall_material := _facade_material(Color("#8ea7c8"),0.12)
	wall_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	wall_material.emission_enabled = true
	wall_material.emission = Color("#263e61")
	wall_material.emission_energy_multiplier = 0.38
	wall.material_override = wall_material
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall_root.add_child(wall)
	for band_y in [0.24,3.4,6.8,10.1]:
		var band_mesh := CylinderMesh.new()
		band_mesh.top_radius = radius + 0.10
		band_mesh.bottom_radius = radius + 0.10
		band_mesh.height = 0.10 if band_y < 9.0 else 0.16
		band_mesh.radial_segments = 96
		band_mesh.cap_top = false
		band_mesh.cap_bottom = false
		var band := MeshInstance3D.new()
		band.name = "PerimeterArmorBand"
		band.mesh = band_mesh
		band.position.y = band_y
		band.material_override = _cyber_steel_material(Color("#a8c0d9"),Color("#16435a"))
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall_root.add_child(band)
	var accent_mesh := CylinderMesh.new()
	accent_mesh.top_radius = radius + 0.19
	accent_mesh.bottom_radius = radius + 0.19
	accent_mesh.height = 0.055
	accent_mesh.radial_segments = 96
	accent_mesh.cap_top = false
	accent_mesh.cap_bottom = false
	var accent_ring := MeshInstance3D.new()
	accent_ring.name = "PerimeterNeonRing"
	accent_ring.mesh = accent_mesh
	accent_ring.position.y = 8.8
	accent_ring.material_override = _glow_mat(Color("#39dff5"),1.25)
	accent_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall_root.add_child(accent_ring)
	for index in range(48):
		var angle := TAU * float(index) / 48.0
		var support := MeshInstance3D.new()
		var support_mesh := BoxMesh.new()
		support_mesh.size = Vector3(0.38,wall_height,0.62)
		support.name = "PerimeterWallPier"
		support.mesh = support_mesh
		support.position = Vector3(sin(angle)*(radius+0.04),wall_height*0.5,cos(angle)*(radius+0.04))
		support.rotation.y = angle
		support.material_override = _cyber_steel_material(Color("#a9bfd4"),Color("#173d52"))
		support.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wall_root.add_child(support)

func _build_ground_and_paths() -> void:
	var concrete := _world_material(Color("#b7c4d8"), 0.30)
	concrete.albedo_texture = load("res://assets/textures/wet_granite_albedo.png") as Texture2D
	concrete.roughness_texture = load("res://assets/textures/wet_granite_roughness.png") as Texture2D
	concrete.normal_texture = load("res://assets/textures/wet_granite_normal.png") as Texture2D
	concrete.normal_enabled = true
	concrete.normal_scale = 0.52
	concrete.albedo_color = Color.WHITE
	concrete.metallic = 0.06
	concrete.roughness = 0.32
	concrete.emission_enabled = true
	concrete.emission = Color("#26364c")
	concrete.emission_energy_multiplier = 0.22
	concrete.uv1_triplanar = true
	concrete.uv1_world_triplanar = true
	concrete.uv1_scale = Vector3(0.27, 0.27, 0.27)

	var floor := _world_box(self, "PlazaFloor", Vector3(0, -0.08, -8), Vector3(130, 0.16, 120), Color.WHITE)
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

	var joint := _world_material(Color("#131f35"), 0.72, Color("#08162b"))
	joint.emission_energy_multiplier = 0.48
	for i in range(-6, 7):
		var jx := float(i) * 10.0
		if jx == 0:
			continue
		_box("ExpansionJoint", Vector3(jx, 0.012, 0), Vector3(0.04, 0.024, 120), joint, false, false)
		_box("ExpansionJointZ", Vector3(0, 0.012, -24 + float(i) * 8.0), Vector3(130, 0.024, 0.04), joint, false, false)

	var grating := _world_material(Color("#dbe9f5"), 0.30)
	grating.albedo_texture = load("res://assets/textures/cyber_steel_albedo.png") as Texture2D
	grating.roughness_texture = load("res://assets/textures/cyber_steel_roughness.png") as Texture2D
	grating.normal_texture = load("res://assets/textures/cyber_steel_normal.png") as Texture2D
	grating.normal_enabled = true
	grating.normal_scale = 0.12
	grating.uv1_triplanar = true
	grating.uv1_world_triplanar = true
	grating.uv1_scale = Vector3(0.38,0.38,0.38)
	grating.metallic = 0.56
	grating.metallic_specular = 0.80
	for side in [-1.0, 1.0]:
		_box("GratingEdge", Vector3(side * 5.6, 0.025, 0), Vector3(0.30, 0.04, 124), grating, false, false)

	# A visible four-metre paver grid makes the walkable plaza read as wet stone tile.
	var paver_seam := _world_material(Color("#293746"),0.88)
	for x in range(-16,17,8):
		_box("PaverJointX",Vector3(float(x),0.009,-8.0),Vector3(0.018,0.012,52.0),paver_seam,false,false)
	for z in range(-32,17,8):
		_box("PaverJointZ",Vector3(0.0,0.009,float(z)),Vector3(40.0,0.012,0.018),paver_seam,false,false)

	var floor_neon := _glow_mat(CYAN, 1.4)
	for i in range(-4, 5):
		var lz := -16 + float(i) * 8.0
		if absf(lz) > 16:
			continue
		for side in [-1.0, 1.0]:
			_box("FloorNeon", Vector3(side * 4.6, 0.028, lz), Vector3(0.06, 0.03, 0.9), floor_neon, false, false)

	var plinth := _facade_material(Color("#c5d8ee"),0.24)
	plinth.normal_scale = 0.24
	plinth.roughness = 0.58
	var plinth_cap := _cyber_steel_material(Color("#afc6dc"),Color("#28647f"))
	plinth_cap.uv1_scale = Vector3(2.0,2.0,1.0)

	for cx in [-12.0, 12.0]:
		for cz in [-12.0, -4.0, 4.0, 12.0]:
			_box("TexturedHardwarePlinth", Vector3(cx, 1.0, cz), Vector3(2.2, 2.0, 2.2), plinth, true, false)
			_box("TexturedPlinthCap", Vector3(cx, 2.0, cz), Vector3(2.4, 0.04, 2.4), plinth_cap, false, false)

	var puddle_materials: Array[StandardMaterial3D] = []
	for reflection_color in [Color("#28baff"), Color("#e94edb"), Color("#ffb766"), Color("#4df2d0")]:
		var reflection := _world_material(Color(reflection_color.r, reflection_color.g, reflection_color.b, 0.32), 0.12, reflection_color)
		reflection.metallic = 0.12
		reflection.emission_energy_multiplier = 1.10
		puddle_materials.append(reflection)
	var puddle := _world_material(Color("#1c2d54"), 0.15, Color("#101d42"))
	puddle.metallic = 0.08
	puddle.normal_texture = load("res://assets/textures/wet_pavers_normal.png") as Texture2D
	puddle.normal_enabled = true
	puddle.normal_scale = 0.05
	puddle.uv1_triplanar = true
	puddle.uv1_world_triplanar = true
	puddle.uv1_scale = Vector3(0.06, 0.06, 0.06)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	var i := 0
	while i < 24:
		var px := rng.randf_range(-5.0, 5.0)
		var pz := rng.randf_range(-22.0, 13.0)
		if absf(px) < 1.1 and pz > 2.0:
			continue
		var pz_vec := Vector3(px, 0.018, pz)
		var sz := Vector3(rng.randf_range(1.2, 2.8), 0.018, rng.randf_range(0.55, 1.65))
		var pd := MeshInstance3D.new()
		pd.name = "RainPuddle"
		var puddle_mesh := PlaneMesh.new()
		puddle_mesh.size = Vector2(sz.x, sz.z)
		pd.mesh = puddle_mesh
		pd.position = pz_vec
		pd.material_override = puddle
		add_child(pd)
		pd.rotation.y = rng.randf_range(0, TAU)
		var shine_size := Vector3(sz.x * rng.randf_range(0.58, 0.92), 0.006, sz.z * 0.42)
		var shine := MeshInstance3D.new()
		shine.name = "NeonPuddleReflection"
		var shine_mesh := PlaneMesh.new()
		shine_mesh.size = Vector2(shine_size.x, shine_size.z)
		shine.mesh = shine_mesh
		shine.position = Vector3(px, 0.031, pz)
		shine.material_override = puddle_materials[i % puddle_materials.size()]
		add_child(shine)
		shine.rotation.y = pd.rotation.y + rng.randf_range(-0.18, 0.18)
		i += 1

	var pipe := _world_material(Color("#1a2236"), 0.50)
	pipe.metallic = 0.60
	pipe.metallic_specular = 0.70
	for z in [-6.0, 0.0, 6.0]:
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipe", Vector3(-6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), Color.WHITE, CYAN)
		_spawn_kit_model(self, KIT_PLATFORMS + "Pipe_2.gltf", "ConduitPipeEast", Vector3(6.8, 0.07, z), Vector3(0, 90, 0), Vector3(0.95, 0.95, 0.95), Color.WHITE, CYAN)

func _build_landmark_home(origin: Vector3, neon: Color, sign_text: String) -> void:
	var root := Node3D.new()
	root.name = "ResidentialSafehouse"
	root.position = origin
	add_child(root)
	var home_foundation := _world_box(root,"Home Foundation",Vector3(0,0.22,0),Vector3(15.2,0.45,7.8),Color("#3b495e"),true)
	home_foundation.material_override = _paver_material(Color("#a8bdd4"),0.34)
	var home_facade := _world_box(root,"Home Main Floor",Vector3(0,2.45,0),Vector3(14.6,4.4,7.1),Color("#25354d"),true)
	home_facade.material_override = _facade_material(Color("#9db6d3"),0.16)
	var home_side := _world_box(root,"Home Side Wall",Vector3(7.34,2.45,0),Vector3(0.08,4.1,6.8),Color("#18263e"))
	home_side.material_override = _facade_material(Color("#8097b7"),0.16)
	_world_box(root,"Home Lower Trim",Vector3(0,0.55,3.58),Vector3(14.6,0.18,0.18),Color("#39cde5"),false,true)
	var left_roof := _world_box(root,"Roof Left",Vector3(-3.25,5.0,0),Vector3(7.6,0.4,8.0),Color("#182a45"))
	left_roof.material_override = _cyber_steel_material(Color("#a3b7d0"),Color("#193d54"))
	left_roof.rotation.z = -0.22
	var right_roof := _world_box(root,"Roof Right",Vector3(3.25,5.0,0),Vector3(7.6,0.4,8.0),Color("#1d3150"))
	right_roof.material_override = _cyber_steel_material(Color("#9cafc8"),Color("#193d54"))
	right_roof.rotation.z = 0.22
	_world_box(root,"Roof Ridge",Vector3(0,5.92,0),Vector3(0.3,0.3,8.15),Color("#41d8ee"),false,true)
	_world_box(root,"Home Door",Vector3(-1.15,1.48,3.64),Vector3(1.6,2.6,0.18),Color("#182239"))
	_world_box(root,"Door Insert",Vector3(-1.15,1.55,3.76),Vector3(1.16,2.15,0.06),Color("#ffb466"),false,true)
	_world_sphere(root,"Door Handle",Vector3(-0.81,1.32,3.81),0.08,Color("#efca76"),true)
	for x in [-5.35,-3.15,1.55,3.15,5.35]:
		var window_frame := _world_box(root,"Window Frame",Vector3(x,2.3,3.65),Vector3(1.68,2.0,0.2),Color("#60758c"))
		window_frame.material_override = _cyber_steel_material(Color("#b5c7d9"),Color("#273c50"))
		_world_box(root,"Glowing Window",Vector3(x,2.33,3.77),Vector3(1.37,1.65,0.07),Color("#ffb35c"),false,true)
		var window_mullion := _world_box(root,"Window Mullion",Vector3(x,2.33,3.82),Vector3(0.07,1.65,0.04),Color("#31506a"))
		window_mullion.material_override = _cyber_steel_material(Color("#89a3bd"),Color("#17354a"))
		var window_crossbar := _world_box(root,"Window Crossbar",Vector3(x,2.33,3.82),Vector3(1.37,0.06,0.04),Color("#31506a"))
		window_crossbar.material_override = _cyber_steel_material(Color("#89a3bd"),Color("#17354a"))
	_world_box(root,"Neon Sign Board",Vector3(0,5.15,4.12),Vector3(11.6,0.88,0.16),Color("#101b31"))
	_world_box(root,"Neon Sign Edge",Vector3(0,5.15,4.22),Vector3(10.9,0.07,0.05),neon,false,true)
	_add_3d_sign(root,Vector3(0,4.96,4.34),sign_text,neon,0.44)
	_add_3d_sign(root,Vector3(0,4.50,4.34),"CYBER SKILLS ACADEMY",Color("#7ef7ff"),0.26)
	for x in [-7.05,7.05]:
		_world_box(root,"Academy Banner",Vector3(x,3.3,-3.72),Vector3(0.12,2.6,0.08),neon,false,true)
	var entrance_light := OmniLight3D.new()
	entrance_light.name = "AcademyEntranceGlow"
	entrance_light.position = Vector3(0.0, 3.0, 5.2)
	entrance_light.light_color = Color("#ffbd78")
	entrance_light.light_energy = 4.5
	entrance_light.omni_range = 11.0
	root.add_child(entrance_light)
	var ac_unit := _world_box(root,"AC Unit",Vector3(4.4,1.02,3.72),Vector3(1.3,1.1,0.8),Color("#687984"))
	ac_unit.material_override = _cyber_steel_material(Color("#bfd0df"),Color("#1d4053"))
	for i in range(5): _world_box(root,"AC Vent",Vector3(3.9+i*0.2,1.02,3.3),Vector3(0.04,0.7,0.04),Color("#344550"))
	var porch_awning := _world_box(root,"Porch Awning",Vector3(-1.15,3.0,4.45),Vector3(3.2,0.18,1.3),Color("#46677b"))
	porch_awning.material_override = _cyber_steel_material(Color("#b8cadc"),Color("#183d50"))
	_world_box(root,"Porch Glow",Vector3(-1.15,2.88,4.7),Vector3(2.8,0.04,0.07),neon,false,true)
	for step in range(3): _world_box(root,"Home Front Step",Vector3(-1.15,0.11+step*0.13,4.55+step*0.4),Vector3(3.0,0.22+step*0.08,0.55),Color("#9c9279"),true)

func _build_landmark_server(origin: Vector3, neon: Color) -> void:
	var root := Node3D.new()
	root.name = "NexusDataVault"
	root.position = origin
	add_child(root)
	var vault_foundation := _world_box(root,"Data Vault Foundation",Vector3(0,0.25,0),Vector3(12,0.5,9),Color("#596775"),true)
	vault_foundation.material_override = _paver_material(Color("#a4b7c7"),0.34)
	var vault_rear := _world_box(root,"Data Vault Rear Wall",Vector3(0,3.3,-4.18),Vector3(11.5,6.0,0.3),Color("#334255"),true)
	vault_rear.material_override = _facade_material(Color("#a0b5ce"),0.17)
	_world_box(root,"Vault Glass Side",Vector3(-5.65,3.3,0),Vector3(0.12,5.7,8.0),Color(0.22,0.58,0.62,0.16))
	var vault_east := _world_box(root,"Data Vault East Wall",Vector3(5.65,3.3,0),Vector3(0.3,6.0,8.4),Color("#334255"),true)
	vault_east.material_override = _facade_material(Color("#91a8c1"),0.17)
	var vault_roof := _world_box(root,"Vault Roof",Vector3(0,6.42,0),Vector3(12.1,0.28,9.1),Color("#4e6575"))
	vault_roof.material_override = _cyber_steel_material(Color("#a9bfd3"),Color("#1d4555"))
	_world_box(root,"Vault Front Glass",Vector3(0,3.25,4.3),Vector3(9.9,4.1,0.11),Color(0.16,0.44,0.52,0.24))
	for window_row in range(2):
		for window_col in range(4):
			var px := -3.75+window_col*2.5
			var py := 2.15+window_row*1.9
			_world_box(root,"Vault Front Glass Panel",Vector3(px,py,4.38),Vector3(1.85,1.25,0.035),Color(0.08,0.22,0.3,0.48))
			_world_box(root,"Vault Panel Inner Glow",Vector3(px,py,4.415),Vector3(1.63,1.03,0.025),Color(0.04,0.13,0.19,0.22))
			for led in range(4):
				var c: Color = [Color("#54ecc5"),Color("#69c9ff"),Color("#ee83b5"),Color("#c5e881")][(window_row+window_col+led)%4]
				_world_box(root,"Vault Window Telemetry",Vector3(px-0.49+led*0.15,py-0.42,4.44),Vector3(0.07,0.07,0.018),c,false,true)
	for side_window in range(5):
		var wz := -3.2+side_window*1.45
		_world_box(root,"Vault Side Window",Vector3(-5.59,3.25,wz),Vector3(0.035,1.48,0.92),Color("#318b8b"),false,true)
		_world_box(root,"Vault Side Window Divider",Vector3(-5.55,3.25,wz),Vector3(0.04,0.07,0.96),Color("#b7c5a3"))
		_world_box(root,"Vault East Window",Vector3(5.49,3.25,wz),Vector3(0.035,1.48,0.92),Color("#32817f"),false,true)
	_world_box(root,"Vault Left Frame",Vector3(-5.2,3.3,4.42),Vector3(0.25,5.7,0.24),neon,false,true)
	_world_box(root,"Vault Right Frame",Vector3(5.2,3.3,4.42),Vector3(0.25,5.7,0.24),neon,false,true)
	_world_box(root,"Data Vault Sign",Vector3(0,6.8,4.7),Vector3(8.1,0.65,0.15),Color("#142536"))
	_add_3d_sign(root,Vector3(0,6.69,4.82),"NEXUS  /  SERVER VAULT",neon,0.48)
	# Instance one rack scene as multimeshes, keeping the five-unit row to a single draw per part.
	var rack_transforms: Array[Transform3D] = []
	for rack in range(5):
		var x := -4.0+float(rack)*2.0
		var basis := Basis.from_euler(Vector3(0,PI,0)).scaled(Vector3.ONE*1.28)
		rack_transforms.append(Transform3D(basis,Vector3(x,0.78,-2.0)))
	_spawn_static_model_instances(root,ENVIRONMENT_MODELS+"server-rack.glb","ServerRack",rack_transforms)
	# A live equipment bench makes the switch and rack-server models readable behind the glass.
	_world_box(root,"Network Lab Service Bench",Vector3(0,0.82,1.25),Vector3(3.0,0.12,1.0),Color("#253441"))
	_spawn_kit_model(root,ENVIRONMENT_MODELS+"rack-server.glb","BenchRackServer",Vector3(-0.58,0.91,1.25),Vector3(0,180,0),Vector3.ONE*1.15)
	_spawn_kit_model(root,ENVIRONMENT_MODELS+"network-switch.glb","CoreNetworkSwitch",Vector3(0.58,0.91,1.25),Vector3(0,180,0),Vector3.ONE*1.15)
	_spawn_kit_model(root,ENVIRONMENT_MODELS+"gaming-pc.glb","GamingWorkstationTower",Vector3(1.10,0.75,1.25),Vector3(0,180,0),Vector3.ONE)
	_add_3d_sign(root,Vector3(0,1.56,1.88),"NETWORK CORE  /  SWITCHING",Color("#73e7ff"),0.18)
	_spawn_kit_model(root,ENVIRONMENT_MODELS+"room-air-conditioner.glb","ServerRoomCoolingUnit",Vector3(4.55,0.72,0.25),Vector3(0,180,0),Vector3.ONE)
	var rack_wash := OmniLight3D.new()
	rack_wash.name = "VaultRackWash"
	rack_wash.position = Vector3(0,5.0,0.7)
	rack_wash.light_color = Color("#90cfff")
	rack_wash.light_energy = 6.0
	rack_wash.omni_range = 13.0
	rack_wash.shadow_enabled = false
	root.add_child(rack_wash)
	var vault_entry_fill := OmniLight3D.new()
	vault_entry_fill.name = "VaultEntryFill"
	vault_entry_fill.position = Vector3(0,2.7,4.0)
	vault_entry_fill.light_color = Color("#4fe8e2")
	vault_entry_fill.light_energy = 3.5
	vault_entry_fill.omni_range = 8.0
	vault_entry_fill.shadow_enabled = false
	root.add_child(vault_entry_fill)
	for side in [-1.0,1.0]:
		for row in range(4):
			for bay in range(5):
				var wz := -3.25+bay*1.55
				var wy := 1.1+row*1.0
				var panel_color: Color = [Color("#1a2937"),Color("#263948"),Color("#182b38")][(row+bay)%3]
				_world_box(root,"Server Side Panel",Vector3(side*5.47,wy,wz),Vector3(0.055,0.72,0.92),panel_color)
				_world_box(root,"Server Side Status",Vector3(side*5.43,wy,wz-0.3),Vector3(0.035,0.055,0.32),[Color("#56e7c4"),Color("#70c9ff"),Color("#ef7eaf")][(row+bay)%3],false,true)
	root.scale = Vector3.ONE*0.78
	for i in range(3): _world_box(root,"Entrance Step",Vector3(0,0.14+i*0.16,5.0+i*0.42),Vector3(4.5,0.28+i*0.1,0.48),Color("#73848a"),true)
	# A taller illuminated operations tower rises above the entrance roofline.
	var tower_facade := _world_box(root,"Nexus Tower Upper Floor",Vector3(0,9.45,0.10),Vector3(10.8,5.75,8.6),Color("#182941"),true)
	tower_facade.material_override = _facade_material(Color("#91aaca"),0.17)
	var tower_roof := _world_box(root,"Nexus Tower Roof",Vector3(0,12.42,0.10),Vector3(11.3,0.24,9.0),Color("#526678"))
	tower_roof.material_override = _cyber_steel_material(Color("#acbed1"),Color("#1d4555"))
	for side in [-1.0,1.0]:
		_world_box(root,"Nexus Tower Edge Light",Vector3(side*5.22,9.55,4.48),Vector3(0.09,5.45,0.06),neon,false,true)
	for row in range(4):
		var window_y := 7.45 + float(row)*1.35
		for col in range(4):
			var window_x := -3.75 + float(col)*2.5
			_world_box(root,"Tower Window Frame",Vector3(window_x,window_y,4.47),Vector3(1.12,0.94,0.10),Color("#101a2a"))
			var tint := Color("#3989c1") if (row+col)%3 else Color("#ffb66f")
			_world_box(root,"Tower Window Glow",Vector3(window_x,window_y,4.54),Vector3(0.83,0.68,0.035),tint,false,true)
	_world_box(root,"Tower Roofline Neon",Vector3(0,12.32,4.52),Vector3(10.7,0.09,0.08),neon,false,true)
	_world_cylinder(root,"Tower Antenna",Vector3(0,13.75,-0.4),0.035,0.07,2.55,Color("#73849a"),8)
	_world_sphere(root,"Tower Beacon",Vector3(0,15.10,-0.4),0.13,Color("#4eeaff"),true)
	_add_3d_sign(root,Vector3(0,12.0,4.65),"NEXUS  /  OPERATIONS",Color("#83edff"),0.28)

func _build_city_wings() -> void:
	for side in [-1.0,1.0]:
		var wing := Node3D.new()
		wing.name = "AcademySideTower"
		wing.position = Vector3(side*15.0,0.0,-14.0)
		add_child(wing)
		_world_box(wing,"Side Tower Foundation",Vector3(0,0.26,0),Vector3(9.0,0.52,10.2),Color("#4d6072"),true)
		var facade := _world_box(wing,"Side Tower Facade",Vector3(0,7.1,0),Vector3(8.5,13.7,9.5),Color.WHITE,true)
		var facade_material := _facade_material(Color("#a9c4e7"),0.12)
		facade.material_override = facade_material
		_world_box(wing,"Tower Crown",Vector3(0,14.05,0),Vector3(9.1,0.38,10.0),Color("#405774"))
		_world_box(wing,"Tower Roof Neon",Vector3(0,13.83,4.77),Vector3(8.2,0.07,0.08),CYAN if side < 0.0 else MAGENTA,false,true)
		for row in range(4):
			var y := 2.0 + float(row)*2.7
			_world_box(wing,"Tower Floor Divider",Vector3(0,y,4.79),Vector3(8.35,0.08,0.06),Color("#39cde5"),false,true)
		for x in [-3.9,3.9]:
			_world_box(wing,"Tower Vertical Light",Vector3(x,7.0,4.82),Vector3(0.08,12.8,0.06),Color("#40d9ed"),false,true)
		_add_3d_sign(wing,Vector3(0,11.3,4.94),"NETWORK  /  SECURITY",Color("#92f4ff"),0.22)

func _build_landmark_station(origin: Vector3, neon: Color) -> void:
	var root := Node3D.new()
	root.name = "NightlineTransit"
	root.position = origin
	add_child(root)
	var station_platform := _world_box(root,"Station Platform",Vector3(0,0.28,1.0),Vector3(19,0.55,7),Color("#68726d"),true)
	station_platform.material_override = _paver_material(Color("#c1c6c1"),0.30)
	_world_box(root,"Station Platform Edge",Vector3(0,0.6,-2.58),Vector3(18,0.08,0.12),neon,false,true)
	var station_wall := _world_box(root,"Station Back Wall",Vector3(0,2.7,-4.4),Vector3(17,5.0,0.45),Color("#4d5d66"),true)
	station_wall.material_override = _facade_material(Color("#a2b7c9"),0.16)
	var station_roof := _world_box(root,"Station Roof",Vector3(0,5.5,-1.9),Vector3(18,0.35,5.2),Color("#384e5d"))
	station_roof.material_override = _cyber_steel_material(Color("#9db4c8"),Color("#193d54"))
	for x in [-7.0,-3.5,0.0,3.5,7.0]:
		var column := _world_box(root,"Station Column",Vector3(x,2.65,-2.2),Vector3(0.34,5.0,0.34),Color("#a3aaa0"),true)
		column.material_override = _cyber_steel_material(Color("#d1dbe4"),Color("#294758"))
		_world_box(root,"Station Platform Light",Vector3(x,5.25,-2.0),Vector3(1.9,0.08,0.45),neon,false,true)
	for x in [-5.4,0,5.4]:
		var arrival_frame := _world_box(root,"Arrival Screen",Vector3(x,3.5,-4.15),Vector3(2.5,1.2,0.12),Color("#152a37"))
		arrival_frame.material_override = _cyber_steel_material(Color("#a8bfd4"),Color("#173d52"))
		_add_textured_screen(root,"ArrivalDisplay",Vector3(x,3.55,-4.24),Vector2(1.28,0.96),_screen_material("res://assets/billboard_screen_64x48.png",Color("#a5f5ff"),true))
	var station_bench := _world_box(root,"Station Bench",Vector3(0,0.82,0.0),Vector3(5.0,0.18,0.65),Color("#875c55"))
	station_bench.material_override = _facade_material(Color("#c3a99b"),0.24)
	var bench_legs := _world_box(root,"Bench Legs",Vector3(0,0.46,0.0),Vector3(4.5,0.65,0.16),Color("#49555b"))
	bench_legs.material_override = _cyber_steel_material(Color("#bac9d5"),Color("#193c50"))
	for x in [-8.5,8.5]:
		var sign_post := _world_cylinder(root,"Station Sign Post",Vector3(x,3.5,-3.0),0.11,0.15,7.0,Color("#cf9d66"))
		sign_post.material_override = _cyber_steel_material(Color("#f0d7ad"),Color("#62eaff"))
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

func _screen_material(texture_path: String, tint: Color = Color.WHITE, pixel_art: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(texture_path) as Texture2D
	material.albedo_color = tint
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 0.38
	material.roughness = 0.42
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST if pixel_art else BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return material

func _cyber_steel_material(tint: Color, _accent: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load("res://assets/textures/cyber_steel_albedo.png") as Texture2D
	material.albedo_color = tint
	material.roughness_texture = load("res://assets/textures/cyber_steel_roughness.png") as Texture2D
	material.normal_texture = load("res://assets/textures/cyber_steel_normal.png") as Texture2D
	material.normal_enabled = true
	material.normal_scale = 0.18
	material.metallic = 0.68
	material.roughness = 0.46
	material.metallic_specular = 0.52
	# Repeating UVs keep the brushed pattern at a readable scale without the
	# extra shader cost of triplanar projection on every small prop.
	material.uv1_scale = Vector3(3.0,3.0,1.0)
	return material

func _facade_material(tint: Color, scale: float) -> StandardMaterial3D:
	var material := _world_material(tint,0.62)
	material.albedo_texture = load("res://assets/textures/cast_concrete_albedo.png") as Texture2D
	material.normal_texture = load("res://assets/textures/cast_concrete_normal.png") as Texture2D
	material.normal_enabled = true
	material.normal_scale = 0.28
	material.roughness_texture = load("res://assets/textures/cast_concrete_roughness.png") as Texture2D
	material.metallic = 0.02
	material.roughness = 0.82
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * scale
	return material

func _paver_material(tint: Color, scale: float) -> StandardMaterial3D:
	var material := _world_material(tint,0.78)
	material.albedo_texture = load("res://assets/textures/wet_granite_albedo.png") as Texture2D
	material.normal_texture = load("res://assets/textures/wet_granite_normal.png") as Texture2D
	material.normal_enabled = true
	material.normal_scale = 0.42
	material.roughness_texture = load("res://assets/textures/wet_granite_roughness.png") as Texture2D
	material.metallic = 0.04
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * scale
	return material

func _apply_cyber_steel(instance: Node3D, tint: Color, accent: Color) -> void:
	var mesh_nodes: Array[MeshInstance3D] = []
	if instance is MeshInstance3D:
		mesh_nodes.append(instance as MeshInstance3D)
	for node in instance.find_children("*","MeshInstance3D",true,false):
		mesh_nodes.append(node as MeshInstance3D)
	for mesh_instance in mesh_nodes:
		if not is_instance_valid(mesh_instance.mesh):
			continue
		for surface in range(mesh_instance.mesh.get_surface_count()):
			mesh_instance.set_surface_override_material(surface,_cyber_steel_material(tint,accent))

func _add_textured_screen(parent: Node3D, node_name: String, pos: Vector3, size: Vector2, material: Material) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size
	var screen := MeshInstance3D.new()
	screen.name = node_name
	screen.mesh = mesh
	screen.position = pos
	screen.material_override = material
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(screen)
	return screen

func _build_mentor(pos: Vector3) -> void:
	var npc := Node3D.new()
	npc.name = "MentorMara"
	npc.position = pos
	# The imported character faces +Z in its bind pose; the player approaches from +Z.
	npc.rotation.y = 0.0
	add_child(npc)
	_world_cylinder(npc,"Mara Shadow",Vector3(0,0.025,0),0.54,0.54,0.03,Color(0.02,0.03,0.06,0.35),16)
	var packed_character := load("res://assets/models/mara/mara-rigged.glb") as PackedScene
	if is_instance_valid(packed_character):
		var character_model := packed_character.instantiate() as Node3D
		character_model.name = "MaraRiggedModel"
		# The exported Unity rig has its feet at the origin and a 1.72 m height.
		character_model.position.y = 0.0
		character_model.scale = Vector3.ONE * 1.1
		npc.add_child(character_model)
		_pose_mara_for_standing(character_model)
		for node in character_model.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := node as MeshInstance3D
			if not is_instance_valid(mesh_instance.mesh):
				continue
			for surface in range(mesh_instance.mesh.get_surface_count()):
				var source := mesh_instance.get_active_material(surface)
				if source is StandardMaterial3D:
					var material := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
					material.albedo_color *= Color(1.12,1.12,1.12,1.0)
					material.emission_enabled = true
					material.emission = Color("#21192a")
					material.emission_energy_multiplier = 0.08
					mesh_instance.set_surface_override_material(surface,material)
		var mentor_fill := OmniLight3D.new()
		mentor_fill.name = "MaraWarmFill"
		mentor_fill.position = Vector3(0,1.5,-0.45)
		mentor_fill.light_color = Color("#ffd1a0")
		mentor_fill.light_energy = 2.0
		mentor_fill.omni_range = 6.0
		mentor_fill.shadow_enabled = false
		npc.add_child(mentor_fill)
	else:
		push_warning("Mara rigged model is missing; using a simple mentor fallback.")
		_world_box(npc,"MentorFallbackBody",Vector3(0,0.92,0),Vector3(0.7,1.1,0.45),Color("#624587"))
		_world_sphere(npc,"MentorFallbackHead",Vector3(0,1.75,0),0.27,Color("#d7a18d"))
	var name_tag := Label3D.new()
	name_tag.text = "MARA  /  MENTOR"
	name_tag.position = Vector3(0,2.25,0)
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.font_size = 38
	name_tag.modulate = Color("#bdffe7")
	npc.add_child(name_tag)

func _pose_mara_for_standing(character_model: Node3D) -> void:
	# The source bind pose holds Mara's elbows and hands too far from her sides.
	# Rotate the shoulder joints slightly inward in model space while preserving
	# the imported rig's own joint orientation and skin binding.
	for node in character_model.find_children("*", "Skeleton3D", true, false):
		var skeleton := node as Skeleton3D
		for side in ["L", "R"]:
			var shoulder_index := skeleton.find_bone("DEF-shoulder." + side)
			if shoulder_index < 0:
				continue
			var parent_index := skeleton.get_bone_parent(shoulder_index)
			var parent_basis := Basis.IDENTITY
			if parent_index >= 0:
				parent_basis = skeleton.get_bone_global_pose(parent_index).basis.orthonormalized()
			var inward_angle := deg_to_rad(12.0) * (1.0 if side == "L" else -1.0)
			var model_space_delta := Quaternion(Vector3(0.0, 0.0, 1.0), inward_angle)
			var local_delta := parent_basis.get_rotation_quaternion().inverse() * model_space_delta * parent_basis.get_rotation_quaternion()
			skeleton.set_bone_pose_rotation(shoulder_index, local_delta * skeleton.get_bone_pose_rotation(shoulder_index))

func _build_street_console(pos: Vector3) -> void:
	var kiosk := Node3D.new()
	kiosk.name = "WorkstationKiosk"
	kiosk.position = pos
	kiosk.rotation.y = PI # Face the screen toward the player approaching from +Z.
	add_child(kiosk)
	for side in [-1.0,1.0]:
		var desk_x: float = side * 1.0
		var worktop := _world_box(kiosk,"HardwareWorktop",Vector3(desk_x,0.70,0.10),Vector3(1.62,0.10,0.92),Color("#233346"))
		worktop.material_override = _cyber_steel_material(Color("#b5c9dc"),Color("#173d52"))
		_world_box(kiosk,"HardwareDeskNeonEdge",Vector3(desk_x,0.75,0.57),Vector3(1.52,0.035,0.035),CYAN,false,true)
		for leg_x in [-0.70,0.70]:
			for leg_z in [-0.34,0.34]:
				var desk_leg := _world_box(kiosk,"HardwareDeskLeg",Vector3(desk_x+leg_x,0.36,0.10+leg_z),Vector3(0.065,0.68,0.065),Color("#263649"))
				desk_leg.material_override = _cyber_steel_material(Color("#98aec6"),Color("#17374b"))
	var workstation_base := _world_cylinder(kiosk,"WorkstationBase",Vector3(0,0.14,0),0.56,0.70,0.24,Color("#253a4c"),16)
	workstation_base.material_override = _cyber_steel_material(Color("#a2b8ce"),Color("#17374b"))
	var projector := HOLO_PROJECTOR.instantiate() as Node3D
	projector.name = "HolographicWorkstation"
	for variant in projector.get_children():
		variant.visible = variant.name.begins_with("HPS_")
	kiosk.add_child(projector)
	_spawn_kit_model(kiosk,ENVIRONMENT_MODELS+"desktop-workstation.glb","PhysicalWorkstation",Vector3(-1.0,0.76,0.10),Vector3.ZERO,Vector3.ONE)
	_spawn_kit_model(kiosk,ENVIRONMENT_MODELS+"dual-monitor-setup.glb","DualMonitorWorkstation",Vector3(1.0,0.76,0.10),Vector3.ZERO,Vector3.ONE)
	var projector_light := OmniLight3D.new()
	projector_light.position = Vector3(0,1.4,0.7)
	projector_light.light_color = Color("#b9f2ff")
	projector_light.light_energy = 5.0
	projector_light.omni_range = 5.5
	projector_light.shadow_enabled = false
	kiosk.add_child(projector_light)

func _build_training_gate(pos: Vector3) -> void:
	var gate := Node3D.new()
	gate.name = "TrainingZoneGate"
	gate.position = pos
	gate.rotation.y = PI # Its sign panel faces back down the plaza.
	add_child(gate)
	var frame := Color("#e94edb")
	var gate_backplate := _world_box(gate,"Training Gate Backplate",Vector3(0,1.75,0),Vector3(4.8,3.5,0.34),Color("#10182e"),true)
	gate_backplate.material_override = _cyber_steel_material(Color("#829bb9"),Color("#321c50"))
	_world_box(gate,"Training Gate Header",Vector3(0,3.62,-0.2),Vector3(5.15,0.14,0.12),frame,false,true)
	_world_box(gate,"Training Gate Left Rail",Vector3(-2.48,1.8,-0.2),Vector3(0.14,3.65,0.12),frame,false,true)
	_world_box(gate,"Training Gate Right Rail",Vector3(2.48,1.8,-0.2),Vector3(0.14,3.65,0.12),frame,false,true)
	var gate_base := _world_box(gate,"Training Gate Base",Vector3(0,0.16,-0.18),Vector3(5.15,0.22,0.64),Color("#5c3c72"),true)
	gate_base.material_override = _cyber_steel_material(Color("#bc9fc6"),Color("#753c88"))
	_world_box(gate,"Training Gate Screen",Vector3(0,2.2,-0.22),Vector3(3.8,1.72,0.08),Color("#281239"),false,true)
	var training_screen := _add_textured_screen(gate,"TrainingHologramDisplay",Vector3(0,2.18,-0.275),Vector2(3.0,1.5),_screen_material("res://assets/textures/hologram_screen.png",Color("#9df7ff")))
	training_screen.rotation.y = PI
	var title := Label3D.new()
	title.name = "Training Zone Sign"
	title.text = "TRAINING\nZONE  //  01"
	title.position = Vector3(0,3.0,-0.31)
	title.rotation.y = PI # Label3D's text plane faces -Z by default.
	title.font_size = 72
	title.line_spacing = -8.0
	title.modulate = Color("#ff72ee")
	title.outline_size = 9
	title.outline_modulate = Color("#35143c")
	title.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	title.pixel_size = 0.006
	gate.add_child(title)
	var gate_light := OmniLight3D.new()
	gate_light.position = Vector3(0,2.6,0.7)
	gate_light.light_color = frame
	gate_light.light_energy = 3.2
	gate_light.omni_range = 9.0
	gate.add_child(gate_light)

func _build_mission_marker() -> void:
	marker = Node3D.new()
	marker.name = "MissionBeacon"
	marker.position = Vector3(5.4,0.3,-3.6)
	add_child(marker)
	_world_cylinder(marker,"Beacon Column",Vector3(0,1.05,0),0.025,0.08,2.1,Color("#55ecd0"),10)
	_world_sphere(marker,"Beacon Orb",Vector3(0,2.25,0),0.14,Color("#b9ff68"),true)
	_world_sphere(marker,"Beacon Halo",Vector3(0,2.25,0),0.27,Color(0.2,0.9,0.7,0.2),true)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.45
	ring_mesh.outer_radius = 0.53
	var ring := MeshInstance3D.new()
	ring.mesh = ring_mesh
	ring.position = Vector3(0,0.08,0)
	ring.material_override = _world_material(Color("#55efd2"),0.32,Color("#55efd2"))
	marker.add_child(ring)

func _build_trees_and_bushes() -> void:
	recon_drone = CYBER_DRONE.instantiate() as Node3D
	recon_drone.name = "AcademyReconDrone"
	recon_drone.position = Vector3(-5.0, 3.6, -1.5)
	recon_drone.rotation_degrees = Vector3(-8.0, 28.0, -5.0)
	recon_drone.scale = Vector3.ONE * 0.54
	add_child(recon_drone)
	var drone_glow := OmniLight3D.new()
	drone_glow.name = "DroneNavigationGlow"
	drone_glow.light_color = Color("#45dfff")
	drone_glow.light_energy = 4.0
	drone_glow.omni_range = 6.5
	drone_glow.shadow_enabled = false
	recon_drone.add_child(drone_glow)

func _build_foliage() -> void:
	for side in [-1.0, 1.0]:
		var planter := Node3D.new()
		planter.name = "AcademyPlanter"
		planter.position = Vector3(side * 8.2, 0.0, -5.0)
		add_child(planter)
		var planter_body := _world_box(planter,"PlanterBody",Vector3(0,0.32,0),Vector3(3.4,0.64,1.55),Color("#344459"),true)
		planter_body.material_override = _cyber_steel_material(Color("#a0b2c8"),Color("#18394b"))
		_world_box(planter,"PlanterNeonTrim",Vector3(0,0.62,0.79),Vector3(3.15,0.06,0.045),CYAN,false,true)
		for shrub in range(5):
			var sx := -1.2 + float(shrub) * 0.6
			var leaf_color := Color("#426b55") if side < 0.0 and shrub % 2 == 0 else Color("#35664e")
			_add_foliage_lump(planter,"ShrubCanopy",Vector3(sx,0.98,0),Vector3(0.68,0.50,0.60),leaf_color)
			if side < 0.0 and shrub % 2 == 0:
				_world_sphere(planter,"BlossomAccent",Vector3(sx,1.23,0.08),0.09,Color("#ff82d0"),true)
		if side < 0.0:
			_world_cylinder(planter,"CherryTreeTrunk",Vector3(-1.0,2.12,0.0),0.12,0.19,2.85,Color("#493847"),10)
			var branch_left := _world_cylinder(planter,"CherryTreeBranch",Vector3(-1.42,3.0,0.0),0.07,0.10,1.05,Color("#493847"),8)
			branch_left.rotation.z = -0.78
			var branch_right := _world_cylinder(planter,"CherryTreeBranch",Vector3(-0.55,3.08,0.0),0.07,0.10,1.10,Color("#493847"),8)
			branch_right.rotation.z = 0.78
			var blossom_sites := [
				Vector3(-2.0,3.65,0.02), Vector3(-1.15,3.95,0.0), Vector3(-0.25,3.65,0.03),
				Vector3(-1.75,4.28,0.0), Vector3(-0.75,4.35,0.02), Vector3(-1.2,4.62,0.0)
			]
			for site_index in blossom_sites.size():
				var lump_size := Vector3(0.92,0.66,0.75) if site_index % 2 == 0 else Vector3(0.72,0.56,0.68)
				var blossom_color := Color("#bd7890") if site_index % 3 else Color("#d69aae")
				_add_foliage_lump(planter,"CherryBlossomCanopy",blossom_sites[site_index],lump_size,blossom_color)

func _build_side_network_nodes() -> void:
	# Give both sides of the central path distinct cyber-academy hardware landmarks.
	for side in [-1.0,1.0]:
		var inward_yaw: float = -side * 90.0
		var large_console_name := "EastAccessTerminal" if side > 0.0 else "WestAccessTerminal"
		_spawn_kit_model(self,KIT_PLATFORMS+"Computer_Large.gltf",large_console_name,Vector3(side*12.0,2.05,-4.0),Vector3(0,inward_yaw,0),Vector3.ONE*0.86)
		var compact_console_name := "EastNetworkMonitor" if side > 0.0 else "WestNetworkMonitor"
		_spawn_kit_model(self,KIT_PLATFORMS+"Computer.gltf",compact_console_name,Vector3(side*12.0,2.05,12.0),Vector3(0,inward_yaw,0),Vector3.ONE*1.15)
		for row in range(2):
			var z := 1.5-float(row)*9.0
			var planter := Node3D.new()
			planter.name = "SideGarden_%s_%d" % ["East" if side > 0.0 else "West",row]
			planter.position = Vector3(side*8.8,0.0,z)
			add_child(planter)
			var garden_bed := _world_box(planter,"GardenRaisedBed",Vector3.ZERO,Vector3(3.5,0.64,2.05),Color("#2a3b52"),true)
			garden_bed.material_override = _cyber_steel_material(Color("#9fb4cd"),Color("#12394b"))
			_world_box(planter,"GardenLightRail",Vector3(0,0.34,1.04),Vector3(3.2,0.055,0.045),TEAL,false,true)
			for bush in range(4):
				var bx := -1.1+float(bush)*0.72
				var leaf := Color("#6e8a5e") if (row+bush+int(side)) % 3 == 0 else Color("#47735c")
				_add_foliage_lump(planter,"GardenCanopy",Vector3(bx,0.96,0.0),Vector3(0.54,0.42,0.5),leaf)
			if row == 0:
				var service_panel := _world_box(planter,"GardenServicePanel",Vector3(side*1.25,1.0,-0.82),Vector3(0.34,0.8,0.12),Color("#18283b"))
				service_panel.material_override = _cyber_steel_material(Color("#a5bbd2"),Color("#173d53"))
				_world_box(planter,"GardenServicePanelGlow",Vector3(side*1.25,1.15,-0.89),Vector3(0.19,0.08,0.03),Color("#59e9ff"),false,true)

func _build_side_signage() -> void:
	var boards := [
		{"side":-1.0,"name":"WestNetworkPylon","title":"NET ACCESS\nNODE 01","sub":"CONNECTED / LIVE","color":Color("#55eaff")},
		{"side":1.0,"name":"EastTrainingPylon","title":"TRAINING\nZONE 01","sub":"SIMULATION READY","color":Color("#f16de5")}
	]
	for board_data in boards:
		var side: float = board_data.side
		var tint: Color = board_data.color
		var pylon := Node3D.new()
		pylon.name = board_data.name
		pylon.position = Vector3(side*8.8,0.0,-1.5)
		add_child(pylon)
		var pylon_foot := _world_box(pylon,"PylonFoot",Vector3(0,0.18,0),Vector3(1.72,0.36,0.82),Color("#202e45"),true)
		pylon_foot.material_override = _cyber_steel_material(Color("#dbe8f4"),tint)
		var pylon_frame := _world_box(pylon,"PylonScreenFrame",Vector3(0,1.98,0),Vector3(1.52,3.18,0.28),Color("#101a2c"))
		pylon_frame.material_override = _cyber_steel_material(Color("#dbe8f4"),tint)
		_world_box(pylon,"PylonScreenFace",Vector3(0,1.98,0.155),Vector3(1.27,2.88,0.045),Color("#12253b"),false,true)
		_world_box(pylon,"PylonEdgeLight",Vector3(-0.68,1.98,0.19),Vector3(0.035,2.92,0.025),tint,false,true)
		_world_box(pylon,"PylonTopLight",Vector3(0,3.56,0.19),Vector3(1.22,0.045,0.025),tint,false,true)
		_add_3d_sign(pylon,Vector3(0,2.70,0.20),board_data.title,tint,0.13)
		var pylon_screen := _add_textured_screen(pylon,"PylonBillboard",Vector3(0,1.77,0.205),Vector2(1.0,0.75),_screen_material("res://assets/billboard_screen_64x48.png",tint,true))
		pylon_screen.name = "PylonBillboard_%s" % pylon.name
		_add_3d_sign(pylon,Vector3(0,1.15,0.20),board_data.sub,Color("#b4cce5"),0.065)
		for led in range(3):
			_world_box(pylon,"PylonStatusLED",Vector3(-0.34+float(led)*0.34,0.54,0.44),Vector3(0.18,0.055,0.025),tint,false,true)

func _add_foliage_lump(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 14
	mesh.rings = 9
	var lump := MeshInstance3D.new()
	lump.name = node_name
	lump.mesh = mesh
	lump.position = pos
	lump.scale = size
	lump.material_override = _world_material(color,0.88)
	parent.add_child(lump)
	return lump

func _world_material(color: Color, roughness: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = 0.20
	if color.a < 0.99:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = 1.2
	return material

func _glow_mat(color: Color, energy: float) -> StandardMaterial3D:
	var material := _world_material(color, 0.14, color)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_energy_multiplier = energy
	return material

func _box(node_name: String, pos: Vector3, size: Vector3, material: Material, collision: bool = false, _emissive: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	return instance

func _world_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, color: Color, collision: bool = false, emissive: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	var material := _world_material(color, 0.34 if emissive else 0.72, color if emissive else Color.BLACK)
	if not emissive and color.a >= 0.99:
		var surface_name := node_name.to_lower()
		if surface_name.contains("platform") or surface_name.contains("foundation") or surface_name.contains("step") or surface_name.contains("raisedbed") or surface_name == "plazafloor":
			material = _paver_material(color.lightened(0.32),0.34)
		elif surface_name.contains("wall") or surface_name.contains("facade") or surface_name.contains("main floor") or surface_name.contains("upper floor"):
			material = _facade_material(color.lightened(0.30),0.16)
		else:
			material = _cyber_steel_material(color.lightened(0.42),Color("#316783"))
	instance.material_override = material
	parent.add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name + "Body"
		body.position = pos
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		parent.add_child(body)
	return instance

func _batch_static_boxes_under(parent: Node) -> int:
	var batched_count := 0
	for child in parent.get_children():
		if child is Node3D and not child is MultiMeshInstance3D:
			batched_count += _batch_static_boxes_under(child)

	var groups: Dictionary = {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child is MultiMeshInstance3D:
			continue
		var instance := child as MeshInstance3D
		if not instance.mesh is BoxMesh or instance.mesh.get_surface_count() != 1:
			continue
		var material := instance.get_active_material(0) as StandardMaterial3D
		if not is_instance_valid(material) or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		if material.albedo_texture or material.normal_texture or material.roughness_texture or material.metallic_texture or material.emission_texture:
			continue
		var box := instance.mesh as BoxMesh
		var cell_x := floori(instance.position.x / 24.0)
		var cell_z := floori(instance.position.z / 24.0)
		var key := "%d:%d:%s:%s:%.3f:%.3f:%.3f:%s:%.3f:%d:%d" % [
			cell_x, cell_z, material.albedo_color.to_html(true), material.emission.to_html(true),
			material.roughness, material.metallic, material.metallic_specular,
			str(material.emission_enabled), material.emission_energy_multiplier,
			material.shading_mode, instance.cast_shadow
		]
		if not groups.has(key):
			groups[key] = {"material":material,"cast_shadow":instance.cast_shadow,"transforms":[],"nodes":[]}
		var transform := instance.transform
		transform.basis = transform.basis.scaled(box.size)
		groups[key].transforms.append(transform)
		groups[key].nodes.append(instance)

	for key in groups:
		var group: Dictionary = groups[key]
		if group.nodes.size() < 2:
			continue
		var unit_box := BoxMesh.new()
		unit_box.size = Vector3.ONE
		unit_box.material = group.material
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = unit_box
		multimesh.instance_count = group.transforms.size()
		for index in group.transforms.size():
			multimesh.set_instance_transform(index,group.transforms[index])
		var batch := MultiMeshInstance3D.new()
		batch.name = "StaticBoxBatch_%d" % group.nodes.size()
		batch.multimesh = multimesh
		batch.cast_shadow = group.cast_shadow
		parent.add_child(batch)
		for node in group.nodes:
			parent.remove_child(node)
			node.queue_free()
		batched_count += group.nodes.size()
	return batched_count

func _world_sphere(parent: Node3D, node_name: String, pos: Vector3, radius: float, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 10
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _world_material(color, 0.28, color if emissive else Color.BLACK)
	parent.add_child(instance)
	return instance

func _world_cylinder(parent: Node3D, node_name: String, pos: Vector3, top_radius: float, bottom_radius: float, height: float, color: Color, sides: int = 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = sides
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _world_material(color, 0.46)
	parent.add_child(instance)
	return instance

func _spawn_kit_model(parent: Node3D, path: String, node_name: String, pos: Vector3, rot: Vector3, scl: Vector3, _color: Color = Color.WHITE, _accent: Color = Color.WHITE) -> Node3D:
	var packed := load(path) as PackedScene
	if not is_instance_valid(packed):
		return _world_box(parent, "MissingModel_" + node_name, pos, Vector3.ONE, Color("#ff0000"), true, true)
	var instance := packed.instantiate() as Node3D
	instance.name = node_name
	instance.position = pos
	instance.rotation_degrees = rot
	instance.scale = scl
	parent.add_child(instance)
	if _accent != Color.WHITE:
		_apply_cyber_steel(instance,Color("#dbe8f4") if _color == Color.WHITE else _color,_accent)
	return instance

func _spawn_static_model_instances(parent: Node3D, path: String, node_name: String, transforms: Array[Transform3D]) -> void:
	var packed := load(path) as PackedScene
	if not is_instance_valid(packed) or transforms.is_empty():
		for index in transforms.size():
			_world_box(parent,"MissingModel_%s_%02d" % [node_name,index],transforms[index].origin,Vector3.ONE,Color("#ff0000"),true,true)
		return
	var template := packed.instantiate() as Node3D
	parent.add_child(template)
	template.transform = transforms[0]
	var template_inverse := template.global_transform.affine_inverse()
	var groups: Dictionary = {}
	for node in template.find_children("*","MeshInstance3D",true,false):
		var mesh_instance := node as MeshInstance3D
		if not is_instance_valid(mesh_instance.mesh) or mesh_instance.material_override:
			continue
		var key := "%d:%d" % [mesh_instance.mesh.get_instance_id(),mesh_instance.cast_shadow]
		if not groups.has(key):
			groups[key] = {"mesh":mesh_instance.mesh,"cast_shadow":mesh_instance.cast_shadow,"relative":[]}
		groups[key].relative.append(template_inverse*mesh_instance.global_transform)
	for key in groups:
		var group: Dictionary = groups[key]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = group.mesh
		multimesh.instance_count = group.relative.size()*transforms.size()
		var instance_index := 0
		for model_transform in transforms:
			for relative_transform in group.relative:
				multimesh.set_instance_transform(instance_index,model_transform*relative_transform)
				instance_index += 1
		var batch := MultiMeshInstance3D.new()
		batch.name = "%sPartBatch" % node_name
		batch.multimesh = multimesh
		batch.cast_shadow = group.cast_shadow
		parent.add_child(batch)
	template.queue_free()

func _update_3d_world(delta: float) -> void:
	world_time += delta
	if is_instance_valid(marker):
		marker.rotation.y += delta*0.4
		marker.position.y = 0.3+sin(Time.get_ticks_msec()/500.0)*0.12
	if is_instance_valid(recon_drone):
		recon_drone.position.y = 4.0 + sin(world_time * 1.4) * 0.16
		recon_drone.rotation.y += delta * 0.16

func _apply_day_look() -> void:
	if is_instance_valid(world_environment) and is_instance_valid(world_environment.environment):
		world_environment.environment.ambient_light_color = DAY_PALETTES[(campaign_day - 1) % DAY_PALETTES.size()].lightened(0.18)
		world_environment.environment.ambient_light_energy = 0.28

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
	_label(box, "A cybersecurity learning RPG prototype", 18, Color("#e4f0f7"), HORIZONTAL_ALIGNMENT_CENTER)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 18
	box.add_child(spacer)
	_button(box, "NEW OPERATOR", _show_character_creation)
	var continue_button := _button(box, "CONTINUE CAMPAIGN", _continue_campaign)
	continue_button.disabled = not save_exists
	_label(box, "Prototype build  •  Single player  •  Offline simulation", 13, Color("#7890a4"), HORIZONTAL_ALIGNMENT_CENTER)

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
	top.add_theme_stylebox_override("panel", _panel_style(Color("#091320dd"), Color("#1b4355")))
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
	_label(sidebox, "KALI LINUX", 18, Color("#55a8e8"))
	_label(sidebox, "PLAYER WORKSTATION", 10, Color("#7e9aae"))
	for app in ["desktop", "kali_vm", "mission", "terminal", "files", "browser", "editor", "network", "packets", "monitor", "settings"]:
		var app_label: String = "KALI VM" if app == "kali_vm" else ("TRAINING SHELL" if app == "terminal" else app.to_upper())
		var app_button := _button(sidebox, app_label, _show_app.bind(app))
		app_button.custom_minimum_size.y = 38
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
	var desktop_bar := HBoxContainer.new()
	desktop_bar.name = "DesktopBar"
	desktop_bar.add_theme_constant_override("separation", 12)
	app_column.add_child(desktop_bar)
	_label(desktop_bar,"KALI  /  WORKSPACE 1",11,Color("#6aaee5"))
	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_bar.add_child(bar_spacer)
	_label(desktop_bar,"eth0  192.168.1.10     ●  SESSION ACTIVE",10,Color("#82b79a"))
	var app_divider := HSeparator.new()
	app_divider.name = "DesktopDivider"
	app_divider.add_theme_color_override("color",Color("#1d3548"))
	app_column.add_child(app_divider)
	_show_app("desktop")

func _build_dialogue() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dialogue_panel.offset_left = -330
	dialogue_panel.offset_right = 330
	dialogue_panel.offset_top = -170
	dialogue_panel.offset_bottom = 170
	dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color("#091522f5"), Color("#53d9c2")))
	hud.add_child(dialogue_panel)
	dialogue_panel.visible = false
	var dialogue_box := _vbox(dialogue_panel, 16)
	_label(dialogue_box, "NEON HARBOR  /  MENTOR CHANNEL", 12, Color("#57dec0"))
	_label(dialogue_box, "Mara", 30, Color("#eff8fc"))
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
		if child.name != "DesktopBar" and child.name != "DesktopDivider":
			child.queue_free()
	match app:
		"desktop": _render_desktop(column)
		"kali_vm": _render_kali_vm(column)
		"mission": _render_mission(column)
		"terminal": _render_terminal(column)
		"files": _render_files(column)
		"browser": _render_browser(column)
		"editor": _render_editor(column)
		"network": _render_network(column)
		"packets": _render_packets(column)
		"monitor": _render_system_monitor(column)
		"settings": _render_settings(column)

func _render_desktop(column: VBoxContainer) -> void:
	_label(column, "KALI LINUX  /  XFCE WORKSPACE", 13, Color("#6aaee5"))
	_label(column, "Welcome back, %s" % profile_name, 30, Color("#eef6fc"))
	var intro := _label(column, "Your workstation includes the full Kali Linux virtual machine and lightweight training tools. Launch Kali to use its real desktop; the training apps remain available for the story missions.", 15, Color("#a9bfd0"))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var section := HBoxContainer.new()
	section.add_theme_constant_override("separation", 10)
	column.add_child(section)
	_label(section, "FAVORITES", 12, Color("#88a0b2"))
	var divider := HSeparator.new()
	divider.add_theme_color_override("color", Color("#1d3548"))
	column.add_child(divider)
	var launchers := GridContainer.new()
	launchers.columns = 3
	launchers.size_flags_vertical = Control.SIZE_EXPAND_FILL
	launchers.add_theme_constant_override("h_separation", 12)
	launchers.add_theme_constant_override("v_separation", 12)
	column.add_child(launchers)
	var apps := [
		["▧", "Full Kali Linux", "kali_vm", "Boot the isolated Kali virtual machine"],
		["▣", "Training Shell", "terminal", "Story mission command simulator"],
		["▤", "File Manager", "files", "Browse the virtual home folder"],
		["◎", "Web Browser", "browser", "Open the local training portal"],
		["✎", "Text Editor", "editor", "Edit saved training notes"],
		["⌘", "Network", "network", "View the fictional lab network"],
		["◉", "Packet Inspector", "packets", "Review simulated traffic"]
	]
	for app_data in apps:
		var launch_button := Button.new()
		launch_button.custom_minimum_size = Vector2(180, 106)
		launch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		launch_button.text = "%s\n%s\n%s" % [app_data[0], app_data[1], app_data[3]]
		launch_button.add_theme_font_size_override("font_size", 14)
		launch_button.add_theme_color_override("font_color", Color("#e0e9ef"))
		launch_button.add_theme_color_override("font_hover_color", Color("#ffffff"))
		launch_button.add_theme_stylebox_override("normal", _panel_style(Color("#111f30"), Color("#24415a")))
		launch_button.add_theme_stylebox_override("hover", _panel_style(Color("#172c41"), Color("#4d9fe0")))
		launch_button.pressed.connect(_show_app.bind(app_data[2]))
		launchers.add_child(launch_button)
	var footer := _label(column, "Places:  Home  ·  Desktop  ·  Documents  ·  Downloads     |     Session: %s@kali" % _terminal_user(), 12, Color("#8198aa"))
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _render_kali_vm(column: VBoxContainer) -> void:
	_label(column, "KALI LINUX  /  PREBUILT VIRTUAL MACHINE", 13, Color("#6aaee5"))
	_label(column, "Boot the full Kali desktop", 28, Color("#eef6fc"))
	var intro := _label(column, "Download Kali’s ready-to-run QEMU image once, then boot it directly in this window—no OS installation step. It needs about 2 GB RAM, QEMU, and 7-Zip. Kali can reach only the fictional game lab, never the internet or your LAN.", 14, Color("#a9bfd0"))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var screen_frame := PanelContainer.new()
	screen_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen_frame.custom_minimum_size.y = 330
	screen_frame.add_theme_stylebox_override("panel", _panel_style(Color("#050708"), Color("#273b47")))
	column.add_child(screen_frame)
	kali_vm_screen = TextureRect.new()
	kali_vm_screen.name = "KaliVmFramebuffer"
	kali_vm_screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kali_vm_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kali_vm_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kali_vm_screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kali_vm_screen.focus_mode = Control.FOCUS_ALL
	kali_vm_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	var opaque_shader := Shader.new()
	opaque_shader.code = "shader_type canvas_item; void fragment() { vec4 px = texture(TEXTURE, UV); COLOR = vec4(px.rgb, 1.0); }"
	var opaque_material := ShaderMaterial.new()
	opaque_material.shader = opaque_shader
	kali_vm_screen.material = opaque_material
	kali_vm_screen.gui_input.connect(_handle_kali_vm_input)
	screen_frame.add_child(kali_vm_screen)
	kali_vm_status = _label(column, "Checking QEMU and Kali image…", 13, Color("#a5bfce"))
	kali_vm_progress = _label(column, "", 12, Color("#82b79a"))
	var buttons := HFlowContainer.new()
	buttons.add_theme_constant_override("h_separation", 10)
	buttons.add_theme_constant_override("v_separation", 8)
	column.add_child(buttons)
	kali_vm_download_button = _button(buttons, "DOWNLOAD KALI VM  ·  3.9 GB", func(): kali_vm.download_kali_vm())
	kali_vm_boot_button = _button(buttons, "BOOT KALI", func(): kali_vm.boot_kali())
	kali_vm_stop_button = _button(buttons, "SHUT DOWN VM", func(): kali_vm.stop_vm())
	_label(column, "Login: kali / kali. Kali lab: 10.77.0.60 Halden Academy (SSH/HTTP), 10.77.0.61 Archive Node (HTTP). Try `ping 10.77.0.1`, `nmap -sV 10.77.0.60`, or `curl http://10.77.0.60`. Click the display to send input.", 12, Color("#8198aa"))
	_refresh_kali_vm_controls()

func _refresh_kali_vm_controls(_running: bool = false) -> void:
	if not is_instance_valid(kali_vm_download_button):
		return
	var qemu_ok: bool = kali_vm.qemu_available()
	var extractor_ok: bool = kali_vm.extractor_available()
	var vm_ready: bool = bool(kali_vm.has_vm_disk())
	var busy := bool(kali_vm.is_downloading) or bool(kali_vm.is_verifying) or bool(kali_vm.is_extracting)
	kali_vm_download_button.disabled = busy or vm_ready or not qemu_ok or not extractor_ok
	kali_vm_download_button.text = "KALI VM READY" if vm_ready else ("UNPACKING KALI…" if kali_vm.is_extracting else ("VERIFYING IMAGE…" if kali_vm.is_verifying else ("DOWNLOADING IMAGE…" if kali_vm.is_downloading else "DOWNLOAD KALI VM  ·  3.9 GB")))
	kali_vm_boot_button.disabled = not qemu_ok or not vm_ready or busy or bool(kali_vm.vm_running)
	kali_vm_stop_button.disabled = not bool(kali_vm.vm_running)
	if is_instance_valid(kali_vm_status) and kali_vm_status.text.begins_with("Checking QEMU"):
		if not qemu_ok:
			kali_vm_status.text = "QEMU not found. Install QEMU on this computer to run the full Kali operating system."
		elif not extractor_ok:
			kali_vm_status.text = "7-Zip not found. Install 7-Zip to unpack Kali’s prebuilt VM image."
		elif vm_ready:
			kali_vm_status.text = "Prebuilt Kali %s is ready. Start it inside the game." % kali_vm.KALI_VERSION
		else:
			kali_vm_status.text = "Official Kali %s QEMU image is ready to download." % kali_vm.KALI_VERSION

func _on_kali_vm_status(message: String) -> void:
	if is_instance_valid(kali_vm_status):
		kali_vm_status.text = message
	_refresh_kali_vm_controls()

func _on_kali_vm_download_progress(received: int, total: int) -> void:
	if not is_instance_valid(kali_vm_progress):
		return
	var received_mb := float(received) / 1048576.0
	if total > 0:
		kali_vm_progress.text = "%.0f%%  ·  %.0f / %.0f MB" % [100.0 * float(received) / float(total), received_mb, float(total) / 1048576.0]
	else:
		kali_vm_progress.text = "Downloaded %.0f MB" % received_mb

func _on_kali_vm_framebuffer(texture: Texture2D) -> void:
	if is_instance_valid(kali_vm_screen):
		kali_vm_screen.texture = texture

func _handle_kali_vm_input(event: InputEvent) -> void:
	if event is InputEventKey:
		kali_vm.send_key_event(event)
	elif event is InputEventMouse:
		if event is InputEventMouseButton and event.pressed and is_instance_valid(kali_vm_screen):
			kali_vm_screen.grab_focus()
		kali_vm.send_pointer_event(event.position, kali_vm_screen.size, event)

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
	if campaign_day == 6: return {"title":"Recon Begins", "objective":"Use Nmap to map open ports and services on fictional scan targets."}
	if campaign_day == 7: return {"title":"First Assessment", "objective":"Perform network reconnaissance with Nmap, DNS, WHOIS."}
	if campaign_day == 8: return {"title":"Web Foundations", "objective":"Inspect HTTP/HTTPS traffic, headers, and status codes."}
	if campaign_day == 9: return {"title":"Web Investigation", "objective":"Investigate browser developer tools: elements, network, cookies, storage."}
	if campaign_day == 10: return {"title":"Directory Discovery", "objective":"Perform web content discovery against the fictional web target."}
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
	var mono_font := load("res://assets/fonts/NotoSansMono-Regular.ttf") as Font
	var chrome := PanelContainer.new()
	chrome.add_theme_stylebox_override("panel", _panel_style(Color("#20262a"), Color("#3b484c")))
	column.add_child(chrome)
	var chrome_bar := HBoxContainer.new()
	chrome_bar.add_theme_constant_override("separation", 7)
	chrome.add_child(chrome_bar)
	for dot_color in [Color("#ff5f57"), Color("#febc2e"), Color("#28c840")]:
		_label(chrome_bar, "●", 12, dot_color)
	terminal_title_label = _label(chrome_bar, "Training Shell  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()], 13, Color("#d5dcdf"))
	terminal_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(chrome_bar, "KALI  /  TRAINING SHELL", 10, Color("#7f9998"))

	terminal_output = RichTextLabel.new()
	terminal_output.bbcode_enabled = true
	terminal_output.scroll_active = true
	terminal_output.scroll_following = true
	terminal_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_output.custom_minimum_size.y = 320
	terminal_output.add_theme_font_override("normal_font", mono_font)
	terminal_output.add_theme_font_size_override("normal_font_size", 14)
	terminal_output.add_theme_color_override("default_color", Color("#d8e2dd"))
	terminal_output.add_theme_stylebox_override("normal", _panel_style(Color("#080d0d"), Color("#253330")))
	if terminal_lines.is_empty():
		terminal_lines.append("[color=#91dc84]Kali GNU/Linux Rolling[/color]\n[color=#7b8e87]HACKER ROOT TRAINING SHELL  ·  commands are simulated[/color]\n\n[color=#687b75]Session opened for %s on pts/0. Type help to list available commands.[/color]" % _terminal_user())
	terminal_output.text = "\n\n".join(terminal_lines)
	column.add_child(terminal_output)
	var input_panel := PanelContainer.new()
	input_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0b1110"), Color("#30433b")))
	column.add_child(input_panel)
	var input_box := VBoxContainer.new()
	input_box.add_theme_constant_override("separation", 3)
	input_panel.add_child(input_box)
	var prompt_path := RichTextLabel.new()
	prompt_path.name = "TerminalPromptPath"
	prompt_path.bbcode_enabled = true
	prompt_path.fit_content = true
	prompt_path.custom_minimum_size.y = 22
	prompt_path.add_theme_font_override("normal_font", mono_font)
	prompt_path.add_theme_font_size_override("normal_font_size", 14)
	terminal_prompt_label = prompt_path
	prompt_path.text = _terminal_prompt_markup()
	input_box.add_child(prompt_path)
	var form := HBoxContainer.new()
	form.add_theme_constant_override("separation", 8)
	input_box.add_child(form)
	var prompt_symbol := _label(form, "└─$", 14, Color("#91dc84"))
	prompt_symbol.add_theme_font_override("font", mono_font)
	terminal_input = LineEdit.new()
	terminal_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	terminal_input.placeholder_text = ""
	terminal_input.add_theme_font_override("font", mono_font)
	terminal_input.add_theme_font_size_override("font_size", 14)
	terminal_input.add_theme_color_override("font_color", Color("#e0e9e2"))
	terminal_input.add_theme_color_override("caret_color", Color("#91dc84"))
	terminal_input.add_theme_stylebox_override("normal", _panel_style(Color("#0b1110"), Color("#0b1110")))
	terminal_input.add_theme_stylebox_override("focus", _panel_style(Color("#0b1110"), Color("#0b1110")))
	terminal_input.text_submitted.connect(_run_command)
	terminal_input.gui_input.connect(_handle_terminal_history)
	form.add_child(terminal_input)
	var run := _button(form, "ENTER  ↵", func(): _run_command(terminal_input.text))
	run.custom_minimum_size = Vector2(126, 40)
	_label(column, "SAFE SIMULATION  ·  ↑ / ↓ command history  ·  type help", 11, Color("#78918b"))
	terminal_input.grab_focus()

func _terminal_user() -> String:
	return profile_name.strip_edges().to_lower().replace(" ", "")

func _terminal_prompt_markup() -> String:
	var relative_path := _terminal_cwd_display()
	return "[color=#80938d]┌──([/color][color=#ff7784]%s[/color][color=#a0b0aa]㉿[/color][color=#69c9ef]kali[/color][color=#80938d])-[/color][color=#83c98a][%s][/color]" % [_terminal_user(),relative_path]

func _terminal_cwd_display() -> String:
	return "~" if terminal_cwd.is_empty() else (terminal_cwd if terminal_cwd.begins_with("/") else "~/%s" % terminal_cwd)

func _run_command(raw: String) -> void:
	var command := " ".join(raw.strip_edges().split(" ", false))
	var lowered := command.to_lower()
	if command.is_empty():
		return
	if not is_instance_valid(terminal_output):
		return
	var prompt_before := _terminal_prompt_markup()
	if is_instance_valid(terminal_input): terminal_input.clear()
	terminal_history.append(raw)
	history_cursor = terminal_history.size()
	var output := ""
	var command_parts := command.split(" ",false)
	var verb := command_parts[0].to_lower() if not command_parts.is_empty() else ""
	var canonical_command := lowered
	match verb:
		"help": output = _help_text()
		"whoami": output = _terminal_user()
		"pwd": output = _terminal_absolute_path()
		"clear":
			terminal_lines.clear()
			terminal_output.clear()
			output = ""
		"history": output = _history_text()
		"echo": output = command.trim_prefix(command_parts[0]).strip_edges()
		"ls":
			var normalized_parts := PackedStringArray()
			for part in command_parts: normalized_parts.append(part.to_lower())
			var long_format := normalized_parts.has("-l") or normalized_parts.has("-la") or normalized_parts.has("-al")
			var classify := normalized_parts.has("-f") or normalized_parts.has("--classify")
			var target := ""
			for part in command_parts.slice(1):
				if not part.begins_with("-"):
					target = part
			if long_format and _resolve_virtual_path(target if not target.is_empty() else ".") == "/home/%s/lab1" % _terminal_user():
				canonical_command = "ls -l lab1/"
			output = _list_directory(long_format,classify,target)
		"cd":
			var requested := command.substr(command.find(" ")+1).strip_edges() if command.contains(" ") else "~"
			var destination := terminal_previous_cwd if requested == "-" else _resolve_virtual_path(requested)
			if requested == "-" and terminal_previous_cwd.is_empty():
				destination = _terminal_home_path()
			if not _virtual_directory_exists(destination):
				output = "bash: cd: %s: No such file or directory" % requested
			else:
				terminal_previous_cwd = _terminal_absolute_path()
				terminal_cwd = _virtual_relative_path(destination)
		"mkdir":
			var recursive := command_parts.has("-p")
			var target_dir := _command_argument_after_flags(command_parts)
			if target_dir.is_empty(): output = "mkdir: missing operand"
			else: output = _virtual_mkdir(target_dir,recursive)
		"touch":
			var target_file := _command_argument_after_flags(command_parts)
			if target_file.is_empty(): output = "touch: missing file operand"
			else: output = _virtual_touch(target_file)
		"rm":
			var target_file := _command_argument_after_flags(command_parts)
			if target_file.is_empty(): output = "rm: missing operand"
			else: output = _virtual_rm(target_file,command_parts.has("-r") or command_parts.has("-rf"))
		"cat":
			var target_file := _command_argument_after_flags(command_parts)
			if target_file.is_empty(): output = "cat: missing file operand"
			else: output = _virtual_cat(target_file)
		"chmod":
			if command_parts.size() < 3: output = "chmod: missing operand"
			else: output = _virtual_chmod(command_parts[1],command_parts[2])
		"sudo":
			if command_parts.size() >= 4 and command_parts[1] == "chown": output = _virtual_chown(command_parts[2],command_parts[3])
			else: output = "sudo: simulated command not available"
		"ip":
			if command_parts.size() >= 2 and ["addr","a"].has(command_parts[1]): output = _network_interfaces(command_parts.has("eth0"))
			elif command_parts.size() >= 2 and command_parts[1] == "route": output = "default via 192.168.1.1 dev eth0\n192.168.1.0/24 dev eth0 proto kernel scope link"
			else: output = "Usage: ip {addr|route}"
		"ifconfig": output = _network_interfaces(false)
		"hostnamectl": output = " Static hostname: kali\n       Operating System: Kali GNU/Linux Rolling (simulated)\n                 Kernel: 6.6.0-game\n           Architecture: x86_64"
		"uname": output = "Linux kali 6.6.0-game #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux"
		"ss": output = "Netid  State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port\ntcp    LISTEN  0       128     0.0.0.0:22        0.0.0.0:*\ntcp    LISTEN  0       128     0.0.0.0:80        0.0.0.0:*"
		"ping": output = _simulate_ping(command_parts[1] if command_parts.size()>1 else "", "192.168.1.1" if command_parts.size()>1 and command_parts[1]=="gateway.local" else "192.168.1.60", 2 if command_parts.size()>1 and command_parts[1]=="gateway.local" else 42)
		"traceroute": output = "traceroute to %s (192.168.1.50), 2 hops max\n 1  192.168.1.1  2.1 ms\n 2  192.168.1.50  15.4 ms" % (command_parts[1] if command_parts.size()>1 else "target.local")
		"nslookup": output = "%s\nServer:  192.168.1.1\nAddress: 192.168.1.1#53\n\nName:    %s\nAddress: 192.168.1.60" % [command_parts[1] if command_parts.size()>1 else "target.local",command_parts[1] if command_parts.size()>1 else "target.local"]
		"whois": output = "Domain Name: %s\nRegistry Domain ID: SIMULATED\nRegistrar: HackerRoot Training Registry\nThis lookup is simulated inside the lab." % (command_parts[1] if command_parts.size()>1 else "target.local")
		"nmap": output = _simulate_nmap(command_parts)
		"curl": output = _simulate_curl(command_parts)
		"gobuster": output = "Gobuster simulated directory scan\n/status (Status: 200)\n/training (Status: 200)\n/admin (Status: 403)"
		"capture":
			if command_parts.size()>1 and command_parts[1]=="start":
				capture_active = true
				packet_events.clear()
				output = "Capture started on simulated eth0. No host traffic is observed."
			elif command_parts.size()>1 and command_parts[1]=="stop":
				capture_active = false
				output = "%d simulated packets captured." % packet_events.size()
			else: output = "Usage: capture {start|stop}"
		"packets": output = _packet_listing()
		"inspect": output = _inspect_packet(int(command_parts[1])-1 if command_parts.size()>1 and command_parts[1].is_valid_int() else 0)
		_: output = "%s: command not found. Type help for supported simulated commands." % command_parts[0]
	var task := _current_tasks().filter(func(item): return item.command == canonical_command)
	if not task.is_empty() and not output.begins_with("chmod:") and not output.begins_with("touch:") and not output.begins_with("cat:") and not output.begins_with("chown:") and not output.begins_with("Complete") and not output.begins_with("inspect:") and not output.begins_with("packets:"):
		var task_id: String = task[0].id
		if not completed.has(task_id) and _validate_task_result(lowered):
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
	var shown_command := raw.replace("[", "[[")
	if is_instance_valid(terminal_prompt_label): terminal_prompt_label.text = _terminal_prompt_markup()
	if is_instance_valid(terminal_title_label): terminal_title_label.text = "Training Shell  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()]
	if verb != "clear":
		_append_terminal("%s\n[color=#80938d]└─[/color][color=#91dc84]$[/color] %s\n%s" % [prompt_before, shown_command, output])
	if current_app == "packets": _show_app("packets")

func _validate_task_result(command: String) -> bool:
	if command == "packets": return not packet_events.is_empty()
	if command == "inspect 1": return not packet_events.is_empty()
	if command == "ping target.local" and campaign_day == 5: return capture_active and not packet_events.is_empty()
	if command == "ls -l lab1/": return files.has("lab1/secret.txt") and files["lab1/secret.txt"].mode == "0600"
	return true

func _help_text() -> String:
	var lines := ["Kali GNU/Linux Rolling — simulated command reference", ""]
	lines.append("Files: ls [-laF] [path], cd [path], pwd, mkdir [-p] path, touch file, cat file, chmod mode file, rm file, clear, history")
	lines.append("System: whoami, hostnamectl, uname -a, ip addr, ip route, ss, ifconfig")
	lines.append("Training network: ping host, traceroute host, nslookup host, whois host, nmap options host, curl URL, gobuster dir")
	lines.append("Packet lab: capture start|stop, packets, inspect number")
	lines.append("")
	for task in _current_tasks(): lines.append("  " + task.command)
	return "\n".join(lines)

func _list_directory(long_format: bool, classify: bool = false, requested_path: String = "") -> String:
	var absolute := _resolve_virtual_path(requested_path if not requested_path.is_empty() else ".")
	if absolute == "/": return "home"
	if absolute == "/home": return _terminal_user()
	if not _virtual_directory_exists(absolute):
		var entry_key := _virtual_key(absolute)
		if files.has(entry_key): return _format_virtual_entry(entry_key,entry_key.get_file(),long_format,classify)
		return "ls: cannot access '%s': No such file or directory" % requested_path
	var rows: Array[String] = []
	var prefix := _virtual_key(absolute)
	if not prefix.is_empty(): prefix += "/"
	for key in files.keys():
		var key_string := str(key)
		if not key_string.begins_with(prefix): continue
		var remainder := key_string.trim_prefix(prefix)
		if remainder.is_empty() or remainder.contains("/"): continue
		rows.append(_format_virtual_entry(key_string,remainder,long_format,classify))
	rows.sort()
	if rows.is_empty(): return ""
	return "\n".join(rows) if long_format else "    ".join(rows)

func _format_virtual_entry(key: String, label: String, long_format: bool, classify: bool) -> String:
	var item: Dictionary = files.get(key,{})
	var is_dir: bool = item.get("type","") == "dir"
	var display_name := label
	if classify and is_dir: display_name += "/"
	if not long_format:
		return "[color=#729fcf]%s[/color]" % display_name if is_dir else display_name
	var mode := str(item.get("mode","0755" if is_dir else "0644"))
	var permissions := _mode_to_permissions(mode,is_dir)
	var owner := str(item.get("owner",_terminal_user()))
	var bytes := 4096 if is_dir else str(item.get("content","")).to_utf8_buffer().size()
	return "%s  1 %-10s %-10s %6d Dec 05 12:00 %s" % [permissions,owner,owner,bytes,display_name]

func _terminal_home_path() -> String:
	return "/home/%s" % _terminal_user()

func _terminal_absolute_path() -> String:
	if terminal_cwd.begins_with("/"): return terminal_cwd
	return _terminal_home_path() if terminal_cwd.is_empty() else "%s/%s" % [_terminal_home_path(),terminal_cwd]

func _virtual_relative_path(absolute: String) -> String:
	if absolute == _terminal_home_path(): return ""
	if not absolute.begins_with(_terminal_home_path()+"/"): return absolute
	return absolute.trim_prefix(_terminal_home_path()+"/")

func _resolve_virtual_path(path: String) -> String:
	var source := path.strip_edges().replace("\\", "/")
	if source.is_empty() or source == "~": return _terminal_home_path()
	if source.begins_with("~/"): source = _terminal_home_path()+source.trim_prefix("~")
	elif not source.begins_with("/"): source = _terminal_absolute_path().path_join(source)
	var parts: Array[String] = []
	for part in source.split("/",false):
		if part == "." or part.is_empty(): continue
		if part == "..":
			if not parts.is_empty(): parts.pop_back()
		else: parts.append(part)
	return "/"+"/".join(parts)

func _virtual_key(absolute: String) -> String:
	if absolute == _terminal_home_path(): return ""
	if absolute == "/": return ""
	return absolute.trim_prefix(_terminal_home_path()+"/")

func _virtual_directory_exists(absolute: String) -> bool:
	if absolute == "/" or absolute == "/home" or absolute == _terminal_home_path(): return true
	var item: Dictionary = files.get(_virtual_key(absolute),{})
	return item.get("type","") == "dir"

func _ensure_virtual_home() -> void:
	var owner := _terminal_user()
	for name in ["Desktop","Documents","Downloads"]:
		if not files.has(name): files[name] = {"type":"dir","mode":"0755","owner":owner}
	if not files.has("Desktop/README.txt"):
		files["Desktop/README.txt"] = {"type":"file","content":"Welcome to the Kali training workstation.\nUse the app launcher to open Terminal, Files, Browser, Network, or Packet Inspector.\n","mode":"0644","owner":owner}
	if not files.has("Documents/notes.txt"):
		files["Documents/notes.txt"] = {"type":"file","content":"HackerRoot lab notes\n\nKeep commands inside the simulated training environment.\n","mode":"0644","owner":owner}

func _command_argument_after_flags(parts: PackedStringArray) -> String:
	for index in range(1,parts.size()):
		if not parts[index].begins_with("-"): return parts[index]
	return ""

func _virtual_mkdir(path: String, recursive: bool) -> String:
	var absolute := _resolve_virtual_path(path)
	var key := _virtual_key(absolute)
	if key.is_empty(): return "mkdir: cannot create directory '/': File exists"
	if files.has(key): return "mkdir: cannot create directory '%s': File exists" % path
	var parent_path := absolute.get_base_dir()
	if not _virtual_directory_exists(parent_path):
		if not recursive: return "mkdir: cannot create directory '%s': No such file or directory" % path
		var parent_relative := _virtual_relative_path(parent_path)
		var parent_key := _virtual_key(parent_path)
		if not parent_key.is_empty():
			var parent_result := _virtual_mkdir(parent_relative,true)
			if parent_result.begins_with("mkdir:"): return parent_result
	files[key] = {"type":"dir","mode":"0755","owner":_terminal_user()}
	_save_game()
	return ""

func _virtual_rm(path: String, recursive: bool) -> String:
	var key := _virtual_key(_resolve_virtual_path(path))
	if not files.has(key): return "rm: cannot remove '%s': No such file or directory" % path
	if files[key].get("type","") == "dir":
		var descendants: Array[String] = []
		for existing in files.keys():
			if str(existing).begins_with(key+"/"): descendants.append(str(existing))
		if not recursive: return "rm: cannot remove '%s': Is a directory" % path
		for child_key in descendants: files.erase(child_key)
	files.erase(key)
	_save_game()
	return ""

func _virtual_touch(path: String) -> String:
	var absolute := _resolve_virtual_path(path)
	var key := _virtual_key(absolute)
	if key.is_empty(): return "touch: cannot touch '/': Is a directory"
	if files.has(key): return ""
	if not _virtual_directory_exists(absolute.get_base_dir()): return "touch: cannot touch '%s': No such file or directory" % path
	files[key] = {"type":"file","content":"","mode":"0644","owner":_terminal_user()}
	_save_game()
	return ""

func _virtual_cat(path: String) -> String:
	var key := _virtual_key(_resolve_virtual_path(path))
	if not files.has(key): return "cat: %s: No such file or directory" % path
	var item: Dictionary = files[key]
	if item.get("type","") == "dir": return "cat: %s: Is a directory" % path
	return str(item.get("content",""))

func _virtual_chmod(mode: String, path: String) -> String:
	var key := _virtual_key(_resolve_virtual_path(path))
	if not files.has(key) or files[key].get("type","") == "dir": return "chmod: cannot access '%s': No such file" % path
	var normalized_mode := mode.trim_prefix("0")
	if normalized_mode.is_empty() or normalized_mode.length() > 3:
		return "chmod: invalid mode: '%s'" % mode
	for digit in normalized_mode:
		if not "01234567".contains(digit): return "chmod: invalid mode: '%s'" % mode
	files[key].mode = normalized_mode.pad_zeros(4)
	_save_game()
	return ""

func _virtual_chown(owner: String, path: String) -> String:
	var key := _virtual_key(_resolve_virtual_path(path))
	if not files.has(key): return "chown: cannot access '%s': No such file" % path
	if files[key].get("mode","") != "0600" and path.ends_with("secret.txt"): return "Complete chmod 600 first."
	files[key].owner = owner
	_save_game()
	return "[sudo] simulated privilege escalation granted for this command\nOwner changed to %s." % owner

func _mode_to_permissions(mode: String, is_dir: bool) -> String:
	var digits := mode.trim_prefix("0")
	while digits.length() < 3: digits = "0"+digits
	var result := "d" if is_dir else "-"
	for digit_text in digits.substr(digits.length()-3,3):
		var digit := int(digit_text)
		result += "r" if digit & 4 else "-"
		result += "w" if digit & 2 else "-"
		result += "x" if digit & 1 else "-"
	return result

func _history_text() -> String:
	var rows: Array[String] = []
	for index in range(terminal_history.size()): rows.append("%4d  %s" % [index+1,terminal_history[index]])
	return "\n".join(rows)

func _simulate_nmap(parts: PackedStringArray) -> String:
	var target := parts[parts.size()-1] if parts.size()>1 else "target.local"
	if parts.has("-sn"):
		return "Starting Nmap 7.94 ( simulated )\nNmap scan report for %s\nHost is up (0.0020s latency).\nNmap done: 1 IP address (1 host up) scanned" % target
	var rows := ["Starting Nmap 7.94 ( simulated )", "Nmap scan report for %s (192.168.1.60)" % target, "Host is up (0.042s latency).", "PORT     STATE SERVICE"]
	rows.append("22/tcp   open  ssh")
	if parts.has("-sV"): rows.append("80/tcp   open  http  nginx 1.24 (simulated)")
	else: rows.append("80/tcp   open  http")
	if parts.has("-O"): rows.append("OS details: Linux 6.x (simulated)")
	rows.append("Nmap done: 1 IP address (1 host up) scanned in 1.21 seconds")
	return "\n".join(rows)

func _simulate_curl(parts: PackedStringArray) -> String:
	var address := parts[parts.size()-1] if parts.size()>1 else "http://target.local"
	if parts.has("-I") or parts.has("-i"):
		return "HTTP/1.1 200 OK\nServer: nginx/1.24 (simulated)\nContent-Type: text/html; charset=utf-8\nConnection: close"
	return "<!doctype html>\n<html><title>HackerRoot Training Target</title><body>Fictional lab page for %s</body></html>" % address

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

func _render_files(column: VBoxContainer) -> void:
	_label(column, "KALI FILES  /  HOME DIRECTORY", 13, Color("#6aaee5"))
	_label(column, "File Manager", 29, Color("#eef6fc"))
	var path_row := HBoxContainer.new()
	path_row.add_theme_constant_override("separation",8)
	column.add_child(path_row)
	_label(path_row,"Location",12,Color("#8098aa"))
	_label(path_row,_terminal_absolute_path(),14,Color("#c8d7e4"))
	if not terminal_cwd.is_empty():
		_button(path_row,"UP",func():
			terminal_cwd = _virtual_relative_path(_terminal_absolute_path().get_base_dir())
			_show_app("files")
		)
	var card_grid := GridContainer.new()
	card_grid.columns = 3
	card_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_grid.add_theme_constant_override("h_separation",12)
	card_grid.add_theme_constant_override("v_separation",12)
	column.add_child(card_grid)
	var prefix := _virtual_key(_terminal_absolute_path())
	if not prefix.is_empty(): prefix += "/"
	var entries: Array[String] = []
	for key in files.keys():
		var key_string := str(key)
		if key_string.begins_with(prefix) and not key_string.trim_prefix(prefix).contains("/"):
			entries.append(key_string)
	entries.sort()
	for key in entries:
		var entry: Dictionary = files[key]
		var is_dir: bool = entry.get("type","") == "dir"
		var item_card := PanelContainer.new()
		item_card.custom_minimum_size = Vector2(150,88)
		item_card.add_theme_stylebox_override("panel",_panel_style(Color("#101b2a"),Color("#263f58")))
		card_grid.add_child(item_card)
		var details := _vbox(item_card,6)
		var icon := _label(details,"▰" if is_dir else "▤",21,Color("#70aef0" if is_dir else "#bbc8d4"),HORIZONTAL_ALIGNMENT_CENTER)
		icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := _label(details,key.get_file(),13,Color("#e2ebf2"),HORIZONTAL_ALIGNMENT_CENTER)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if is_dir:
			item_card.gui_input.connect(_handle_file_card_input.bind(key))
	_label(column,"Folders and files are stored in the game’s simulated home directory.",12,Color("#8198aa"))

func _handle_file_card_input(event: InputEvent, key: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		terminal_cwd = _virtual_relative_path(_terminal_home_path().path_join(key))
		_show_app("files")

func _render_browser(column: VBoxContainer) -> void:
	_label(column,"KALI WEB BROWSER  /  OFFLINE TRAINING PORTAL",13,Color("#6aaee5"))
	_label(column,"Browser",29,Color("#eef6fc"))
	var address := LineEdit.new()
	address.text = "https://academy.hackeroot.local"
	address.add_theme_font_size_override("font_size",14)
	address.add_theme_color_override("font_color",Color("#d6e3ed"))
	column.add_child(address)
	var page := PanelContainer.new()
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_stylebox_override("panel",_panel_style(Color("#f2f4f7"),Color("#b9c7d2")))
	column.add_child(page)
	var page_box := _vbox(page,15)
	_label(page_box,"HALDEN ACADEMY  /  STUDENT PORTAL",12,Color("#2671aa"))
	_label(page_box,"Welcome, %s" % profile_name,26,Color("#172b3f"))
	var article := _label(page_box,"Your workstation browser opens the local training portal and fictional lab pages. Try curl, nslookup, or whois in Terminal to inspect simulated responses.",15,Color("#334c62"))
	article.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(page_box,"OPEN DAY %02d MISSION" % campaign_day,func(): _show_app("mission"))

func _render_editor(column: VBoxContainer) -> void:
	_label(column,"KALI TEXT EDITOR  /  LOCAL VIRTUAL FILE",13,Color("#6aaee5"))
	_label(column,"Text Editor",29,Color("#eef6fc"))
	var file_path := "Documents/notes.txt"
	var editor := TextEdit.new()
	editor.name = "VirtualTextEditor"
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor.custom_minimum_size.y = 280
	editor.add_theme_font_size_override("font_size",14)
	editor.add_theme_color_override("font_color",Color("#d6e3ed"))
	editor.add_theme_color_override("background_color",Color("#101820"))
	editor.text = str(files.get(file_path,{}).get("content",""))
	column.add_child(editor)
	_button(column,"SAVE NOTES",_save_virtual_editor.bind(editor,file_path))

func _save_virtual_editor(editor: TextEdit, file_path: String) -> void:
	files[file_path] = {"type":"file","content":editor.text,"mode":str(files.get(file_path,{}).get("mode","0644")),"owner":_terminal_user()}
	_save_game()
	_show_toast("NOTES SAVED TO VIRTUAL FILESYSTEM")

func _render_system_monitor(column: VBoxContainer) -> void:
	_label(column,"SYSTEM MONITOR  /  SIMULATED KALI WORKSTATION",13,Color("#6aaee5"))
	_label(column,"System Monitor",29,Color("#eef6fc"))
	for metric in [["CPU",38.0,Color("#5db9ed")],["MEMORY",54.0,Color("#85c994")],["NETWORK",72.0 if capture_active else 12.0,Color("#d4a86b")]]:
		var row := VBoxContainer.new()
		column.add_child(row)
		_label(row,metric[0],12,Color("#a9bbca"))
		var meter := ProgressBar.new()
		meter.custom_minimum_size.y = 22
		meter.value = metric[1]
		meter.show_percentage = true
		row.add_child(meter)
	_label(column,"kali  •  Linux 6.6.0-game  •  x86_64  •  eth0 192.168.1.10",12,Color("#8198aa"))

func _render_settings(column: VBoxContainer) -> void:
	_label(column,"KALI SETTINGS  /  USER SESSION",13,Color("#6aaee5"))
	_label(column,"Settings",29,Color("#eef6fc"))
	for pair in [["User","%s@kali" % _terminal_user()],["Shell","zsh-compatible training shell"],["Network","eth0 · 192.168.1.10/24"],["Session","Safe simulated environment"]]:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",_panel_style(Color("#101b2a"),Color("#263f58")))
		column.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		_label(row,pair[0],13,Color("#88a0b2"))
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(spacer)
		_label(row,pair[1],13,Color("#e0e9ef"))

func _render_network(column: VBoxContainer) -> void:
	_label(column, "NETWORK LAB  /  FICTIONAL PRIVATE NETWORK", 13, Color("#57dec0"))
	_label(column, "Network overview", 29, Color("#eef6fc"))
	var map := HBoxContainer.new()
	map.alignment = BoxContainer.ALIGNMENT_CENTER
	map.add_theme_constant_override("separation", 18)
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(map)
	for pair in [["PLAYER WORKSTATION", "eth0  •  192.168.1.10/24", "#2fcab5"], ["GATEWAY", "192.168.1.1  •  2 ms", "#65a6ff"], ["MISSION SERVER", "target.local  •  192.168.1.60", "#c982ff"], ["KALI VM LAB", "10.77.0.20  •  isolated", "#a0a8ff"]]:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(190, 150)
		card.add_theme_stylebox_override("panel", _panel_style(Color("#102236"), Color(pair[2])))
		map.add_child(card)
		var details := _vbox(card, 14)
		_label(details, pair[0], 13, Color(pair[2]), HORIZONTAL_ALIGNMENT_CENTER)
		_label(details, pair[1], 14, Color("#d8e4ee"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(column, "The full Kali VM uses its own restricted 10.77.0.0/24 lab, with Halden Academy at .60 and Archive Node at .61. The Training Shell uses the separate story network. Neither lab routes to public internet targets.", 14, Color("#829aab"))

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
		_show_app("kali_vm")
		player.set_active(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func open_workstation(app: String = "kali_vm") -> void:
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
	if is_instance_valid(player):
		player.position = Vector3(4.0, 0.1, 3.0)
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
	var near_mentor := player_ground.distance_to(Vector2(2.8,-1.8)) < 2.7
	var near_console := player_ground.distance_to(Vector2(-3.2,-5.6)) < 2.7
	if near_mentor and player.active and not desktop.visible:
		interaction_label.text = "[E]  TALK TO MARA"
	elif near_console and player.active and not desktop.visible:
		interaction_label.text = "[E]  ACCESS VIRTUAL WORKSTATION"
	else:
		interaction_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not desktop.visible and player.active:
		var player_ground := Vector2(player.global_position.x,player.global_position.z)
		if player_ground.distance_to(Vector2(2.8,-1.8)) < 2.7:
			_open_dialogue()
		elif player_ground.distance_to(Vector2(-3.2,-5.6)) < 2.7:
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
