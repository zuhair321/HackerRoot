extends Node3D

const SAVE_PATH := "user://hacker_root_save.json"
const CYAN := Color("#41eaff")
const MAGENTA := Color("#f24cd8")
const TEAL := Color("#4cf2cf")
const AMBER := Color("#ffb952")
const VIOLET := Color("#9364ff")
const WORLD_X_LIMIT := 140.0
const WORLD_Z_MIN := -220.0
const WORLD_Z_MAX := 90.0
const LAB_NETWORKS := [
	{"name":"USER / TRAINING LAN", "vlan":10, "cidr":"10.77.0.0/24", "gateway":"10.77.0.1", "purpose":"Player workstations and academy targets"},
	{"name":"SERVER SERVICES", "vlan":20, "cidr":"10.77.20.0/24", "gateway":"10.77.20.1", "purpose":"Internal DNS, identity and application services"},
	{"name":"DMZ / PUBLIC SERVICES", "vlan":30, "cidr":"10.77.30.0/24", "gateway":"10.77.30.1", "purpose":"Fictional public-facing web and repository systems"},
	{"name":"NETWORK MANAGEMENT", "vlan":99, "cidr":"10.77.99.0/24", "gateway":"10.77.99.1", "purpose":"Switch, firewall and router management interfaces"},
	{"name":"FIREWALL / ROUTER TRANSIT", "vlan":254, "cidr":"198.51.100.0/30", "gateway":"198.51.100.2", "purpose":"Private edge link between firewall and core router"},
	{"name":"SIMULATED WAN", "vlan":255, "cidr":"203.0.113.0/30", "gateway":"203.0.113.1", "purpose":"Documentation-only upstream network; no real internet route"}
]
const LAB_DEVICES := [
	{"id":"kali","name":"Kali Workstation","host":"kali.local","kind":"WORKSTATION","role":"Player terminal and learning client","address":"10.77.0.20","mac":"02:77:00:00:00:20","vlan":10,"zone":"USER LAN","links":"Access-SW1 / Gi1/0/8","services":[],"scan_visible":true},
	{"id":"edge-fw","name":"Edge Firewall","host":"gateway.local","kind":"FIREWALL","role":"Stateful policy boundary, DNS relay and user default gateway","address":"10.77.0.1","mac":"02:77:00:00:00:01","vlan":10,"zone":"USER LAN","links":"Core-SW1 / trunk; Core-RTR1 / 198.51.100.0/30","services":[{"port":53,"name":"domain","version":"dnsmasq 2.89"}],"scan_visible":true,"interfaces":[{"name":"vlan10","address":"10.77.0.1/24","mac":"02:77:00:00:10:01","vlan":10},{"name":"vlan20","address":"10.77.20.1/24","mac":"02:77:00:00:20:01","vlan":20},{"name":"vlan30","address":"10.77.30.1/24","mac":"02:77:00:00:30:01","vlan":30},{"name":"vlan99","address":"10.77.99.1/24","mac":"02:77:00:00:99:01","vlan":99},{"name":"wan0","address":"198.51.100.1/30","mac":"02:77:00:00:fe:01","vlan":254}]},
	{"id":"core-router","name":"Core Router","host":"core-router.local","kind":"ROUTER","role":"Routes the firewall edge to a documentation-only simulated WAN","address":"10.77.99.2","mac":"02:77:00:00:99:02","vlan":99,"zone":"MANAGEMENT","links":"Edge-FW / transit; Core-SW1 / management VLAN 99; simulated WAN / 203.0.113.0/30","services":[{"port":161,"name":"snmp","version":"SNMPv3 lab telemetry","protocol":"udp"}],"scan_visible":true,"interfaces":[{"name":"mgmt0","address":"10.77.99.2/24","mac":"02:77:00:00:99:02","vlan":99},{"name":"transit0","address":"198.51.100.2/30","mac":"02:77:00:00:fe:02","vlan":254},{"name":"wan0","address":"203.0.113.2/30","mac":"02:77:00:00:ff:02","vlan":255}]},
	{"id":"core-switch","name":"Core Switch","host":"core-switch.local","kind":"L3 SWITCH","role":"802.1Q VLAN trunk aggregation and MAC learning","address":"10.77.99.10","mac":"02:77:00:00:99:10","vlan":99,"zone":"MANAGEMENT","links":"Core-RTR1; Access-SW1; Server-Rack-1","services":[{"port":161,"name":"snmp","version":"SNMPv3 lab telemetry","protocol":"udp"}],"scan_visible":true},
	{"id":"access-switch","name":"Access Switch","host":"access-switch.local","kind":"L2 SWITCH","role":"Player ports, VLAN access ports and 802.1Q uplink","address":"10.77.99.11","mac":"02:77:00:00:99:11","vlan":99,"zone":"MANAGEMENT","links":"Core-SW1 / Gi1/0/2; workstation and academy endpoints","services":[{"port":161,"name":"snmp","version":"SNMPv3 lab telemetry","protocol":"udp"}],"scan_visible":true},
	{"id":"academy","name":"Academy Web Server","host":"academy.local","kind":"SERVER","role":"Mission portal and web training target","address":"10.77.0.60","mac":"02:77:00:00:00:60","vlan":10,"zone":"USER LAN","links":"Access-SW1 / Gi1/0/12","services":[{"port":22,"name":"ssh","version":"OpenSSH 9.2p1"},{"port":80,"name":"http","version":"Apache httpd 2.4.57"},{"port":443,"name":"https","version":"Apache httpd 2.4.57"}],"scan_visible":true},
	{"id":"archive","name":"Archive Server","host":"archive.local","kind":"SERVER","role":"Fictional read-only evidence and documentation portal","address":"10.77.0.61","mac":"02:77:00:00:00:61","vlan":10,"zone":"USER LAN","links":"Access-SW1 / Gi1/0/13","services":[{"port":80,"name":"http","version":"HackerRoot Archive/1.0"}],"scan_visible":true},
	{"id":"nexus","name":"Nexus Repository Server","host":"nexus.local","kind":"SERVER","role":"Authorized target for service discovery exercises","address":"10.77.0.62","mac":"02:77:00:00:00:62","vlan":10,"zone":"USER LAN","links":"Access-SW1 / Gi1/0/14","services":[{"port":22,"name":"ssh","version":"OpenSSH 9.6p1 Debian"},{"port":80,"name":"http","version":"nginx 1.24.0"},{"port":443,"name":"https","version":"nginx 1.24.0"},{"port":3306,"name":"mysql","version":"MySQL 8.0.36"},{"port":8081,"name":"http","version":"Nexus Repository Manager 3.68.1"}],"scan_visible":true},
	{"id":"dns","name":"Internal DNS Resolver","host":"dns01.local","kind":"INFRA SERVER","role":"Private-zone DNS and lab hostname resolution","address":"10.77.20.10","mac":"02:77:00:00:20:10","vlan":20,"zone":"SERVER SERVICES","links":"Core-SW1 / Gi1/0/10","services":[{"port":53,"name":"domain","version":"BIND 9.18 lab resolver"}],"scan_visible":true},
	{"id":"dhcp","name":"DHCP and NTP Server","host":"infra01.local","kind":"INFRA SERVER","role":"Fictional DHCP leases, NTP time and syslog","address":"10.77.20.11","mac":"02:77:00:00:20:11","vlan":20,"zone":"SERVER SERVICES","links":"Core-SW1 / Gi1/0/11","services":[{"port":67,"name":"dhcp","version":"DHCPv4 lab service","protocol":"udp"},{"port":123,"name":"ntp","version":"NTPv4 lab service","protocol":"udp"},{"port":514,"name":"syslog","version":"UDP syslog lab receiver","protocol":"udp"}],"scan_visible":true},
	{"id":"web-dmz","name":"DMZ Web Gateway","host":"portal.dmz.local","kind":"DMZ SERVER","role":"Fictional public HTTPS reverse proxy","address":"10.77.30.10","mac":"02:77:00:00:30:10","vlan":30,"zone":"DMZ","links":"Core-SW1 / Gi1/0/20","services":[{"port":80,"name":"http","version":"nginx 1.24.0"},{"port":443,"name":"https","version":"nginx 1.24.0"}],"scan_visible":true},
	{"id":"vpn","name":"Remote Access VPN","host":"vpn.dmz.local","kind":"DMZ GATEWAY","role":"Fictional remote-access concentrator","address":"10.77.30.20","mac":"02:77:00:00:30:20","vlan":30,"zone":"DMZ","links":"Core-SW1 / Gi1/0/21","services":[{"port":500,"name":"isakmp","version":"IKEv2 training endpoint","protocol":"udp"},{"port":4500,"name":"ipsec-nat-t","version":"IPsec NAT-T training endpoint","protocol":"udp"}],"scan_visible":true}
]
const LAB_LINKS := [
	{"from":"Kali Workstation","to":"Access Switch","label":"VLAN 10 / access"},
	{"from":"Access Switch","to":"Core Switch","label":"802.1Q trunk"},
	{"from":"Core Switch","to":"Edge Firewall","label":"VLAN 10,20,30,99 / trunk"},
	{"from":"Core Switch","to":"Core Router","label":"VLAN 99 / management access"},
	{"from":"Edge Firewall","to":"Core Router","label":"198.51.100.0/30 / transit"},
	{"from":"Core Router","to":"SIMULATED WAN","label":"203.0.113.0/30 / documentation range"},
	{"from":"Core Switch","to":"Server Services","label":"VLAN 20"},
	{"from":"Core Switch","to":"DMZ Services","label":"VLAN 30 / firewall policy"}
]
const LAB_FIREWALL_POLICY := [
	{"action":"ALLOW","source":"VLAN 10 users","destination":"VLAN 20 services","service":"DNS 53/UDP,TCP; NTP 123/UDP"},
	{"action":"ALLOW","source":"VLAN 10 users","destination":"VLAN 30 DMZ","service":"HTTP 80/TCP; HTTPS 443/TCP"},
	{"action":"ALLOW","source":"VLAN 20 services","destination":"VLAN 30 DMZ","service":"HTTPS 443/TCP; syslog 514/UDP"},
	{"action":"DENY","source":"VLAN 10 users","destination":"VLAN 99 management","service":"All direct access; admin plane isolated"},
	{"action":"DENY","source":"WAN","destination":"RFC1918 networks","service":"Unsolicited inbound; stateful return traffic only"}
]
const MISSION_TASKS := [
	{"id":"d1_whoami","section":"01  /  MEET YOUR SYSTEM","command":"whoami","title":"Check the active account","learn":"whoami prints the Linux account running this terminal. It is different from your character callsign."},
	{"id":"d1_id","section":"01  /  MEET YOUR SYSTEM","command":"id","title":"Inspect user and group IDs","learn":"id shows numeric user and group IDs plus group membership. Linux uses these IDs when checking file access."},
	{"id":"d1_hostname","section":"01  /  MEET YOUR SYSTEM","command":"hostname","title":"Read the machine name","learn":"hostname prints the short name this system uses on a network. The training workstation identifies itself as kali."},
	{"id":"d1_uname","section":"01  /  MEET YOUR SYSTEM","command":"uname -a","title":"Read the kernel summary","learn":"uname -a prints kernel and architecture details. It describes the operating system environment, not the physical laptop model."},
	{"id":"d1_date","section":"01  /  MEET YOUR SYSTEM","command":"date","title":"Check the system clock","learn":"date prints the current system date and time. Timestamps help put logs and command output in order."},
	{"id":"d1_pwd","section":"01  /  MEET YOUR SYSTEM","command":"pwd","title":"Locate your starting folder","learn":"pwd means print working directory. Its absolute path shows exactly where relative file names will be created."},
	{"id":"d1_ls","section":"02  /  READ THE SHELL","command":"ls","title":"List the home folder","learn":"ls lists visible names in the current directory. It does not open or change those files."},
	{"id":"d1_ls_hidden","section":"02  /  READ THE SHELL","command":"ls -a","title":"Reveal hidden entries","learn":"-a includes hidden names that begin with a dot, such as .profile, plus the special . and .. directory entries."},
	{"id":"d1_ls_long","section":"02  /  READ THE SHELL","command":"ls -l","title":"Read a detailed listing","learn":"-l uses long format. Look at permissions, owner, group, size, and name; the first character identifies a file or directory."},
	{"id":"d1_ls_desktop","section":"02  /  READ THE SHELL","command":"ls Desktop","title":"List a specific folder","learn":"A path after ls selects a folder without changing your current location. Desktop is relative to the current directory."},
	{"id":"d1_help","section":"02  /  READ THE SHELL","command":"help","title":"Open the command reference","learn":"Use help when you forget supported syntax. The training shell documents the safe commands available in this game."},
	{"id":"d1_history","section":"02  /  READ THE SHELL","command":"history","title":"Review your command trail","learn":"history lists commands from this terminal session. It is useful for repeating a step or retracing how you reached a result."},
	{"id":"d1_cd_desktop","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd Desktop","title":"Enter Desktop","learn":"cd changes the current directory. Relative paths are interpreted from where you are now."},
	{"id":"d1_cd_parent","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd ..","title":"Return to the parent folder","learn":".. means the parent directory. From Desktop, cd .. returns to your home folder."},
	{"id":"d1_cd_documents","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd ~/Documents","title":"Use the home shortcut","learn":"~ expands to your home directory, so ~/Documents works no matter which folder you started from."},
	{"id":"d1_cd_previous","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd -","title":"Switch to the previous folder","learn":"cd - returns to the last directory you were in. It is a quick way to move back and forth between two locations."},
	{"id":"d1_cd_downloads","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd ~/Downloads","title":"Navigate by absolute shortcut","learn":"A home-relative path beginning with ~/ avoids ambiguity when your current directory changes."},
	{"id":"d1_cd_home","section":"03  /  MOVE BETWEEN FOLDERS","command":"cd ~","title":"Return home","learn":"cd with ~ returns to your home folder. Your personal work stays separate from system directories."},
	{"id":"d1_mkdir","section":"04  /  BUILD A WORKSPACE","command":"mkdir -p lab1","title":"Create a lab workspace","learn":"mkdir creates a directory. -p also creates missing parents and lets you safely repeat the command."},
	{"id":"d1_mkdir_nested","section":"04  /  BUILD A WORKSPACE","command":"mkdir -p lab1/archive","title":"Create a nested folder","learn":"A slash separates path components. With -p, mkdir creates lab1 and archive if either is missing."},
	{"id":"d1_touch_notes","section":"04  /  BUILD A WORKSPACE","command":"touch lab1/notes.txt","title":"Create your field notes","learn":"touch creates an empty file when it does not exist. Here the file is inside lab1, not in your home folder."},
	{"id":"d1_touch_archive","section":"04  /  BUILD A WORKSPACE","command":"touch lab1/archive/today.txt","title":"Create a nested file","learn":"The full relative path identifies both the archive folder and the new file. Parent directories must exist first."},
	{"id":"d1_ls_lab","section":"04  /  BUILD A WORKSPACE","command":"ls -la lab1/","title":"Inspect the workspace","learn":"-l shows file details and -a includes hidden entries. The trailing slash makes it clear that lab1 is a directory path."},
	{"id":"d1_write_note","section":"05  /  WRITE AND CHECK EVIDENCE","command":"echo GATEWAY=10.77.0.1 > lab1/notes.txt","title":"Record the gateway","learn":"echo prints text. > redirects it into a file and replaces the file's old contents; >> would append. This records the fictional lab gateway."},
	{"id":"d1_cat","section":"05  /  WRITE AND CHECK EVIDENCE","command":"cat lab1/notes.txt","title":"Read your field note","learn":"cat prints the saved contents. Confirm the gateway address before using it in later network missions."},
	{"id":"d1_wc","section":"05  /  WRITE AND CHECK EVIDENCE","command":"wc -l lab1/notes.txt","title":"Count lines in the note","learn":"wc counts text. -l counts newline-delimited lines, a quick way to check whether a report has the expected number of entries."},
	{"id":"d1_head","section":"05  /  WRITE AND CHECK EVIDENCE","command":"head -n 1 lab1/notes.txt","title":"Read the first line","learn":"head shows the beginning of a file. -n 1 limits the output to one line, useful when checking the opening of a long log."},
	{"id":"d1_tail","section":"05  /  WRITE AND CHECK EVIDENCE","command":"tail -n 1 lab1/notes.txt","title":"Read the last line","learn":"tail shows the end of a file. It is commonly used to check the newest lines in a growing log."},
	{"id":"d1_rm_temp","section":"05  /  WRITE AND CHECK EVIDENCE","command":"rm lab1/archive/today.txt","title":"Remove the temporary file","learn":"rm deletes the named file. Double-check the path before using it; command-line deletion may not have a recycle bin."},
	{"id":"d1_cleanup_check","section":"05  /  WRITE AND CHECK EVIDENCE","command":"ls -la lab1/archive/","title":"Verify the temporary file is gone","learn":"List the archive again after rm. Checking the result confirms only the intended file was removed and the folder remains."}
]

const AVATARS := [Color("#ff6828"), Color("#4b9cff"), Color("#bd79ff"), Color("#40d9c0"), Color("#dfebf6"), Color("#ff5d7d"), Color("#ff9c48"), Color("#6cf9d5"), Color("#ff6aa5"), Color("#c5e881")]
const ACCENTS := [Color("#41eaff"), Color("#b7ff61"), Color("#ff65c8"), Color("#ffb347"), Color("#ff54d2"), Color("#46ecd2"), Color("#ffc48a"), Color("#38c6ff")]
const OUTFITS := ["Street Runner", "Network Tech", "Ghost Operative"]
const HEAD_STYLES := ["Holo Visor", "Street Hair", "Signal Hood"]
const DAY_PALETTES := [Color("#f2c98d"), Color("#c58be8"), Color("#76d5ed"), Color("#ffab73"), Color("#ed7798"), Color("#ff6828"), Color("#4b9cff"), Color("#bd79ff"), Color("#40d9c0"), Color("#dfebf6"), Color("#ff5d7d")]

const KIT_PLATFORMS := "res://assets/models/cyber_kit/Platforms/"
const KIT_PICKUPS := "res://assets/models/cyber_kit/Pickups and Objects/"
const ENVIRONMENT_MODELS := "res://assets/models/environment/"
const DOWNLOADED_NETWORK_MODELS := "res://assets/models/environment/downloaded/"
const TEVY_SERVER_ROOM := DOWNLOADED_NETWORK_MODELS + "Tevy/tevy_server_room_lod1.glb"
const CC0_SERVER_RACK := DOWNLOADED_NETWORK_MODELS + "Mint/data_center_server_rack.glb"
const CC0_HOLOGRAM_PROJECTOR := DOWNLOADED_NETWORK_MODELS + "Mint/scifi_hologram_projector.glb"
const CC0_NETWORK_GLOBE := DOWNLOADED_NETWORK_MODELS + "Mint/floor_standing_globe.glb"
const POLYHAVEN_CABLE_KIT := DOWNLOADED_NETWORK_MODELS + "PolyHaven/modular_electric_cables/modular_electric_cables_1k.gltf"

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
	{"id":"d2_touch","command":"touch lab1/secret.txt","title":"Create the audit file","learn":"New files inherit the current user's ownership. An owner and permission bits are separate properties: ownership says who controls a file; mode bits say who may read, write, or run it."},
	{"id":"d2_chmod","command":"chmod 600 lab1/secret.txt","title":"Restrict access to the owner","learn":"In octal permissions, 6 means read plus write and 0 means no access. The three digits apply to owner, group, and everyone else. 600 means only the owner may read or write."},
	{"id":"d2_ls","command":"ls -l lab1/","title":"Verify the access mode","learn":"In the first ten characters of ls -l, -rw------- means a regular file with read/write for its owner and no group or public access. The remaining columns include owner and group."},
	{"id":"d2_chown","command":"sudo chown root lab1/secret.txt","title":"Transfer file ownership","learn":"chown changes the file owner. sudo requests elevated rights; this game simulates the privilege change and never alters a real host account."},
	{"id":"d2_verify_owner","command":"ls -l lab1/secret.txt","title":"Confirm the final file state","learn":"Check both parts of the result: the owner should be root and the mode should remain 600. A correct permission mode does not by itself prove the owner is correct."}
]
const DAY3_TASKS := [
	{"id":"d3_ip","command":"ip addr show eth0","title":"Inspect eth0 addressing","learn":"Read interface state, MAC address, and IPv4 prefix. /24 means the first 24 bits identify the local network."},
	{"id":"d3_host","command":"hostnamectl","title":"Inspect system identity","learn":"The hostname names a machine on the network; the OS and kernel lines identify the software running on it."},
	{"id":"d3_ss","command":"ss -tuln","title":"Inspect listening services","learn":"ss lists sockets. -t selects TCP, -u UDP, -l listening sockets, and -n keeps numeric addresses and ports."},
	{"id":"d3_dns","command":"nslookup nexus.local","title":"Resolve the lab server name","learn":"DNS maps names to addresses. Confirm nexus.local resolves to 10.77.0.62 so you can use a memorable name instead of an IP in later labs."},
	{"id":"d3_ping","command":"ping -c 2 10.77.0.1","title":"Reach the local gateway","learn":"ping checks reachability with echo requests. -c 2 sends two requests; this target is the simulated private lab gateway."}
]
const DAY4_TASKS := [
	{"id":"d4_ip","command":"ip route","title":"Inspect local routes","learn":"A default route is the next hop used when no more specific route matches a destination."},
	{"id":"d4_http","command":"curl -I http://academy.local","title":"Check the academy web service","learn":"curl -I asks for response headers without downloading the page body. A 200 status means the service answered this request; it does not describe the whole server's security."},
	{"id":"d4_trace","command":"traceroute 10.77.0.60","title":"Trace the lab server route","learn":"Traceroute lists intermediate hops. Asterisks can mean a router did not answer, not necessarily that the destination is down."},
	{"id":"d4_ping","command":"ping -c 2 10.77.0.60","title":"Confirm the lab server responds","learn":"Compare latency and packet loss with the gateway. These replies are generated by the game's private lab simulator."}
]
const DAY5_TASKS := [
	{"id":"d5_start","command":"capture start","title":"Start a packet capture","learn":"Start the lab capture before generating traffic. Captures in this prototype contain simulated events only."},
	{"id":"d5_ping","command":"ping -c 2 10.77.0.60","title":"Generate lab traffic","learn":"With capture active, each echo request and reply becomes an ICMP packet event."},
	{"id":"d5_packets","command":"packets","title":"List captured packets","learn":"Compare packet source and destination. Requests go from your workstation to the server; replies travel back."},
	{"id":"d5_inspect","command":"inspect 1","title":"Inspect a packet","learn":"A packet record shows frame number, addresses, protocol, and size. It is a simplified view, not a full packet dump."},
	{"id":"d5_reply","command":"inspect 2","title":"Inspect the reply packet","learn":"The reply reverses the source and destination addresses. Matching the request and reply confirms the simulated exchange completed in both directions."},
	{"id":"d5_stop","command":"capture stop","title":"Stop the capture","learn":"Stopping a capture prevents later commands from adding more events until you start a new capture."}
]
const DAY6_TASKS := [
	{"id":"d6_nmap","command":"nmap -sV nexus.local","title":"Fingerprint Nexus services","learn":"-sV probes open ports for service banners. Match each port to its service and version; a version string is evidence to investigate, not proof of a vulnerability."},
	{"id":"d6_nmap_ping","command":"nmap -sn 10.77.0.0/24","title":"Discover lab hosts","learn":"-sn performs host discovery without a port scan. Record which private 10.77.0.x addresses respond before choosing a target."},
	{"id":"d6_nmap_ports","command":"nmap -p 1-1000 nexus.local","title":"Inspect Nexus ports","learn":"-p 1-1000 checks only the first 1,000 TCP ports. Compare this result with the service list and remember that a missing port may simply be outside the chosen range."},
	{"id":"d6_nmap_os","command":"sudo nmap -O nexus.local","title":"Identify the Nexus OS","learn":"-O estimates an operating system from network fingerprints and may need elevated privileges. Treat the result as a best-effort clue; this game supplies a fictional Linux fingerprint."}
]
const DAY7_TASKS := [
	{"id":"d7_recon_list","command":"nmap -sV -p- scanme.hackeroot.local","title":"Full port version scan","learn":"-p- checks all 65,535 TCP ports and -sV probes discovered services. This takes longer than a default scan; compare the added ports with Day 6."},
	{"id":"d7_recon_dns","command":"nslookup scanme.hackeroot.local","title":"Resolve the target name","learn":"nslookup asks the configured DNS server for the target's address. Confirm the answer is inside the fictional lab range before scanning."},
	{"id":"d7_recon_whois","command":"whois scanme.hackeroot.local","title":"Review registration data","learn":"WHOIS shows registry-style contact and domain metadata. The training response is fictional; on real work, only investigate domains you are authorized to assess."},
	{"id":"d7_recon_report","command":"nmap -p 22,80,443 scanme.hackeroot.local","title":"Summarize expected services","learn":"This focused scan checks common SSH and web ports. Compare its open ports with the full scan and note that a filtered or closed result means something different from an open service."}
]
const DAY8_TASKS := [
	{"id":"d8_web_http","command":"curl -I http://scanme.hackeroot.local","title":"Fetch HTTP headers","learn":"-I requests headers without the page body. Read the status line, Server, and Content-Type to identify how the site answered."},
	{"id":"d8_web_https","command":"curl -kI https://scanme.hackeroot.local","title":"Fetch HTTPS headers","learn":"HTTPS protects traffic with TLS. -k skips certificate validation for this training request; it is a troubleshooting option, not a safe default for real browsing."},
	{"id":"d8_web_status","command":"curl -s -o /dev/null -w \"%{http_code}\" http://target.local","title":"Check HTTP status code","learn":"-s hides progress, -o /dev/null discards the body, and -w prints the response code. 2xx usually indicates success, 3xx redirection, 4xx a client-side issue, and 5xx a server-side issue."},
	{"id":"d8_web_header","command":"curl -sI http://scanme.hackeroot.local | grep -i server","title":"Extract Server header","learn":"The pipe sends curl's output to grep. -i matches Server regardless of case; filtering output helps isolate one useful header from the full response."}
]
const DAY9_TASKS := [
	{"id":"d9_web_elements","command":"curl -s http://scanme.hackeroot.local/","title":"Inspect the page structure","learn":"The response body is a simplified HTML page. Look for elements, attributes, and visible text; real browser developer tools show the live DOM after scripts run."},
	{"id":"d9_web_network","command":"curl -sI http://scanme.hackeroot.local/","title":"Inspect a page response","learn":"The response headers show the server's status and content type. Browser Network panels add timing, request headers, and the full request sequence."},
	{"id":"d9_web_cookies","command":"curl -s http://scanme.hackeroot.local/cookies","title":"Inspect a cookie example","learn":"The training page shows a sample cookie record. Cookies may carry session identifiers; avoid sharing secrets and use Secure, HttpOnly, and SameSite protections in real applications."},
	{"id":"d9_web_storage","command":"curl -s http://scanme.hackeroot.local/storage","title":"Inspect a storage example","learn":"This response is JSON representing browser storage. JSON uses key-value pairs; data in local storage is available to page scripts, so sensitive secrets should not be stored there."}
]
const DAY10_TASKS := [
	{"id":"d10_web_dir","command":"gobuster dir -u http://scanme.hackeroot.local -w /usr/share/wordlists/dirb/common.txt","title":"Discover web paths","learn":"Gobuster tests candidate paths from a wordlist. Review status codes and avoid treating every discovered path as a weakness; this target and response are simulated."},
	{"id":"d10_web_robots","command":"curl -s http://scanme.hackeroot.local/robots.txt","title":"Read robots.txt","learn":"robots.txt gives crawler guidance and may reveal interesting path names. It is public information, not an access-control mechanism."},
	{"id":"d10_web_sitemap","command":"curl -s http://scanme.hackeroot.local/sitemap.xml","title":"Read the sitemap","learn":"A sitemap lists pages a site wants search engines to discover. Compare its paths with robots.txt and your directory scan."},
	{"id":"d10_web_hidden","command":"curl -sI http://scanme.hackeroot.local/.hidden","title":"Check a discovered path","learn":"A status code helps distinguish an available page from a missing or restricted one. A hidden URL is not secure merely because it is hard to guess."}
]

const FIELD_NOTE_SPOTS := [
	Vector3(8.0, 0.0, -25.0),
	Vector3(25.0, 0.0, -13.0),
	Vector3(-14.5, 0.0, -2.0),
	Vector3(14.5, 0.0, -2.0),
	Vector3(15.0, 0.0, -15.0),
	Vector3(-19.0, 0.0, -73.0),
	Vector3(19.0, 0.0, -73.0),
	Vector3(-35.0, 0.0, -94.0),
	Vector3(0.0, 0.0, -104.0),
	Vector3(35.0, 0.0, -94.0)
]
const FIELD_NOTE_STORIES := [
	"MARA'S CASE FILE\nA power flicker erased the local onboarding notes. Work through this 30-command field lesson: learn the machine, move through its folders, rebuild the workspace, and verify the gateway note before touching the network.",
	"MARA'S CASE FILE\nA shared workstation contains an audit file that should be private. Set its access mode, transfer ownership through the simulated sudo flow, then verify both properties.",
	"MARA'S CASE FILE\nThe academy inventory has a new lab server. Identify this workstation, find its listening services, resolve the server name, and confirm the gateway responds.",
	"MARA'S CASE FILE\nThe academy team reports a connection delay. Check the default route, confirm the web service answers, trace the hops, and compare end-to-end reachability.",
	"MARA'S CASE FILE\nA training alert mentions unexpected traffic. Capture only your own simulated ping to the authorized academy server, inspect the request and reply, then stop the capture.",
	"MARA'S CASE FILE\nMap the fictional Nexus host and record which services it exposes.",
	"MARA'S CASE FILE\nBuild an authorized reconnaissance summary for the fictional training target.",
	"MARA'S CASE FILE\nCompare HTTP and HTTPS responses from the fictional web service.",
	"MARA'S CASE FILE\nInspect synthetic page, response, cookie, and storage examples.",
	"MARA'S CASE FILE\nUse the lab wordlist to find public training paths, then inspect the site's guidance files."
]
const MISSION_DEBRIEFS := [
	"Workspace restored. The field note now contains the private lab gateway address.",
	"Audit file secured. The verified mode and owner now match the handoff requirements.",
	"Workstation identity and name resolution are recorded; the gateway responds.",
	"The route reaches the academy and its HTTP service answers. The simulated path is healthy.",
	"Request and reply packets match. Capture stopped with no host traffic included.",
	"Nexus service inventory recorded from the fictional lab.",
	"Host discovery and domain metadata collected for the authorized training target.",
	"Web response behavior compared across HTTP and HTTPS.",
	"Synthetic web data examined without exposing real user information.",
	"Training paths checked and discovery notes complete."
]

var player: CyberCharacter
var hud: Control
var world_ui: Control
var menu_screen: Control
var create_screen: Control
var desktop: Control
var workstation_sidebar: PanelContainer
var workstation_toggle_button: Button
var interaction_label: Label
var mission_summary: Label
var mission_header: Label
var dialogue_panel: PanelContainer
var field_note_panel: PanelContainer
var field_note_content: RichTextLabel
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
var gameplay_camera_cull_mask := 0xFFFFFFFF
var world_time := 0.0
var profile_name := "Operator"
var avatar_color := AVATARS[0]
var accent_color := ACCENTS[0]
var outfit_style := OUTFITS[0]
var head_style := HEAD_STYLES[0]
var completed: Array[String] = []
var read_field_notes: Array[int] = []
var learning_xp := 0
var campaign_day := 1
var capture_active := false
var packet_events: Array[Dictionary] = []
var gallery_packet_lights: Array[Dictionary] = []
var current_app := "mission"
var terminal_output: RichTextLabel
var terminal_input: LineEdit
var terminal_prompt_label: RichTextLabel
var terminal_title_label: Label
var terminal_lines: Array[String] = []
var terminal_history: Array[String] = []
var history_cursor := 0
var files: Dictionary = {}
var terminal_cwd := ""
var terminal_previous_cwd := ""
var save_exists := false
const WSL_DISTRO := "kali-linux"
var wsl_probe_thread := Thread.new()
var wsl_command_thread := Thread.new()
var wsl_available := false
var wsl_user := ""
var wsl_status_text := "Kali WSL is only available in the Windows build."
var wsl_pending_command := ""
var wsl_pending_prompt := ""
var wsl_pending_cwd := ""
var wsl_mode_label: Label
var wsl_info_label: Label

func _ready() -> void:
	world_camera = $Camera3D
	gameplay_camera_cull_mask = world_camera.cull_mask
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
	if OS.get_name() == "Windows":
		wsl_status_text = "Checking for the Kali WSL distribution…"
		wsl_probe_thread.start(_probe_kali_wsl)

func _build_world() -> void:
	_build_ground_and_paths()
	_build_perimeter_wall()
	_build_landmark_home(Vector3(0, 0, -10), CYAN, "HACKER ROOT")
	_build_landmark_server(Vector3(0, 0, -30), CYAN)
	_build_city_wings()
	_build_silicon_valley_district()
	_build_landmark_station(Vector3(20, 0, -8), TEAL)
	_build_mentor(Vector3(2.8, 0, -1.8))
	_build_street_console(Vector3(-3.2, 0, -5.6))
	_build_training_gate(Vector3(11.3, 0, -11.2))
	_build_mission_marker()
	_build_trees_and_bushes()
	_build_foliage()
	_build_side_network_nodes()
	_build_network_architecture_landmarks()
	_build_network_index_board()
	_build_tcp_ip_physical_gallery()
	_build_left_applications_district()
	_build_right_routing_wireless_district()
	_build_rear_core_security_district()
	_build_side_signage()
	_build_field_notes()

func _build_field_notes() -> void:
	var day_names := ["FIRST CONTACT", "SYSTEM EXPLORER", "THE NETWORK", "NETWORK TOOLS", "PACKET HUNTER", "NEXUS RECON", "FIRST ASSESSMENT", "WEB FOUNDATIONS", "WEB INVESTIGATION", "DIRECTORY DISCOVERY"]
	for index in FIELD_NOTE_SPOTS.size():
		var day := index + 1
		var stand := Node3D.new()
		stand.name = "FieldNotes_Day_%02d" % day
		stand.position = FIELD_NOTE_SPOTS[index]
		add_child(stand)
		var base := _world_box(stand,"NoteStand",Vector3(0,0.42,0),Vector3(0.85,0.84,0.58),Color("#293c4c"))
		base.material_override = _cyber_steel_material(Color("#c5d5df"),TEAL)
		var paper := _world_box(stand,"PaperDocument",Vector3(0,0.89,0),Vector3(0.66,0.045,0.45),Color("#d9dfd1"),false)
		paper.rotation_degrees.x = -9.0
		var heading := Label3D.new()
		heading.name = "FieldNoteHeading"
		heading.text = "FIELD NOTES\nDAY %02d  /  %s" % [day, day_names[index]]
		heading.position = Vector3(0,1.35,0)
		heading.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		heading.font_size = 32
		heading.pixel_size = 0.006
		heading.modulate = Color("#a8ffe5")
		heading.outline_size = 6
		heading.outline_modulate = Color("#10242e")
		stand.add_child(heading)
		var glow := _world_sphere(stand,"NoteSignal",Vector3(0,1.75,0),0.09,Color("#76f4cf"),true)
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_tcp_ip_physical_gallery() -> void:
	# Five large, walk-around scenes show the logical TCP/IP layers through
	# familiar physical network equipment. The layers are concepts, not devices.
	var gallery := Node3D.new()
	gallery.name = "TCPIPFiveLayerPhysicalGallery"
	gallery.position = Vector3(0,0,-122)
	add_child(gallery)
	var floor := _world_box(gallery,"NetworkGalleryFloor",Vector3(0,0.025,3),Vector3(112,0.06,24),Color("#aeb9b3"))
	floor.material_override = _paver_material(Color("#b9c3bd"),0.52)
	_add_3d_sign(gallery,Vector3(0,10.5,0),"TCP/IP  /  FIVE LAYERS  /  PHYSICAL WORLD",Color("#a6fff0"),0.55,true)
	_add_3d_sign(gallery,Vector3(0,9.1,0),"Walk through the equipment to see how one message travels.",Color("#e2eeeb"),0.26,true)
	var layers := [
		{"name":"01  PHYSICAL","plain":"Cables carry light or electrical signals.","tint":Color("#f1c56b")},
		{"name":"02  LINK / DATA LINK","plain":"Switches deliver frames using local MAC addresses.","tint":Color("#56d8c4")},
		{"name":"03  INTERNET","plain":"Routers move IP packets between networks.","tint":Color("#75b8ff")},
		{"name":"04  TRANSPORT","plain":"TCP checks delivery; UDP sends with less setup.","tint":Color("#c18bff")},
		{"name":"05  APPLICATION","plain":"Apps use services such as web, DNS, and SSH.","tint":Color("#ff9d78")}
	]
	var x_positions := [-44.0,-22.0,0.0,22.0,44.0]
	for index in layers.size():
		var layer: Dictionary = layers[index]
		var bay := Node3D.new()
		bay.name = "TCPIPLayer_%02d" % (index+1)
		bay.position = Vector3(x_positions[index],0,0)
		gallery.add_child(bay)
		var plinth := _world_box(bay,"EquipmentBayBase",Vector3(0,0.36,0),Vector3(20,0.72,15),Color("#53656a"),true)
		plinth.material_override = _cyber_steel_material(Color("#adbdbc"),layer.tint)
		_world_box(bay,"LayerAccent",Vector3(0,0.76,7.52),Vector3(18.5,0.08,0.08),layer.tint,false,true)
		_add_3d_sign(bay,Vector3(0,8.0,7.35),layer.name,layer.tint,0.46,true)
		_add_3d_sign(bay,Vector3(0,7.2,7.35),layer.plain,Color("#ffffff"),0.22,true)
		_world_cylinder(bay,"EquipmentFrameLeft",Vector3(-9,3.8,-5.8),0.10,0.14,6,Color("#66787d"),8)
		_world_cylinder(bay,"EquipmentFrameRight",Vector3(9,3.8,-5.8),0.10,0.14,6,Color("#66787d"),8)
		_world_cylinder(bay,"EquipmentFrameTop",Vector3(0,6.8,-5.8),0.10,0.10,18,Color("#66787d"),8)
		match index:
			0: _build_physical_layer(bay)
			1: _build_data_link_layer(bay)
			2: _build_internet_layer(bay)
			3: _build_transport_layer(bay)
			4: _build_application_layer(bay)
	for index in range(4):
		var color: Color = layers[index].tint
		var cable := _world_cylinder(gallery,"LayerPathCable_%02d" % index,Vector3(-33+float(index)*22,1.15,-6.2),0.075,0.075,22,color,8)
		cable.rotation.z = PI*0.5
		cable.material_override = _world_material(color,0.24,color)
		cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var path := _world_box(gallery,"GalleryWalkway",Vector3(0,0.04,13),Vector3(106,0.07,4),Color("#7d918d"))
	path.material_override = _paver_material(Color("#bcc7bf"),0.5)
	var boulevard_link := _world_box(self,"GalleryBoulevardConnector",Vector3(0,0.035,-112),Vector3(18,0.06,10),Color("#b8c3bd"))
	boulevard_link.material_override = _paver_material(Color("#bcc7bf"),0.5)
	var direction := Node3D.new()
	direction.name = "TCPIPGalleryWayfinding"
	direction.position = Vector3(0,0,-109.5)
	add_child(direction)
	_world_cylinder(direction,"SignPost",Vector3(0,1.7,0),0.07,0.10,3.4,Color("#65767a"),8)
	_world_box(direction,"SignPanel",Vector3(0,2.65,0.05),Vector3(10,1.2,0.2),Color("#203743"))
	_add_3d_sign(direction,Vector3(0,2.78,0.18),"TCP/IP 3D NETWORK WALK  ↑",Color("#b4f8e9"),0.22,true)

func _build_physical_layer(parent: Node3D) -> void:
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"server-rack.glb","CablePlantRack",Vector3(-5.8,0.75,-2.4),Vector3(0,180,0),Vector3.ONE*0.78)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"rack-server.glb","OpticalTransportUnit",Vector3(2.4,0.78,-2),Vector3(0,180,0),Vector3.ONE*0.92)
	_world_box(parent,"FiberPatchPanel",Vector3(-5.8,2.55,1.1),Vector3(5,0.48,0.72),Color("#263843"))
	_world_box(parent,"CopperPatchPanel",Vector3(-5.8,1.92,1.1),Vector3(5,0.36,0.72),Color("#35454b"))
	for port in range(12):
		var px := -7.9+float(port)*0.38
		_world_sphere(parent,"FiberPort",Vector3(px,2.56,1.5),0.075,Color("#66e7d7") if port%2==0 else Color("#f2bf67"),true)
		var cable := _world_cylinder(parent,"PatchLead",Vector3(px,1.39,2.05),0.035,0.035,1.35,Color("#48b9b1") if port%2==0 else Color("#bc8a4c"),6)
		cable.rotation.x = PI*0.5
	var spool := TorusMesh.new()
	spool.inner_radius = 0.36
	spool.outer_radius = 0.45
	var coil := MeshInstance3D.new()
	coil.name = "FiberCableCoil"
	coil.mesh = spool
	coil.position = Vector3(5.8,1.15,1)
	coil.material_override = _world_material(Color("#52d7cc"),0.28)
	parent.add_child(coil)

func _build_data_link_layer(parent: Node3D) -> void:
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"network-switch.glb","EthernetAccessSwitch",Vector3(0,1.05,-1.4),Vector3(0,180,0),Vector3.ONE*1.3)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"desktop-workstation.glb","EthernetClientA",Vector3(-6,0.76,2.6),Vector3(0,-15,0),Vector3.ONE*0.7)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"desktop-workstation.glb","EthernetClientB",Vector3(6,0.76,2.6),Vector3(0,15,0),Vector3.ONE*0.7)
	for side in [-1.0,1.0]:
		var link := _world_cylinder(parent,"EthernetDropCable",Vector3(side*3.8,1.38,1.4),0.045,0.045,4.6,Color("#54d4c4"),8)
		link.rotation.z = 0.42*side

func _build_internet_layer(parent: Node3D) -> void:
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"network-switch.glb","LANRouterModel",Vector3(-4.4,1,-1.1),Vector3(0,180,0),Vector3.ONE*1.2)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"network-switch.glb","EdgeFirewallModel",Vector3(4.4,1,-1.1),Vector3(0,180,0),Vector3.ONE*1.2)
	for side in [-1.0,1.0]:
		var route := _world_cylinder(parent,"RoutedNetworkLink",Vector3(side*1.1,1.38,-1.1),0.065,0.065,4.7,Color("#70b9ff"),8)
		route.rotation.z = PI*0.5
		_world_sphere(parent,"PacketHopLight",Vector3(side*1,1.6,2.2),0.16,Color("#76baff"),true)
	_add_3d_sign(parent,Vector3(-4.4,2.6,0.4),"ROUTER",Color("#8fc8ff"),0.18,true)
	_add_3d_sign(parent,Vector3(4.4,2.6,0.4),"FIREWALL",Color("#ffd28b"),0.18,true)

func _build_transport_layer(parent: Node3D) -> void:
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"rack-server.glb","TCPClientEndpoint",Vector3(-6,0.78,-1.8),Vector3(0,180,0),Vector3.ONE*0.68)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"rack-server.glb","TCPServerEndpoint",Vector3(6,0.78,-1.8),Vector3(0,180,0),Vector3.ONE*0.68)
	var tcp_track := _world_cylinder(parent,"TCPDataTrack",Vector3(0,2.7,0.45),0.09,0.09,11.2,Color("#77549d"),10)
	tcp_track.rotation.z = PI*0.5
	var ack_track := _world_cylinder(parent,"TCPAckTrack",Vector3(0,2.15,0.45),0.07,0.07,11.2,Color("#456f83"),10)
	ack_track.rotation.z = PI*0.5
	var udp_track := _world_cylinder(parent,"UDPDatagramTrack",Vector3(0,2.7,-3.3),0.08,0.08,11.2,Color("#387b70"),10)
	udp_track.rotation.z = PI*0.5
	_add_3d_sign(parent,Vector3(0,6.25,7.35),"TCP OPENS WITH 3 MESSAGES",Color("#e3c3ff"),0.27,true)
	_add_3d_sign(parent,Vector3(0,5.62,7.35),"SYN  →     SYN-ACK  ←     ACK  →",Color("#ffffff"),0.22,true)
	_add_3d_sign(parent,Vector3(0,5.0,7.35),"Why 3? Each device confirms both start numbers; 2 messages cannot do both.",Color("#ffffff"),0.18,true)
	_add_3d_sign(parent,Vector3(0,4.42,7.35),"SEQ + ACK + checksum + timer  =  reliable ordered bytes",Color("#e8eaf0"),0.16,true)
	_add_3d_sign(parent,Vector3(0,3.92,7.35),"Window pipelining sends several segments before all ACKs return.",Color("#e8eaf0"),0.15,true)
	_add_3d_sign(parent,Vector3(0,3.42,7.35),"UDP has no handshake or built-in retry; the app decides.",Color("#aaf5df"),0.16,true)
	_add_3d_sign(parent,Vector3(0,1.1,5.0),"TCP checks delivery; UDP sends with less setup.",Color("#ffffff"),0.18,true)
	_add_3d_sign(parent,Vector3(0,5.85,-7.35),"RELIABLE DELIVERY  /  RDT IDEAS",Color("#e3c3ff"),0.26,true)
	_add_3d_sign(parent,Vector3(0,5.25,-7.35),"Number data, check it, ACK received data, timeout and resend missing data.",Color("#ffffff"),0.16,true)
	_add_3d_sign(parent,Vector3(0,4.68,-7.35),"Go-Back-N resends a gap and later data; Selective Repeat resends only gaps.",Color("#ffffff"),0.15,true)
	_add_3d_sign(parent,Vector3(0,4.12,-7.35),"TCP uses its own retransmission rules; SACK can report received ranges.",Color("#ffffff"),0.15,true)
	_add_3d_sign(parent,Vector3(0,3.55,-7.35),"Receiver window = flow control. Congestion window = protect the network.",Color("#ffffff"),0.15,true)
	_add_3d_sign(parent,Vector3(0,2.98,-7.35),"UDP sends separate datagrams; apps add ordering or retries when needed.",Color("#aaf5df"),0.15,true)
	_add_3d_sign(parent,Vector3(0,2.42,-7.35),"No ACK? A timer expires, then TCP resends the missing bytes.",Color("#ffd18b"),0.15,true)
	_add_3d_sign(parent,Vector3(0,1.86,-7.35),"Ports tell the receiving device which app should get the data.",Color("#ffffff"),0.15,true)
	var handshake_y := [3.8,4.35,4.9]
	var handshake_colors := [Color("#72e9d4"),Color("#85bfff"),Color("#d6a4ff")]
	for step in 3:
		var start_x := -5.4 if step != 1 else 5.4
		var finish_x := 5.4 if step != 1 else -5.4
		var rail := _world_cylinder(parent,"HandshakeMessageRail",Vector3(0,handshake_y[step],3.1),0.045,0.045,11.0,Color("#506371"),8)
		rail.rotation.z = PI*0.5
		_add_gallery_packet(parent,Vector3(start_x,handshake_y[step],3.1),Vector3(finish_x,handshake_y[step],3.1),0.2,0.08,handshake_colors[step],["SYN","SYN-ACK","ACK"][step])
		gallery_packet_lights[gallery_packet_lights.size()-1]["handshake_order"] = step
	for packet_index in range(3):
		_add_gallery_packet(parent,Vector3(-5.4,2.7,0.45),Vector3(5.4,2.7,0.45),0.42,float(packet_index)/3.0,Color("#dcadff"),"TCP pipelined data")
		_add_gallery_packet(parent,Vector3(5.4,2.15,0.45),Vector3(-5.4,2.15,0.45),0.52,float(packet_index)/3.0,Color("#8fdbff"),"TCP ACK")
		_add_gallery_packet(parent,Vector3(-5.4,2.7,-3.3),Vector3(5.4,2.7,-3.3),0.7,float(packet_index)/3.0,Color("#9cf2c7"),"UDP datagram")

func _add_gallery_packet(parent: Node3D, start: Vector3, finish: Vector3, speed: float, phase: float, tint: Color, packet_name: String) -> void:
	var node := _world_sphere(parent,packet_name, start,0.20,tint,true)
	node.name = packet_name.replace(" ","")
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gallery_packet_lights.append({"node":node,"start":start,"finish":finish,"speed":speed,"phase":phase})

func _build_application_layer(parent: Node3D) -> void:
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"dual-monitor-setup.glb","ApplicationWorkstation",Vector3(-4,0.82,1.5),Vector3.ZERO,Vector3.ONE*0.75)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"desktop-workstation.glb","ServiceWorkstation",Vector3(4,0.78,1.2),Vector3.ZERO,Vector3.ONE*0.72)
	_spawn_kit_model(parent,ENVIRONMENT_MODELS+"rack-server.glb","ApplicationServer",Vector3(0,0.78,-3),Vector3(0,180,0),Vector3.ONE*0.65)
	for service_index in 3:
		var color: Color = [Color("#64d8cc"),Color("#7ebaff"),Color("#ffb278")][service_index]
		_world_sphere(parent,"ApplicationServiceLED",Vector3(-0.6+float(service_index)*0.6,2.15,-1.2),0.13,color,true)

func _build_left_applications_district() -> void:
	# A walkable applications campus: users, services, DNS, and a CDN/media path.
	var district := Node3D.new()
	district.name = "LeftApplicationsAndContentDistrict"
	district.position = Vector3(-94,0,-62)
	add_child(district)
	_build_learning_gateway(district,"APPLICATIONS & CONTENT","TYPE A NAME. DNS FINDS THE SERVER.",Color("#54d9bf"),26.0,"res://assets/textures/apps_journey_panel.png")
	var apron := _world_box(district,"ApplicationCampusApron",Vector3(0,0.04,0),Vector3(68,0.08,48),Color("#aebbb5"))
	apron.material_override = _paver_material(Color("#adbdb7"),0.55)
	_add_3d_sign(district,Vector3(0,10.6,22.7),"APPLICATIONS  /  SERVICES  /  CONTENT",Color("#9ef4dc"),0.40,true)
	_add_3d_sign(district,Vector3(0,9.4,22.7),"Follow a request from a person to the service that answers it.",Color("#eff8f2"),0.20,true)
	# Client-server and peer-to-peer workstations feed a common service spine.
	for side in [-1.0,1.0]:
		_spawn_kit_model(district,ENVIRONMENT_MODELS+"desktop-workstation.glb","ApplicationClient",Vector3(side*25,0.75,12),Vector3(0,side*10,0),Vector3.ONE*0.82)
		var line := _world_cylinder(district,"ClientRequestLink",Vector3(side*17.5,0.72,9),0.05,0.05,15,Color("#65d9c8"),8)
		line.rotation.z = PI/2.0
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"server-rack.glb","WebAndMailServiceRacks",Vector3(-7,0.78,-7),Vector3(0,180,0),Vector3.ONE*1.05)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"rack-server.glb","DNSResolverRack",Vector3(0,0.78,-7),Vector3(0,180,0),Vector3.ONE*1.15)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"server-rack.glb","CDNCacheRack",Vector3(7,0.78,-7),Vector3(0,180,0),Vector3.ONE*1.05)
	_add_3d_sign(district,Vector3(0,5.15,2.5),"CLIENT / SERVER  ·  SOCKETS / PORTS",Color("#87f1dc"),0.20,true)
	_add_3d_sign(district,Vector3(0,4.55,2.5),"A socket joins an app process to a network endpoint.",Color("#ffffff"),0.14,true)
	# DNS lookup is a visible root → TLD → authoritative chain.
	var dns_x := [-15.0,0.0,15.0]
	var dns_titles := ["ROOT", ".COM  TLD", "AUTHORITATIVE"]
	var dns_colors := [Color("#8dcaff"),Color("#b99aff"),Color("#75edc3")]
	for i in 3:
		var column := _world_box(district,"DNSHierarchyNode",Vector3(dns_x[i],1.1,-17),Vector3(5.0,2.2,2.2),Color("#26394a"),true)
		column.material_override = _cyber_steel_material(Color("#d5e4e7"),dns_colors[i])
		_world_sphere(district,"DNSTopGlow",Vector3(dns_x[i],2.45,-17),0.19,dns_colors[i],true)
		_add_3d_sign(district,Vector3(dns_x[i],4.0,-15.7),dns_titles[i],dns_colors[i],0.16,true)
		if i < 2:
			var query := _world_cylinder(district,"DNSQueryPath",Vector3((dns_x[i]+dns_x[i+1])*0.5,2.1,-17),0.065,0.065,15,dns_colors[i],8)
			query.rotation.z = PI/2.0
		_add_3d_sign(district,Vector3(0,3.18,-20.0),"DNS: name → address  ·  cache answers save repeat trips",Color("#e7eff4"),0.13,true)
	# Two media paths contrast origin delivery with nearby CDN cache delivery.
	var origin := _world_box(district,"MediaOrigin",Vector3(-21,1.05,-2),Vector3(4.2,2.1,3.0),Color("#2e4051"),true)
	origin.material_override = _cyber_steel_material(Color("#d1dce4"),Color("#ffac73"))
	var edge := _world_box(district,"EdgeCDNCache",Vector3(21,1.05,-2),Vector3(4.2,2.1,3.0),Color("#2e4051"),true)
	edge.material_override = _cyber_steel_material(Color("#d1dce4"),Color("#65d9c8"))
	_add_3d_sign(district,Vector3(-21,2.7,-0.4),"ORIGIN",Color("#ffb37b"),0.14,true)
	_add_3d_sign(district,Vector3(21,2.7,-0.4),"EDGE CACHE",Color("#8cf1db"),0.14,true)
	var media_path := _world_cylinder(district,"CachedMediaRoute",Vector3(0,1.35,-2),0.06,0.06,42,Color("#57dbc5"),8)
	media_path.rotation.z = PI/2.0
	for packet_i in 4:
		_add_gallery_packet(district,Vector3(-20,1.75,-2),Vector3(20,1.75,-2),0.3,float(packet_i)/4.0,Color("#9affd7"),"CDN media chunk")
	_add_3d_sign(district,Vector3(0,5.1,-5.1),"HTTP  ·  SMTP / IMAP  ·  CDN / DASH",Color("#f1d093"),0.18,true)
	_add_3d_sign(district,Vector3(0,4.52,-5.1),"HTTP/3 uses QUIC over UDP; adaptive video picks a bitrate.",Color("#ffffff"),0.13,true)
	# Clearly marked P2P loop: each peer can request and serve pieces.
	for peer_i in 3:
		var angle := TAU*float(peer_i)/3.0
		var peer_pos := Vector3(cos(angle)*11,0.8,10+sin(angle)*5)
		_spawn_kit_model(district,ENVIRONMENT_MODELS+"desktop-workstation.glb","PeerNode",peer_pos,Vector3(0,180-angle*180.0/PI,0),Vector3.ONE*0.62)
		_world_sphere(district,"PeerStatus",peer_pos+Vector3(0,1.3,0),0.13,Color("#d5b5ff"),true)
	_add_3d_sign(district,Vector3(0,3.7,17.2),"PEER TO PEER  ·  PEERS CAN BOTH ASK AND SHARE",Color("#d8b7ff"),0.15,true)

func _build_right_routing_wireless_district() -> void:
	# Routing campus contrasts local forwarding, route computation, and wireless access.
	var district := Node3D.new()
	district.name = "RightRoutingAndWirelessDistrict"
	district.position = Vector3(94,0,-62)
	add_child(district)
	_build_learning_gateway(district,"ROUTERS & WIRELESS","FOLLOW A PACKET AS ROUTERS PICK ITS ROAD.",Color("#73bdff"),26.0,"res://assets/textures/routing_journey_panel.png")
	var apron := _world_box(district,"RoutingCampusApron",Vector3(0,0.04,0),Vector3(68,0.08,48),Color("#aebbb5"))
	apron.material_override = _paver_material(Color("#adbdb7"),0.55)
	_add_3d_sign(district,Vector3(0,10.6,22.7),"ROUTING  /  INTERNET  /  WIRELESS",Color("#9bd0ff"),0.40,true)
	_add_3d_sign(district,Vector3(0,9.4,22.7),"Routers join networks; access points and cells join devices.",Color("#eff8f2"),0.20,true)
	# Four-router network demonstrates a choice of paths and a bottleneck.
	var router_positions := [Vector3(-21,0.9,9),Vector3(-7,0.9,-5),Vector3(7,0.9,-5),Vector3(21,0.9,9)]
	var router_names := ["HOME", "ISP EDGE", "IXP CORE", "DATA CENTER"]
	var router_tints := [Color("#75d8c7"),Color("#80b8ff"),Color("#c89aff"),Color("#ffb67d")]
	for i in router_positions.size():
		_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","RouterPathNode",router_positions[i],Vector3(0,180,0),Vector3.ONE*1.75)
		_world_box(district,"RouterPlinth",router_positions[i]+Vector3(0,-0.42,0),Vector3(5.4,0.42,3.6),Color("#293a49"),true)
		_add_3d_sign(district,router_positions[i]+Vector3(0,2.3,2.1),router_names[i],router_tints[i],0.14,true)
	for i in 3:
		var a: Vector3 = router_positions[i]
		var b: Vector3 = router_positions[i+1]
		var mid := (a+b)*0.5
		var span := a.distance_to(b)
		var route := _world_cylinder(district,"InterRouterLink",mid+Vector3(0,0.05,0),0.07,0.07,span,router_tints[i],8)
		route.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
		_add_gallery_packet(district,a+Vector3(0,0.8,0),b+Vector3(0,0.8,0),0.24,float(i)*0.23,router_tints[i],"Forwarded IP packet")
	_add_3d_sign(district,Vector3(0,4.35,6.7),"FORWARDING: local table picks an output port",Color("#9fcaff"),0.15,true)
	_add_3d_sign(district,Vector3(0,3.82,6.7),"ROUTING: protocols build paths across the network",Color("#ffffff"),0.14,true)
	_add_3d_sign(district,Vector3(0,3.25,6.7),"IPv4 / IPv6  ·  CIDR / longest prefix  ·  NAT / ICMP / MTU",Color("#d8e5f0"),0.13,true)
	# Route-control models sit above the forwarding floor.
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"dual-monitor-setup.glb","SDNController",Vector3(-15,0.72,-18),Vector3.ZERO,Vector3.ONE*0.42)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","SoftwareDefinedSwitch",Vector3(0,0.85,-18),Vector3(0,180,0),Vector3.ONE*0.56)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","SoftwareDefinedSwitch",Vector3(15,0.85,-18),Vector3(0,180,0),Vector3.ONE*0.56)
	var controller_link := _world_cylinder(district,"SDNControlLink",Vector3(-7.5,2.15,-18),0.045,0.045,15,Color("#e3aaff"),8)
	controller_link.rotation.z = PI/2.0
	var switch_link := _world_cylinder(district,"SDNDataLink",Vector3(7.5,1.55,-18),0.045,0.045,15,Color("#71c6ff"),8)
	switch_link.rotation.z = PI/2.0
	_add_3d_sign(district,Vector3(0,4.0,-14.9),"OSPF / LINK STATE  ·  BGP / BETWEEN NETWORKS",Color("#e1c1ff"),0.15,true)
	_add_3d_sign(district,Vector3(0,3.43,-14.9),"SDN separates a controller's decisions from packet forwarding.",Color("#ffffff"),0.13,true)
	# Wireless: two APs, a cell tower, and an explicit handoff corridor.
	for ap_i in 2:
		var ax := -19.0+float(ap_i)*15.0
		_world_cylinder(district,"WiFiAccessPoint",Vector3(ax,4.2,16),0.18,0.28,0.55,Color("#e6ca8f"),12)
		_world_sphere(district,"WiFiCoverageBeacon",Vector3(ax,5.0,16),0.22,Color("#87ddff"),true)
		for ring in range(1,4):
			var arc := TorusMesh.new()
			arc.inner_radius = 0.018
			arc.outer_radius = 0.035
			arc.rings = 8
			arc.ring_segments = 32
			var arc_node := MeshInstance3D.new()
			arc_node.name = "WiFiSignalRing"
			arc_node.mesh = arc
			arc_node.position = Vector3(ax,5.0+float(ring)*0.28,16)
			arc_node.scale = Vector3.ONE*(0.45+float(ring)*0.28)
			arc_node.material_override = _world_material(Color("#79ddff"),0.32,Color("#79ddff"))
			district.add_child(arc_node)
	_world_cylinder(district,"5GCellTower",Vector3(22,5.0,16),0.18,0.26,10.0,Color("#bbc8d0"),10)
	for level in range(3):
		_world_box(district,"CellAntenna",Vector3(22,7.9-float(level)*1.5,16.22),Vector3(0.3,1.1,0.12),Color("#68d7ca"),false,true)
	for coverage in [{"x":-11.0,"radius":13.0,"color":Color("#54cce8")},{"x":22.0,"radius":11.0,"color":Color("#d393ff")}]:
		var cell_ring_mesh := TorusMesh.new()
		cell_ring_mesh.inner_radius = float(coverage.radius)-0.09
		cell_ring_mesh.outer_radius = float(coverage.radius)+0.09
		cell_ring_mesh.ring_segments = 8
		cell_ring_mesh.rings = 48
		var cell_ring := MeshInstance3D.new()
		cell_ring.name = "CellCoverageMarker"
		cell_ring.mesh = cell_ring_mesh
		cell_ring.position = Vector3(float(coverage.x),0.13,16)
		cell_ring.rotation.x = PI*0.5
		cell_ring.material_override = _world_material(coverage.color,0.3,coverage.color)
		district.add_child(cell_ring)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"desktop-workstation.glb","RoamingClient",Vector3(3,0.72,18),Vector3(0,90,0),Vector3.ONE*0.33)
	_add_3d_sign(district,Vector3(-5,3.35,19.7),"WI-FI 6  /  CSMA-CA",Color("#8fddff"),0.14,true)
	_add_3d_sign(district,Vector3(22,3.35,19.7),"5G  /  CELL HANDOFF",Color("#d5a3ff"),0.14,true)
	_add_3d_sign(district,Vector3(0,2.72,19.7),"Shared radio airtime; moving devices switch access points or cells.",Color("#ffffff"),0.13,true)

func _build_rear_core_security_district() -> void:
	# Far side of the map turns invisible network behavior into a physical lab.
	var district := Node3D.new()
	district.name = "RearCoreLinkAndSecurityDistrict"
	district.position = Vector3(0,0,-184)
	add_child(district)
	_build_learning_gateway(district,"PACKETS, LAN & SECURITY","FOLLOW THE GLOW. SEE HOW EACH STOP WORKS.",Color("#ffca83"),48.0,"res://assets/textures/core_security_panel.png")
	var apron := _world_box(district,"CoreCampusApron",Vector3(0,0.04,0),Vector3(116,0.08,44),Color("#aebbb5"))
	apron.material_override = _paver_material(Color("#adbdb7"),0.55)
	_add_3d_sign(district,Vector3(0,10.2,20.7),"NETWORK CORE  /  LAN  /  SECURITY",Color("#ffcf91"),0.40,true)
	_add_3d_sign(district,Vector3(0,9.0,20.7),"Stand beside the devices that move, protect, and deliver packets.",Color("#eff8f2"),0.20,true)
	# Three physical core behaviors: packet queues, alternate paths, and a circuit.
	_add_3d_sign(district,Vector3(-38,5.2,12.2),"PACKET SWITCHING",Color("#80c4ff"),0.19,true)
	_add_3d_sign(district,Vector3(-38,4.55,12.2),"Many flows share links; each packet can wait in a queue.",Color("#ffffff"),0.13,true)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","PacketSwitchA",Vector3(-49,0.8,2),Vector3(0,180,0),Vector3.ONE*1.75)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","PacketSwitchB",Vector3(-38,0.8,-2),Vector3(0,180,0),Vector3.ONE*1.75)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","PacketSwitchC",Vector3(-27,0.8,2),Vector3(0,180,0),Vector3.ONE*1.75)
	for i in 3:
		var queue := _world_box(district,"PacketQueue",Vector3(-38+float(i-1)*1.0,0.62,5.3),Vector3(0.76,0.58,0.58),Color("#36556a"),true)
		queue.material_override = _cyber_steel_material(Color("#d4e1e7"),Color("#63c9ee"))
		_world_box(district,"PacketQueueLED",Vector3(-38+float(i-1)*1.0,0.95,5.61),Vector3(0.32,0.10,0.08),Color("#8be6ff"),false,true)
	for i in 2:
		_add_gallery_packet(district,Vector3(-49,1.7,2),Vector3(-27,1.7,2),0.32,float(i)*0.45,Color("#72c9ff"),"Core packet")
	var circuit := _world_cylinder(district,"CircuitReservedPath",Vector3(-38,0.14,-8),0.10,0.10,28,Color("#e5b46c"),48)
	circuit.rotation.x = PI*0.5
	_add_3d_sign(district,Vector3(-38,3.65,-10.4),"CIRCUIT SWITCHING RESERVES A PATH",Color("#f0c77f"),0.15,true)
	_add_3d_sign(district,Vector3(-38,3.1,-10.4),"Delay = processing + queue + transmission + propagation",Color("#fff0d2"),0.125,true)
	_add_3d_sign(district,Vector3(-38,2.58,-10.4),"Transmit L bits at R bit/s: L/R  ·  Propagate distance d at speed s: d/s",Color("#fff0d2"),0.115,true)
	_add_3d_sign(district,Vector3(-38,2.08,-10.4),"Throughput is limited by the slowest link; heavy load builds queues.",Color("#fff0d2"),0.115,true)
	# Ethernet/LAN lab with frame path, MAC table, and collision avoidance.
	_add_3d_sign(district,Vector3(0,5.2,12.2),"LAN  /  ETHERNET  /  WI-FI",Color("#82e4c7"),0.19,true)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"network-switch.glb","EthernetMACLearningSwitch",Vector3(0,0.9,1.3),Vector3(0,180,0),Vector3.ONE*1.75)
	for host_i in 4:
		var host_x := -14.0+float(host_i)*9.3
		_spawn_kit_model(district,ENVIRONMENT_MODELS+"desktop-workstation.glb","LANHost",Vector3(host_x,0.72,8.2),Vector3(0,180,0),Vector3.ONE*0.31)
		var drop := _world_cylinder(district,"LANEthernetDrop",Vector3(host_x*0.5,0.50,4.7),0.035,0.035,absf(host_x),Color("#66ddc4"),8)
		drop.rotation.z = PI*0.5
	for slot in 4:
		_world_box(district,"MACTableEntry",Vector3(-1.05+float(slot)*0.7,1.92,2.78),Vector3(0.52,0.26,0.08),Color("#79cbb4"),false,true)
	_add_3d_sign(district,Vector3(0,3.75,4.8),"MAC TABLE LEARNS WHICH PORT HAS EACH DEVICE",Color("#d3f5e9"),0.14,true)
	_add_3d_sign(district,Vector3(0,3.18,4.8),"ARP / IPv6 ND  ·  VLAN TAGS  ·  STP PREVENTS LOOPS",Color("#ffffff"),0.125,true)
	_add_3d_sign(district,Vector3(0,2.62,4.8),"CRC spots damaged frames; Wi-Fi uses CSMA/CA to share airtime.",Color("#ffffff"),0.12,true)
	_add_3d_sign(district,Vector3(0,3.68,-14.6),"ENCAPSULATION  /  DATA GETS A WRAPPER AT EACH LAYER",Color("#89e4cb"),0.14,true)
	_add_3d_sign(district,Vector3(0,3.12,-14.6),"App data  →  TCP/UDP segment  →  IP packet  →  link frame  →  bits",Color("#ffffff"),0.125,true)
	# Protected session demonstrates trust, keys, encryption, and integrity checks.
	_add_3d_sign(district,Vector3(38,5.2,12.2),"SECURE SESSION  /  TLS",Color("#d3adff"),0.19,true)
	_spawn_kit_model(district,ENVIRONMENT_MODELS+"desktop-workstation.glb","SecureClient",Vector3(26,0.72,2),Vector3(0,-12,0),Vector3.ONE*0.42)
	var secure_server := _spawn_kit_model(district,CC0_SERVER_RACK,"SecureServerRack",Vector3(50,0.08,2),Vector3(0,180,0),Vector3.ONE*1.05)
	_disable_model_shadows(secure_server)
	var secure_tunnel := _world_cylinder(district,"EncryptedTunnel",Vector3(38,1.2,2),0.18,0.18,24,Color("#aa83e7"),12)
	secure_tunnel.rotation.z = PI*0.5
	for segment in 3:
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.24
		ring_mesh.outer_radius = 0.31
		ring_mesh.ring_segments = 10
		ring_mesh.rings = 24
		var ring := MeshInstance3D.new()
		ring.name = "EncryptedTunnelGate"
		ring.mesh = ring_mesh
		ring.position = Vector3(31+float(segment)*7,1.35,2)
		ring.rotation.y = PI*0.5
		ring.material_override = _world_material(Color("#d4b7ff"),0.3,Color("#aa83e7"))
		district.add_child(ring)
	_add_3d_sign(district,Vector3(38,3.95,4.0),"CERTIFICATE  →  KEY EXCHANGE  →  ENCRYPTED DATA",Color("#decaff"),0.13,true)
	_add_3d_sign(district,Vector3(38,3.38,4.0),"Encryption hides content; hashes / MACs check integrity.",Color("#ffffff"),0.13,true)
	_add_3d_sign(district,Vector3(38,2.82,4.0),"Signatures prove who signed; firewalls filter traffic; IPsec protects IP.",Color("#ffffff"),0.115,true)
	# Multimedia delivery path makes packet jitter and buffering visible.
	var stream_source := _world_box(district,"VoiceAndVideoSource",Vector3(38,0.95,-9),Vector3(4,1.9,2.5),Color("#283a48"),true)
	stream_source.material_override = _cyber_steel_material(Color("#d3e0e6"),Color("#f29d79"))
	var jitter_buffer := _world_box(district,"JitterBuffer",Vector3(50,0.95,-9),Vector3(4,1.9,2.5),Color("#283a48"),true)
	jitter_buffer.material_override = _cyber_steel_material(Color("#d3e0e6"),Color("#85dbbe"))
	var stream_link := _world_cylinder(district,"MediaStreamTrack",Vector3(44,1.45,-9),0.07,0.07,12,Color("#85dbbe"),8)
	stream_link.rotation.z = PI*0.5
	for frame_i in 4:
		_add_gallery_packet(district,Vector3(40,1.8,-9),Vector3(48,1.8,-9),0.26,float(frame_i)*0.18,Color("#95ebc9"),"Media frame")
	_add_3d_sign(district,Vector3(44,3.7,-6.5),"REAL TIME MEDIA  /  JITTER BUFFER",Color("#a5f1d1"),0.14,true)
	_add_3d_sign(district,Vector3(44,3.15,-6.5),"Buffer smooths arrival variation; too much buffering adds delay.",Color("#ffffff"),0.12,true)
	_build_network_assets_showcase(district)
	# An illuminated route ties the new rear campus back to the five-layer walk.
	var access := _world_box(self,"RearCampusConnector",Vector3(0,0.035,-151),Vector3(18,0.06,14),Color("#b8c3bd"))
	access.material_override = _paver_material(Color("#bcc7bf"),0.5)
	for side in [-1.0,1.0]:
		var avenue := _world_box(self,"DistrictBoulevard",Vector3(side*48,0.035,-62),Vector3(58,0.06,8),Color("#b8c3bd"))
		avenue.material_override = _paver_material(Color("#bcc7bf"),0.5)
		for edge in [-1.0,1.0]:
			var lane := _world_box(self,"BoulevardEdgeLight",Vector3(side*48+edge*27,0.075,-62),Vector3(0.10,0.025,7.7),Color("#80d9c9"),false,true)
			lane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_network_assets_showcase(district: Node3D) -> void:
	# A compact, walk-up data-centre suite sits at the back of the new network campus.
	var server_room := _spawn_kit_model(district,TEVY_SERVER_ROOM,"ImportedServerRoom",Vector3(-52.8,0.02,-15.2),Vector3.ZERO,Vector3.ONE)
	_disable_model_shadows(server_room)
	var server_sign := _world_box(district,"ServerRoomSignPanel",Vector3(-52.8,3.83,-12.78),Vector3(7.4,1.0,0.16),Color("#172b39"))
	server_sign.material_override = _cyber_steel_material(Color("#92aab4"),Color("#55cdd5"))
	_add_static_sign_text(district,Vector3(-52.8,4.05,-12.68),"LIVE SERVER ROOM  /  42U RACKS",Color("#a9e7ff"),0.15)
	_add_static_sign_text(district,Vector3(-52.8,3.62,-12.68),"Cooling, status LEDs, cable trays and raised-floor routing",Color("#e3edf2"),0.105)

	# Color-coded physical trunks connect the equipment bay back to the packet switch.
	var backbone_tray := _world_box(district,"BackboneCableTray",Vector3(-50.4,2.38,-5.35),Vector3(0.78,0.10,15.2),Color("#253542"))
	backbone_tray.material_override = _cyber_steel_material(Color("#5d7180"),Color("#54aab5"))
	var wire_colors: Array[Color] = [Color("#36b7da"),Color("#ec9a50"),Color("#61d5b0"),Color("#8395ed"),Color("#d0c477")]
	for wire_index in wire_colors.size():
		var wire_x := -50.72 + float(wire_index) * 0.15
		var wire := _world_cylinder(district,"BackboneCable_%02d" % wire_index,Vector3(wire_x,2.52,-5.35),0.045,0.045,14.9,wire_colors[wire_index],8)
		wire.rotation.x = PI * 0.5
		wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for support_z in [-11.5,-5.5,0.5]:
		var support := _world_box(district,"BackboneTraySupport",Vector3(-50.4,1.33,support_z),Vector3(0.13,2.1,0.15),Color("#344b58"))
		support.material_override = _cyber_steel_material(Color("#8ba0a7"),Color("#46b7c4"))

	# Keep Poly Haven's small modular cable kit as one clearly framed, walk-up exhibit.
	var cable_display := _world_box(district,"CableKitDisplayPanel",Vector3(-44.35,1.68,-14.4),Vector3(4.5,3.15,0.18),Color("#172b39"))
	cable_display.material_override = _cyber_steel_material(Color("#6e8490"),Color("#54d8d0"))
	var cable_model := _spawn_kit_model(district,POLYHAVEN_CABLE_KIT,"ModularCableKit",Vector3(-44.35,0.30,-14.12),Vector3(0,180,0),Vector3.ONE*1.22)
	_disable_model_shadows(cable_model)
	for edge in [-1.0,1.0]:
		var frame := _world_box(district,"CableDisplayFrame",Vector3(-44.35+edge*2.27,1.68,-14.18),Vector3(0.08,3.25,0.12),Color("#52d9d0"),false,true)
		frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_static_sign_text(district,Vector3(-44.35,3.04,-13.96),"PATCH CORDS  /  BENDS  /  JUNCTIONS",Color("#8ef0dc"),0.14)
	_add_static_sign_text(district,Vector3(-44.35,2.66,-13.96),"A cable carries the link signal between two network ports.",Color("#e4eff2"),0.08)

	# The globe and projector explain how packets cross networks at world scale.
	var planetarium_header := _world_box(district,"InternetPlanetariumHeader",Vector3(18.1,4.65,-10.5),Vector3(12.5,1.62,0.22),Color("#172b39"))
	planetarium_header.material_override = _cyber_steel_material(Color("#97aab2"),Color("#42c4cf"))
	_add_static_sign_text(district,Vector3(18.1,5.12,-10.31),"INTERNET PLANETARIUM  /  DATAGRAM ROUTES",Color("#a9e7ff"),0.19)
	_add_static_sign_text(district,Vector3(18.1,4.60,-10.31),"Routers forward IP packets hop by hop; DNS maps names to addresses.",Color("#e4eff2"),0.105)
	_add_static_sign_text(district,Vector3(18.1,4.18,-10.31),"UDP sends independent datagrams; replies travel back as separate packets.",Color("#e4eff2"),0.10)

	var projector_pad := _world_box(district,"HologramProjectorPlinth",Vector3(14.0,0.18,-14.5),Vector3(3.2,0.36,3.0),Color("#253645"))
	projector_pad.material_override = _cyber_steel_material(Color("#8ba0aa"),Color("#49cdd9"))
	var projector := _spawn_kit_model(district,CC0_HOLOGRAM_PROJECTOR,"NetworkHologramProjector",Vector3(14.0,0.38,-14.5),Vector3(0,180,0),Vector3.ONE)
	_disable_model_shadows(projector)
	var holo_globe := MeshInstance3D.new()
	holo_globe.name = "ProjectedNetworkGlobe"
	var holo_sphere := SphereMesh.new()
	holo_sphere.radius = 0.68
	holo_sphere.height = 1.36
	holo_sphere.radial_segments = 24
	holo_sphere.rings = 14
	holo_globe.mesh = holo_sphere
	holo_globe.position = Vector3(14.0,2.25,-14.5)
	var holo_material := _world_material(Color(0.18,0.74,0.88,0.20),0.24,Color("#20bfe8"))
	holo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	holo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	holo_material.emission_energy_multiplier = 0.62
	holo_globe.material_override = holo_material
	holo_globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	district.add_child(holo_globe)
	var holo_ring_mesh := TorusMesh.new()
	holo_ring_mesh.inner_radius = 0.75
	holo_ring_mesh.outer_radius = 0.79
	holo_ring_mesh.ring_segments = 8
	holo_ring_mesh.rings = 36
	var holo_ring := MeshInstance3D.new()
	holo_ring.name = "ProjectedNetworkOrbit"
	holo_ring.mesh = holo_ring_mesh
	holo_ring.position = holo_globe.position
	holo_ring.rotation_degrees = Vector3(35,0,18)
	holo_ring.material_override = _glow_mat(Color("#68e4f4"),0.72)
	holo_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	district.add_child(holo_ring)
	var globe_pad := _world_cylinder(district,"GlobalRoutingGlobePad",Vector3(22.0,0.12,-14.5),0.92,1.02,0.24,Color("#263a47"),32)
	globe_pad.material_override = _cyber_steel_material(Color("#94aab3"),Color("#66d2c6"))
	var globe := _spawn_kit_model(district,CC0_NETWORK_GLOBE,"GlobalNetworkGlobe",Vector3(22.0,0.24,-14.5),Vector3(0,0,0),Vector3.ONE*0.92)
	_disable_model_shadows(globe)
	for orbit_index in 2:
		var orbit_mesh := TorusMesh.new()
		orbit_mesh.inner_radius = 0.67 if orbit_index == 0 else 0.79
		orbit_mesh.outer_radius = 0.70 if orbit_index == 0 else 0.82
		orbit_mesh.ring_segments = 8
		orbit_mesh.rings = 36
		var orbit := MeshInstance3D.new()
		orbit.name = "GlobalRoutingOrbit_%d" % orbit_index
		orbit.mesh = orbit_mesh
		orbit.position = Vector3(22.0,1.35,-14.5)
		orbit.rotation_degrees = Vector3(orbit_index * 52.0,orbit_index * 67.0,orbit_index * 19.0)
		orbit.material_override = _glow_mat(Color("#65dcca") if orbit_index == 0 else Color("#65caff"),0.48)
		orbit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		district.add_child(orbit)
	for packet_index in 3:
		_add_gallery_packet(district,Vector3(13.3,2.05,-13.2),Vector3(14.75,2.55,-13.2),0.16,float(packet_index)/3.0,[Color("#63dcff"),Color("#8de8c4"),Color("#f2bb73")][packet_index],"UDP datagram")

func _disable_model_shadows(model_root: Node) -> void:
	if model_root is GeometryInstance3D:
		(model_root as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for node in model_root.find_children("*","GeometryInstance3D",true,false):
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _add_static_sign_text(parent: Node3D, pos: Vector3, text: String, tint: Color, size: float) -> void:
	# These labels are printed onto a fixed board face, so they keep one stable reading angle and are occluded by scene geometry.
	var label := Label3D.new()
	label.text = text
	label.position = pos
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.no_depth_test = false
	label.pixel_size = 0.044
	label.font_size = 44
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.modulate = tint.lightened(0.12)
	label.shaded = false
	label.outline_size = 8
	label.outline_modulate = Color("#07121b")
	label.scale = Vector3.ONE * size
	parent.add_child(label)

func _build_learning_gateway(parent: Node3D, title: String, subtitle: String, tint: Color, half_width: float, story_texture: String) -> void:
	# Large physical gateways make each lesson campus easy to spot and enter.
	var gate_z := 20.6
	for side in [-1.0,1.0]:
		var pillar := _world_box(parent,"LearningGatePillar",Vector3(side*half_width,4.0,gate_z),Vector3(1.8,8.0,1.2),Color("#24374a"),true)
		pillar.material_override = _cyber_steel_material(Color("#d1e0e4"),tint)
		_world_box(parent,"LearningGateLight",Vector3(side*half_width,4.0,gate_z+0.64),Vector3(0.16,7.65,0.08),tint,false,true)
	var span := _world_box(parent,"LearningGateHeader",Vector3(0,8.05,gate_z),Vector3(half_width*2.0+1.8,0.72,1.2),Color("#172b3b"))
	span.material_override = _cyber_steel_material(Color("#d1e0e4"),tint)
	_add_3d_sign(parent,Vector3(0,8.14,gate_z+0.66),title,tint,0.34,true)
	_add_3d_sign(parent,Vector3(0,7.48,gate_z+0.66),subtitle,Color("#ffffff"),0.17,true)
	# Keep the entire illustrated story on one camera-facing texture. Separate
	# floating text labels can be occluded by the backing board at side angles.
	var board_x := -half_width+5.7
	for side in [-1.0,1.0]:
		var board_rail := _world_box(parent,"LearningStoryBoardRail",Vector3(board_x+side*5.55,2.82,gate_z-0.78),Vector3(0.34,5.3,0.42),Color("#24384a"),true)
		board_rail.material_override = _cyber_steel_material(Color("#b9ccd5"),tint)
	var top_rail := _world_box(parent,"LearningStoryBoardTopRail",Vector3(board_x,5.55,gate_z-0.78),Vector3(11.25,0.3,0.42),Color("#24384a"))
	top_rail.material_override = _cyber_steel_material(Color("#b9ccd5"),tint)
	var story_screen := _add_textured_screen(parent,"LearningStoryBoardFace",Vector3(board_x,2.82,gate_z-0.25),Vector2(10.55,4.92),_screen_material(story_texture,Color.WHITE,false),true)
	var story_material := story_screen.material_override as StandardMaterial3D
	story_material.emission_energy_multiplier = 0.62
	var campus_light := OmniLight3D.new()
	campus_light.name = "LearningCampusFillLight"
	campus_light.position = Vector3(0,10.5,3.0)
	campus_light.light_color = Color("#dceeff").lerp(tint,0.16)
	campus_light.light_energy = 2.4
	campus_light.omni_range = 58.0
	campus_light.shadow_enabled = false
	parent.add_child(campus_light)
	# Colored floor arrows guide visitors from this entrance into the models.
	for segment in range(1,5):
		var marker := _world_box(parent,"LearningPathMarker",Vector3(0,0.09,gate_z-float(segment)*2.1),Vector3(1.05,0.035,0.55),tint,false,true)
		marker.rotation.y = PI*0.25

func _nearest_field_note() -> int:
	if not is_instance_valid(player): return -1
	var player_ground := Vector2(player.global_position.x, player.global_position.z)
	var nearest := -1
	var nearest_distance := 2.6
	for index in FIELD_NOTE_SPOTS.size():
		var spot: Vector3 = FIELD_NOTE_SPOTS[index]
		var distance := player_ground.distance_to(Vector2(spot.x, spot.z))
		if distance < nearest_distance:
			nearest = index + 1
			nearest_distance = distance
	return nearest

func _build_perimeter_wall() -> void:
	# Circular skyline barrier around the full playable plaza. Keep it open at
	# the top so the city sky and distant towers remain visible.
	var wall_root := Node3D.new()
	wall_root.name = "TexturedPerimeterWall"
	wall_root.position = Vector3(0.0,0.0,-8.0)
	add_child(wall_root)
	var radius := 260.0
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

	var floor := _world_box(self, "PlazaFloor", Vector3(0, -0.08, -38), Vector3(300, 0.16, 400), Color.WHITE)
	floor.material_override = concrete
	var floor_col := StaticBody3D.new()
	floor_col.name = "PlazaFloorCollision"
	floor_col.position = Vector3(0, -0.08, -38)
	var col := BoxShape3D.new()
	col.size = Vector3(300, 0.16, 400)
	var cshape := CollisionShape3D.new()
	cshape.shape = col
	floor_col.add_child(cshape)
	add_child(floor_col)

	var joint := _world_material(Color("#131f35"), 0.72, Color("#08162b"))
	joint.emission_energy_multiplier = 0.48
	for i in range(-15, 16):
		var jx := float(i) * 10.0
		if jx == 0:
			continue
		_box("ExpansionJoint", Vector3(jx, 0.012, -38), Vector3(0.04, 0.024, 400), joint, false, false)
	for i in range(-25, 26):
		_box("ExpansionJointZ", Vector3(0, 0.012, -38 + float(i) * 8.0), Vector3(300, 0.024, 0.04), joint, false, false)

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

func _build_silicon_valley_district() -> void:
	# Extend the existing plaza north into a walkable tech-campus district.
	var road := _world_box(self,"SiliconValleyBoulevard",Vector3(0,0.018,-76),Vector3(18,0.035,76),Color("#4e585d"))
	var asphalt := _world_material(Color("#59636a"),0.88)
	asphalt.albedo_texture = load("res://assets/textures/cast_concrete_albedo.png") as Texture2D
	asphalt.roughness_texture = load("res://assets/textures/cast_concrete_roughness.png") as Texture2D
	asphalt.normal_texture = load("res://assets/textures/cast_concrete_normal.png") as Texture2D
	asphalt.normal_enabled = true
	asphalt.normal_scale = 0.10
	asphalt.uv1_triplanar = true
	asphalt.uv1_world_triplanar = true
	asphalt.uv1_scale = Vector3(0.20,0.20,0.20)
	road.material_override = asphalt
	for side in [-1.0,1.0]:
		_world_box(self,"BoulevardEdgeStripe",Vector3(side*8.35,0.043,-76),Vector3(0.12,0.025,74),Color("#d9dbca"))
	for mark in range(12):
		_world_box(self,"BoulevardCenterDash",Vector3(0,0.044,-41.0-float(mark)*6.0),Vector3(0.16,0.025,3.1),Color("#efe3b8"))
	var crossing := _world_box(self,"SiliconValleyCampusCrossing",Vector3(0,0.028,-67),Vector3(82,0.035,8),Color("#5c6669"))
	crossing.material_override = asphalt
	for stripe in range(13):
		_world_box(self,"CrosswalkStripe",Vector3(-30.0+float(stripe)*5.0,0.052,-67),Vector3(2.6,0.025,5.0),Color("#e5e7df"))
	var sidewalk_material := _paver_material(Color("#b9c3bd"),0.52)
	for side in [-1.0,1.0]:
		var sidewalk := _world_box(self,"CampusBoulevardSidewalk",Vector3(side*11.2,0.02,-76),Vector3(4.0,0.06,76),Color("#b4bebc"))
		sidewalk.material_override = sidewalk_material
		for tree in range(6):
			var tree_root := Node3D.new()
			tree_root.name = "SiliconValleyStreetTree"
			tree_root.position = Vector3(side*14.2,0.0,-47.0-float(tree)*10.0)
			add_child(tree_root)
			_world_cylinder(tree_root,"TreeTrunk",Vector3(0,2.4,0),0.16,0.22,4.8,Color("#74604b"),10)
			for crown_index in range(4):
				var crown := _world_sphere(tree_root,"TreeCanopy",Vector3(-0.55+float(crown_index%2)*1.1,4.75+float(crown_index/2)*0.7,0.0),0.92,Color("#648269"))
				crown.scale = Vector3(1.0,0.72,0.85)
			var lamp := _world_cylinder(tree_root,"CampusWalkwayLamp",Vector3(side*1.7,2.0,0),0.055,0.08,4.0,Color("#65757a"),8)
			_world_sphere(tree_root,"WarmLampHead",Vector3(side*1.7,4.08,0),0.13,Color("#f1d49c"),true)
			lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var entry := Node3D.new()
	entry.name = "SiliconValleyWelcomeMonument"
	entry.position = Vector3(-20,0,-48.0)
	add_child(entry)
	var sign_base := _world_box(entry,"MonumentBase",Vector3(0,0.72,0),Vector3(19,1.44,1.5),Color("#69777b"),true)
	sign_base.material_override = _paver_material(Color("#c0c7bd"),0.45)
	_world_box(entry,"MonumentGlassPanel",Vector3(0,3.4,0.05),Vector3(17,3.6,0.28),Color("#1b3745"))
	_world_box(entry,"MonumentTopTrim",Vector3(0,5.25,0.07),Vector3(17.5,0.12,0.36),Color("#56cbbd"),false,true)
	_add_3d_sign(entry,Vector3(0,3.75,0.25),"SILICON VALLEY",Color("#8ff7e4"),0.52)
	_add_3d_sign(entry,Vector3(0,2.55,0.25),"CALIFORNIA  /  USA",Color("#e2e8df"),0.22)
	var wayfinding := Node3D.new()
	wayfinding.name = "SiliconValleyWayfinding"
	wayfinding.position = Vector3(11.8,0.0,-46.0)
	add_child(wayfinding)
	_world_cylinder(wayfinding,"WayfindingPost",Vector3(0,1.8,0),0.075,0.10,3.6,Color("#596a6d"),8)
	_world_box(wayfinding,"WayfindingPanel",Vector3(0,2.7,0.05),Vector3(3.7,1.25,0.18),Color("#203743"))
	_world_box(wayfinding,"WayfindingPanelTrim",Vector3(0,3.34,0.06),Vector3(3.65,0.07,0.20),Color("#72d8c7"),false,true)
	_add_3d_sign(wayfinding,Vector3(0,2.88,0.16),"SILICON VALLEY  →",Color("#c6f3e7"),0.16)
	_add_3d_sign(wayfinding,Vector3(0,2.48,0.16),"TECH CAMPUS  /  NORTH",Color("#a9c5c4"),0.11)
	var campus_data := [
		{"side":-1.0,"name":"Pioneer Foundry","subtitle":"STARTUP INCUBATOR  /  PRODUCT LAB","accent":Color("#6ed8c9")},
		{"side":1.0,"name":"Northstar Compute","subtitle":"AI SYSTEMS  /  SEMICONDUCTOR LAB","accent":Color("#89bff1")}
	]
	for data in campus_data:
		var campus := Node3D.new()
		campus.name = str(data.name).replace(" ","")
		campus.position = Vector3(float(data.side)*31.0,0.0,-85.0)
		add_child(campus)
		var campus_walk := _world_box(campus,"CampusEntryWalk",Vector3(0,0.025,12.6),Vector3(21,0.05,6.0),Color("#b6c0bb"))
		campus_walk.material_override = sidewalk_material
		var plinth := _world_box(campus,"TechCampusFoundation",Vector3(0,0.34,0),Vector3(25,0.68,18.5),Color("#697984"),true)
		plinth.material_override = _paver_material(Color("#aebdc4"),0.42)
		var body := _world_box(campus,"ModernCampusBuilding",Vector3(0,4.15,-0.5),Vector3(23,7.0,16),Color("#8aa2ad"),true)
		body.material_override = _facade_material(Color("#a9c2cb"),0.16)
		var roof := _world_box(campus,"FlatCampusRoof",Vector3(0,7.72,-0.5),Vector3(23.5,0.3,16.5),Color("#5d6e77"))
		roof.material_override = _cyber_steel_material(Color("#aebdc4"),data.accent)
		_world_box(campus,"TintedGlassFront",Vector3(0,4.05,7.58),Vector3(20.8,5.8,0.12),Color("#466a78"))
		_world_box(campus,"LobbyGlassDoor",Vector3(0,1.65,7.69),Vector3(2.3,3.1,0.10),Color("#a7c1bc"))
		for floor_line in [2.35,5.15]:
			_world_box(campus,"FacadeFloorBand",Vector3(0,floor_line,7.72),Vector3(21.5,0.16,0.16),Color("#c6d1cb"))
		for column_x in [-9.7,-6.2,-2.7,2.7,6.2,9.7]:
			_world_box(campus,"GlassFacadeMullion",Vector3(column_x,4.05,7.75),Vector3(0.11,5.8,0.14),data.accent,false,true)
		for panel_x in [-8.0,-4.5,4.5,8.0]:
			for floor_y in [3.7,6.35]:
				_world_box(campus,"LitOfficeWindow",Vector3(panel_x,floor_y,7.67),Vector3(2.55,1.65,0.05),Color("#71949a"))
		_world_box(campus,"CampusSignPlate",Vector3(0,6.92,7.95),Vector3(12.5,0.72,0.12),Color("#203340"))
		_add_3d_sign(campus,Vector3(0,6.83,8.05),str(data.name),data.accent,0.27)
		_add_3d_sign(campus,Vector3(0,6.18,8.0),str(data.subtitle),Color("#e1e9e5"),0.115)
		# Low rooftop solar arrays help distinguish the campus from the central cyberpunk hub.
		for panel_x in [-7.0,-2.5,2.5,7.0]:
			var solar := _world_box(campus,"RooftopSolarPanel",Vector3(panel_x,7.96,-2.5),Vector3(3.3,0.10,4.0),Color("#304e61"))
			solar.rotation.x = -0.08
			_world_box(campus,"SolarCellGrid",Vector3(panel_x,8.02,-2.5),Vector3(0.035,0.02,3.8),Color("#92b7c6"))
		var entrance_glow := OmniLight3D.new()
		entrance_glow.name = "CampusEntranceLighting"
		entrance_glow.position = Vector3(0,3.0,9.0)
		entrance_glow.light_color = data.accent
		entrance_glow.light_energy = 1.8
		entrance_glow.omni_range = 9.0
		entrance_glow.shadow_enabled = false
		campus.add_child(entrance_glow)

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
	var display_textures := ["res://assets/textures/network_arrival_board.png","res://assets/textures/packet_journey_board.png","res://assets/textures/network_index_board.png"]
	var display_names := ["NEXT STOPS","PACKET JOURNEY","NETWORK ATLAS"]
	for display_index in 3:
		var x: float = [-5.4,0.0,5.4][display_index]
		var arrival_frame := _world_box(root,"Arrival Screen",Vector3(x,3.5,-4.15),Vector3(2.5,1.62,0.12),Color("#152a37"))
		arrival_frame.material_override = _cyber_steel_material(Color("#a8bfd4"),Color("#173d52"))
		var arrival_screen := _add_textured_screen(root,str(display_names[display_index]),Vector3(x,3.5,-2.78),Vector2(2.2,1.47),_screen_material(str(display_textures[display_index]),Color.WHITE,false),true)
		var arrival_material := arrival_screen.material_override as StandardMaterial3D
		arrival_material.emission_energy_multiplier = 0.62
	var station_bench := _world_box(root,"Station Bench",Vector3(0,0.82,0.0),Vector3(5.0,0.18,0.65),Color("#875c55"))
	station_bench.material_override = _facade_material(Color("#c3a99b"),0.24)
	var bench_legs := _world_box(root,"Bench Legs",Vector3(0,0.46,0.0),Vector3(4.5,0.65,0.16),Color("#49555b"))
	bench_legs.material_override = _cyber_steel_material(Color("#bac9d5"),Color("#193c50"))
	for x in [-8.5,8.5]:
		var sign_post := _world_cylinder(root,"Station Sign Post",Vector3(x,3.5,-3.0),0.11,0.15,7.0,Color("#cf9d66"))
		sign_post.material_override = _cyber_steel_material(Color("#f0d7ad"),Color("#62eaff"))
	_world_box(root,"Station Neon Name",Vector3(0,6.0,-4.12),Vector3(8.4,0.7,0.16),Color("#152638"))
	_add_3d_sign(root,Vector3(0,5.88,-4.24),"NIGHTLINE  /  PLATFORM 03",neon,0.46,true)

func _add_3d_sign(parent: Node3D, pos: Vector3, text: String, tint: Color, size: float, _face_positive_z: bool = false) -> void:
	var label := Label3D.new()
	label.text = text
	var facing_side := 1.0 if pos.z >= 0.0 else -1.0
	label.position = pos + Vector3(0.0,0.0,facing_side*0.34)
	# Keep every exhibit label facing the camera. Non-billboard Label3D text
	# becomes mirrored when the player walks behind its original facing plane.
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.044
	label.font_size = 44
	label.modulate = tint.lightened(0.18)
	label.shaded = false
	label.outline_size = 8
	label.outline_modulate = Color("#07121b")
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

func _add_textured_screen(parent: Node3D, node_name: String, pos: Vector3, size: Vector2, material: Material, face_camera: bool = false) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size
	var screen := MeshInstance3D.new()
	screen.name = node_name
	screen.mesh = mesh
	screen.position = pos
	var screen_material := material.duplicate() as BaseMaterial3D
	if is_instance_valid(screen_material):
		screen_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		if face_camera:
			screen_material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		screen.material_override = screen_material
	else:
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
	var training_screen := _add_textured_screen(gate,"TrainingHologramDisplay",Vector3(0,2.18,-1.3),Vector2(3.0,1.5),_screen_material("res://assets/textures/hologram_screen.png",Color("#9df7ff")),true)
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
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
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

func _build_network_architecture_landmarks() -> void:
	# Add a small, readable network operations row to the existing plaza. These
	# props make the virtual topology visible without replacing current scenery.
	var zone := Node3D.new()
	zone.name = "VirtualNetworkOperationsRow"
	zone.position = Vector3(0.0, 0.0, 19.0)
	add_child(zone)
	var header := Label3D.new()
	header.name = "NetworkOperationsHeading"
	header.text = "NETWORK OPERATIONS  /  PRIVATE TRAINING FABRIC"
	header.position = Vector3(0, 3.3, 0)
	header.font_size = 40
	header.pixel_size = 0.007
	header.modulate = Color("#9df6ff")
	header.outline_size = 7
	header.outline_modulate = Color("#102239")
	header.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	zone.add_child(header)
	var stations := [
		{"x":-12.0,"name":"EDGE FIREWALL","ip":"10.77.0.1","kind":"FIREWALL","tint":Color("#ffb952"),"model":"network-switch.glb"},
		{"x":-6.0,"name":"CORE ROUTER","ip":"10.77.99.2","kind":"ROUTER","tint":Color("#71aaff"),"model":"network-switch.glb"},
		{"x":0.0,"name":"CORE SWITCH","ip":"10.77.99.10","kind":"L3 SWITCH","tint":Color("#56e5cb"),"model":"network-switch.glb"},
		{"x":6.0,"name":"ACCESS SWITCH","ip":"10.77.99.11","kind":"L2 SWITCH","tint":Color("#87e8a5"),"model":"network-switch.glb"},
		{"x":12.0,"name":"SERVER RACK","ip":"10.77.20.10","kind":"SERVER SERVICES","tint":Color("#d28aff"),"model":"rack-server.glb"}
	]
	for station in stations:
		var cabinet := Node3D.new()
		cabinet.name = str(station.name).replace(" ", "")
		cabinet.position = Vector3(float(station.x), 0.0, 0.0)
		zone.add_child(cabinet)
		var plinth := _world_box(cabinet,"EquipmentPlinth",Vector3(0,0.22,0),Vector3(3.5,0.44,2.2),Color("#202c3b"),true)
		plinth.material_override = _cyber_steel_material(Color("#93a8bb"),station.tint)
		var equipment := _spawn_kit_model(cabinet,ENVIRONMENT_MODELS+str(station.model),"NetworkAppliance",Vector3(0,0.56,0),Vector3(0,180,0),Vector3.ONE*0.92)
		_world_box(cabinet,"StatusLight",Vector3(-1.28,1.22,0.78),Vector3(0.16,0.08,0.04),station.tint,false,true)
		_world_box(cabinet,"StatusLight2",Vector3(-1.02,1.22,0.78),Vector3(0.10,0.08,0.04),Color("#77eea7"),false,true)
		_add_3d_sign(cabinet,Vector3(0,2.0,1.18),str(station.name),station.tint,0.19)
		_add_3d_sign(cabinet,Vector3(0,1.62,1.18),"%s  /  %s" % [station.kind,station.ip],Color("#d4e3f0"),0.12)
	# Trunk links are represented as illuminated cable runs behind the hardware.
	for index in range(stations.size()-1):
		var cable := _world_cylinder(zone,"BackboneCable_%02d" % index,Vector3(float(index)*6.0-12.0+3.0,0.88,-0.72),0.055,0.055,6.0,Color("#42d9c5"),8)
		cable.rotation.z = PI/2.0
		cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_3d_sign(zone,Vector3(0,0.08,1.42),"VLAN 10  ·  USER LAN     VLAN 20  ·  SERVICES     VLAN 30  ·  DMZ     VLAN 99  ·  MANAGEMENT",Color("#b4d1e2"),0.12)

func _build_network_index_board() -> void:
	# Large campus map, visible on the route from the main plaza into the world.
	var board := Node3D.new()
	board.name = "NetworkAtlasBillboard"
	board.position = Vector3(23.5,0.0,-50.5)
	add_child(board)
	var base := _world_box(board,"NetworkAtlasBase",Vector3(0,0.28,0),Vector3(16.8,0.56,3.4),Color("#536a76"),true)
	base.material_override = _paver_material(Color("#bccbd0"),0.38)
	for side in [-1.0,1.0]:
		var support := _world_box(board,"NetworkAtlasSupport",Vector3(side*7.2,4.95,-0.12),Vector3(0.5,9.3,0.72),Color("#304858"),true)
		support.material_override = _cyber_steel_material(Color("#c4d6dc"),Color("#43d7c0"))
		_world_box(board,"NetworkAtlasEdgeGlow",Vector3(side*7.15,5.2,0.34),Vector3(0.09,8.95,0.05),Color("#48d9c0"),false,true)
	var display := _add_textured_screen(board,"NetworkAtlasDisplay",Vector3(0,5.2,0.60),Vector2(13.5,9.0),_screen_material("res://assets/textures/network_index_board.png",Color.WHITE,false),true)
	var display_material := display.material_override as StandardMaterial3D
	display_material.emission_energy_multiplier = 0.72
	for side in [-1.0,1.0]:
		_world_box(board,"AtlasFootLight",Vector3(side*5.7,0.60,0.92),Vector3(1.4,0.07,0.10),Color("#54dec5"),false,true)
	var campus_path := _world_box(self,"NetworkAtlasWalkway",Vector3(12.4,0.035,-50.5),Vector3(19,0.06,5.2),Color("#b8c3bd"))
	campus_path.material_override = _paver_material(Color("#c2cbc7"),0.48)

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
		var pylon_screen := _add_textured_screen(pylon,"PylonBillboard",Vector3(0,1.77,0.82),Vector2(1.18,0.885),_screen_material("res://assets/textures/network_pylon_display.png",Color.WHITE,false),true)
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
	for packet in gallery_packet_lights:
		var node := packet.get("node") as Node3D
		if is_instance_valid(node):
			var progress := fposmod(world_time*float(packet.speed)+float(packet.phase),1.0)
			if packet.has("handshake_order"):
				var handshake_clock := fposmod(world_time*0.42,3.0)
				var active_step := int(floor(handshake_clock))
				node.visible = int(packet.handshake_order) == active_step
				progress = handshake_clock-floor(handshake_clock)
			var start: Vector3 = packet.get("start",Vector3.ZERO)
			var finish: Vector3 = packet.get("finish",Vector3.ZERO)
			node.position = start.lerp(finish,progress)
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
	_build_field_note_reader()
	_build_toast()

func _build_field_note_reader() -> void:
	field_note_panel = PanelContainer.new()
	field_note_panel.name = "FieldNoteReader"
	field_note_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	field_note_panel.offset_left = -540
	field_note_panel.offset_right = 540
	field_note_panel.offset_top = -365
	field_note_panel.offset_bottom = 365
	field_note_panel.add_theme_stylebox_override("panel",_panel_style(Color("#101a20f7"),Color("#62dec0")))
	hud.add_child(field_note_panel)
	field_note_panel.visible = false
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side,20)
	field_note_panel.add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation",12)
	margin.add_child(page)
	_label(page,"OPTIONAL BEGINNER MISSION FIELD GUIDE",12,Color("#61dec0"))
	field_note_content = RichTextLabel.new()
	field_note_content.name = "FieldNoteText"
	field_note_content.bbcode_enabled = false
	field_note_content.scroll_active = true
	field_note_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field_note_content.custom_minimum_size.y = 425
	field_note_content.add_theme_font_size_override("normal_font_size",17)
	field_note_content.add_theme_color_override("default_color",Color("#d6e3df"))
	page.add_child(field_note_content)
	_button(page,"CLOSE  /  RETURN TO MAP",_close_field_note)

func _open_field_note(day: int) -> void:
	if day < 1 or day > campaign_day or day > 10:
		_show_toast("THIS FIELD NOTE IS STILL SEALED")
		return
	var mission := _mission_data_for_day(day)
	var tasks := _tasks_for_day(day)
	field_note_content.custom_minimum_size.y = 425
	var lines := ["OPTIONAL BEGINNER FIELD GUIDE  /  DAY %02d  /  %s" % [day, str(mission.get("title","FIELD NOTES")).to_upper()], "", FIELD_NOTE_STORIES[day - 1], "", "OBJECTIVE\n%s" % mission.get("objective", "Review the field notes."), "", "OPTIONAL WALKTHROUGH  /  THE MISSION SCREEN ALSO LISTS EVERY REQUIRED TASK:"]
	var current_section := ""
	for index in tasks.size():
		var task: Dictionary = tasks[index]
		var section := str(task.get("section", ""))
		if section != current_section:
			current_section = section
			lines.append("\n%s" % section)
		lines.append("\nSTEP %02d  /  %s\n$ %s\n%s" % [index + 1, task.title, task.command, task.learn])
	lines.append("\nUse these notes as a beginner guide. The mission checklist works on its own, so reading this page is optional. Complete every required task; some commands depend on earlier folder or file setup. Network output comes from the isolated training lab.")
	field_note_content.text = "\n".join(lines)
	field_note_panel.visible = true
	world_ui.visible = false
	player.set_active(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if day == campaign_day and not read_field_notes.has(day):
		read_field_notes.append(day)
		_save_game()
	_refresh_mission_hud()

func _close_field_note() -> void:
	field_note_panel.visible = false
	world_ui.visible = true
	player.set_active(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _learning_rank() -> String:
	if learning_xp >= 500: return "Lab Specialist"
	if learning_xp >= 300: return "Packet Analyst"
	if learning_xp >= 150: return "Network Scout"
	if learning_xp >= 50: return "Field Trainee"
	return "New Operator"

func _award_learning_xp(amount: int) -> String:
	var old_rank := _learning_rank()
	learning_xp += amount
	var feedback := "+%d LEARNING XP  ·  TOTAL %d  ·  %s" % [amount,learning_xp,_learning_rank().to_upper()]
	if _learning_rank() != old_rank:
		feedback += "\nRANK UP  ·  %s" % _learning_rank().to_upper()
	return feedback

func _task_xp_reward() -> int:
	var task_count := maxi(1,_current_tasks().size())
	return maxi(1,int(60.0 / float(task_count)))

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
	var tasks := _button(mission_box, "MISSION TASKS  →", func(): open_workstation("mission"))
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
	desktop.offset_left = 0
	desktop.offset_top = 0
	desktop.offset_right = 0
	desktop.offset_bottom = 0
	desktop.add_theme_stylebox_override("panel", _panel_style(Color("#091321f7"), Color("#257b7b")))
	hud.add_child(desktop)
	desktop.visible = false
	var shell := HBoxContainer.new()
	shell.add_theme_constant_override("separation", 0)
	desktop.add_child(shell)
	var sidebar := PanelContainer.new()
	workstation_sidebar = sidebar
	sidebar.custom_minimum_size.x = 188
	sidebar.add_theme_stylebox_override("panel", _panel_style(Color("#0c1a2a"), Color("#18374a")))
	sidebar.visible = false
	shell.add_child(sidebar)
	var sidebox := _vbox(sidebar, 8)
	_label(sidebox, "KALI LINUX", 18, Color("#55a8e8"))
	_label(sidebox, "HOST COMPUTER", 10, Color("#7e9aae"))
	for app_data in [["KALI TERMINAL", "terminal"], ["MISSION", "mission"], ["PC INFO", "pc_info"]]:
		var app_button := _button(sidebox, app_data[0], _select_workstation_app.bind(app_data[1]))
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
	content_margin.add_theme_constant_override("margin_left", 8)
	content_margin.add_theme_constant_override("margin_right", 8)
	content_margin.add_theme_constant_override("margin_top", 6)
	content_margin.add_theme_constant_override("margin_bottom", 6)
	content_panel.add_child(content_margin)
	var app_column := VBoxContainer.new()
	app_column.name = "AppContent"
	app_column.add_theme_constant_override("separation", 6)
	content_margin.add_child(app_column)
	var desktop_bar := HBoxContainer.new()
	desktop_bar.name = "DesktopBar"
	desktop_bar.add_theme_constant_override("separation", 12)
	app_column.add_child(desktop_bar)
	workstation_toggle_button = _button(desktop_bar, "›", _toggle_workstation_sidebar)
	workstation_toggle_button.custom_minimum_size = Vector2(38, 32)
	workstation_toggle_button.add_theme_font_size_override("font_size", 22)
	_label(desktop_bar,"KALI LINUX",11,Color("#6aaee5"))
	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_bar.add_child(bar_spacer)
	_label(desktop_bar,"HOST PC  ·  LOCAL SESSION",10,Color("#82b79a"))
	var app_divider := HSeparator.new()
	app_divider.name = "DesktopDivider"
	app_divider.add_theme_color_override("color",Color("#1d3548"))
	app_column.add_child(app_divider)
	_show_app("terminal")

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
	var message := _label(dialogue_box, "You made it. Your workstation's Mission screen lists every required task for the current day. The glowing field-note pages around the district are optional beginner guides with explanations and clues.", 16, Color("#b5c9d8"))
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
		"mission": _render_mission(column)
		"terminal": _render_terminal(column)
		"pc_info": _render_pc_info(column)
		"files": _render_files(column)
		"browser": _render_browser(column)
		"editor": _render_editor(column)
		"network": _render_network(column)
		"packets": _render_packets(column)
		"monitor": _render_system_monitor(column)
		"settings": _render_settings(column)

func _toggle_workstation_sidebar() -> void:
	_set_workstation_sidebar_open(not workstation_sidebar.visible)

func _set_workstation_sidebar_open(open: bool) -> void:
	if is_instance_valid(workstation_sidebar):
		workstation_sidebar.visible = open
	if is_instance_valid(workstation_toggle_button):
		workstation_toggle_button.text = "‹" if open else "›"

func _select_workstation_app(app: String) -> void:
	_show_app(app)
	_set_workstation_sidebar_open(false)

func _render_desktop(column: VBoxContainer) -> void:
	_label(column, "KALI TRAINING WORKSTATION", 13, Color("#6aaee5"))
	_label(column, "Welcome back, %s" % profile_name, 30, Color("#eef6fc"))
	var intro := _label(column, "Practice Linux commands in a responsive Kali-style training shell. Missions and the private network lab are built into this workstation.", 15, Color("#a9bfd0"))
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
		["▣", "Kali Terminal", "terminal", "Kali-style command training shell"],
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

func _render_mission(column: VBoxContainer) -> void:
	var mission := _mission_data()
	_label(column, "CAMPAIGN COMPLETE" if mission.is_empty() else "MISSION BRIEF  /  DAY %02d" % campaign_day, 13, Color("#57dec0"))
	_label(column, mission.title if mission else "Campaign Complete", 30, Color("#eef6fc"))
	var desc := _label(column, mission.objective if mission else "You completed all ten learning missions, from Linux foundations through network and web investigation.", 15, Color("#a9bfd0"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if mission.is_empty(): return
	var current_tasks := _current_tasks()
	var task_count := current_tasks.size()
	var done_count := _count_completed(current_tasks)
	var note_state := "Beginner notes reviewed" if read_field_notes.has(campaign_day) else "Beginner notes not read"
	var tracker := _label(column,"MISSION PROGRESS\nRequired tasks complete: %d / %d\nComplete every listed task; some commands depend on earlier setup.\nOptional field notes: %s\nLearning XP: %d  ·  %s" % [done_count,task_count,note_state,learning_xp,_learning_rank()],15,Color("#b4cddd"))
	tracker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(column,"Complete every listed task to finish the day. The field-note pages around the map are optional explanations for beginners.",13,Color("#8198aa"))
	_label(column,"REQUIRED TASK CHECKLIST  /  ALL TASKS REQUIRED",13,Color("#6aaee5"))
	var task_scroll := ScrollContainer.new()
	task_scroll.name = "MissionTaskChecklistScroll"
	task_scroll.custom_minimum_size.y = 320
	task_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	task_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(task_scroll)
	var task_list := VBoxContainer.new()
	task_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task_list.add_theme_constant_override("separation",5)
	task_scroll.add_child(task_list)
	var current_section := ""
	for index in current_tasks.size():
		var task: Dictionary = current_tasks[index]
		var section := str(task.get("section",""))
		if not section.is_empty() and section != current_section:
			current_section = section
			_label(task_list,section,12,Color("#71cbbd"))
		var is_done := completed.has(str(task.id))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",10)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		task_list.add_child(row)
		var status := _label(row,"✓ DONE" if is_done else "○ TODO",12,Color("#83e6b0") if is_done else Color("#8b9dac"))
		status.custom_minimum_size.x = 74
		var task_details := VBoxContainer.new()
		task_details.add_theme_constant_override("separation",2)
		task_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(task_details)
		var task_title := _label(task_details,"%02d  /  %s" % [index+1,task.title],13,Color("#e4edf4"))
		task_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var task_command := _label(task_details,"$ %s" % task.command,12,Color("#75d9cc"))
		task_command.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var divider := HSeparator.new()
		divider.add_theme_color_override("color",Color("#203549"))
		task_list.add_child(divider)
	var action := _button(column,"OPEN KALI TERMINAL",func(): _show_app("terminal"))
	action.custom_minimum_size.y = 46

func _render_pc_info(column: VBoxContainer) -> void:
	_label(column, "PC INFO  /  THIS COMPUTER", 13, Color("#57dec0"))
	_label(column, "Real system information", 29, Color("#eef6fc"))
	var intro := _label(column, "Read-only details reported by the computer running this game. Values come from the host system, not fictional lab data.", 14, Color("#a9bfd0"))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(column, "REFRESH PC INFO", func(): _show_app("pc_info"))
	var memory := OS.get_memory_info()
	var physical_bytes := int(memory.get("physical", 0))
	var available_bytes := int(memory.get("available", memory.get("free", 0)))
	var adapter := RenderingServer.get_video_adapter_name()
	var vendor := RenderingServer.get_video_adapter_vendor()
	var screen_size := DisplayServer.screen_get_size()
	var window_size := DisplayServer.window_get_size()
	var rows := [
		["Operating system", "%s  ·  %s" % [OS.get_name(), OS.get_version()]],
		["Processor", OS.get_processor_name()],
		["Logical CPU cores", str(OS.get_processor_count())],
		["Installed memory", _format_pc_memory(physical_bytes)],
		["Available memory", _format_pc_memory(available_bytes)],
		["Graphics adapter", "%s%s" % [adapter, "  ·  " + vendor if not vendor.is_empty() else ""]],
		["Screen resolution", "%d × %d" % [screen_size.x, screen_size.y]],
		["Game window", "%d × %d" % [window_size.x, window_size.y]]
	]
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style(Color("#101b2a"), Color("#263f58")))
	column.add_child(card)
	var details := _vbox(card, 13)
	for pair in rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		details.add_child(row)
		var key := _label(row, pair[0], 14, Color("#88a0b2"))
		key.custom_minimum_size.x = 190
		var value := _label(row, pair[1] if not str(pair[1]).is_empty() else "Unavailable", 14, Color("#e0e9ef"))
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _format_pc_memory(byte_count: int) -> String:
	return "Unavailable" if byte_count <= 0 else "%.1f GiB" % (float(byte_count) / 1073741824.0)

func _mission_data() -> Dictionary:
	return _mission_data_for_day(campaign_day)

func _mission_data_for_day(day: int) -> Dictionary:
	if day < 1 or day > 10: return {}
	if day == 1: return {"title":"First Contact", "objective":"Learn 30 useful shell commands while rebuilding the field workspace and recording the gateway."}
	if day == 2: return {"title":"System Explorer", "objective":"Secure the audit file, transfer its owner, and verify its final state."}
	if day == 3: return {"title":"The Network", "objective":"Identify Kali, inspect its services, resolve the lab server, and reach the gateway."}
	if day == 4: return {"title":"Network Tools", "objective":"Check the route, web response, hops, and end-to-end reachability of the academy."}
	if day == 5: return {"title":"Packet Hunter", "objective":"Capture and inspect traffic on the isolated Kali lab network."}
	if day == 6: return {"title":"Nexus Server Recon", "objective":"Map the fictional Nexus test server at nexus.local (10.77.0.62) with Nmap."}
	if day == 7: return {"title":"First Assessment", "objective":"Perform network reconnaissance with Nmap, DNS, WHOIS."}
	if day == 8: return {"title":"Web Foundations", "objective":"Inspect HTTP/HTTPS traffic, headers, and status codes."}
	if day == 9: return {"title":"Web Investigation", "objective":"Inspect simulated page structure, HTTP responses, cookies, and browser storage."}
	if day == 10: return {"title":"Directory Discovery", "objective":"Perform web content discovery against the fictional web target."}
	return {}

func _current_tasks() -> Array:
	return _tasks_for_day(campaign_day)

func _tasks_for_day(day: int) -> Array:
	match day:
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
		mission_summary.text = "You completed all ten Linux and network investigation missions." if mission.is_empty() else "%d/%d required tasks complete  •  notes optional" % [_count_completed(_current_tasks()), _current_tasks().size()]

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
	terminal_title_label = _label(chrome_bar, "Kali Terminal  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()], 13, Color("#d5dcdf"))
	terminal_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wsl_mode_label = _label(chrome_bar, _terminal_mode_label(), 10, Color("#7f9998"))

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
		terminal_lines.append("[color=#91dc84]Kali GNU/Linux Rolling[/color]\n[color=#7b8e87]HACKER ROOT KALI TERMINAL  ·  WSL on Windows, training fallback elsewhere[/color]\n[color=#687b75]Network tools use the private game lab simulation.[/color]\n\n[color=#687b75]Session opened for %s on pts/0. Type help to list available commands.[/color]" % _terminal_user())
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
	wsl_info_label = _label(column, "↑ / ↓ command history  ·  type help  ·  %s" % wsl_status_text, 11, Color("#78918b"))
	terminal_input.grab_focus()

func _terminal_user() -> String:
	if wsl_available and not wsl_user.is_empty(): return wsl_user
	return profile_name.strip_edges().to_lower().replace(" ", "")

func _terminal_mode_label() -> String:
	if OS.get_name() != "Windows": return "KALI  /  TRAINING SHELL"
	return "KALI  /  WSL" if wsl_available else "KALI  /  TRAINING SHELL"

func _probe_kali_wsl() -> Array:
	var output: Array = []
	var exit_code := OS.execute("wsl.exe", ["--distribution", WSL_DISTRO, "--exec", "bash", "-lc", "printf 'KALI_WSL_READY:'; id -un"], output, true, false)
	return [exit_code, "\n".join(output)]

func _execute_wsl_command(arguments: PackedStringArray) -> Array:
	var output: Array = []
	var exit_code := OS.execute("wsl.exe", arguments, output, true, false)
	return [exit_code, "\n".join(output)]

func _poll_wsl_threads() -> void:
	if wsl_probe_thread.is_started() and not wsl_probe_thread.is_alive():
		var probe: Array = wsl_probe_thread.wait_to_finish()
		var probe_output := str(probe[1])
		wsl_available = int(probe[0]) == 0 and probe_output.contains("KALI_WSL_READY:")
		if wsl_available: wsl_user = probe_output.get_slice("KALI_WSL_READY:", 1).strip_edges()
		wsl_status_text = "Connected to Kali WSL (%s); game-lab networking is simulated." % WSL_DISTRO if wsl_available else "Kali WSL not found. Install with: wsl --install kali-linux"
		if is_instance_valid(wsl_mode_label): wsl_mode_label.text = _terminal_mode_label()
		if is_instance_valid(wsl_info_label): wsl_info_label.text = "↑ / ↓ command history  ·  type help  ·  %s" % wsl_status_text
		if is_instance_valid(terminal_prompt_label): terminal_prompt_label.text = _terminal_prompt_markup()
		if is_instance_valid(terminal_title_label): terminal_title_label.text = "Kali WSL  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()] if wsl_available else "Kali Terminal  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()]
	if wsl_command_thread.is_started() and not wsl_command_thread.is_alive():
		var result: Array = wsl_command_thread.wait_to_finish()
		_finish_wsl_command(int(result[0]), str(result[1]))

func _wsl_command_is_allowed(parts: PackedStringArray) -> bool:
	if parts.is_empty(): return false
	var command := parts[0].to_lower()
	if not ["whoami", "pwd", "uname", "date", "id", "hostname", "hostnamectl", "ls", "cd", "mkdir", "touch", "cat", "chmod", "rm", "echo", "wc", "head", "tail"].has(command):
		return false
	var safe_echo_redirect := command == "echo" and parts.size() == 4 and parts[1] == "GATEWAY=10.77.0.1" and parts[2] == ">" and _wsl_safe_relative_path(parts[3])
	for part in parts.slice(1):
		if part.contains(";") or part.contains("|") or part.contains("&") or part.contains("<") or (part.contains(">") and not (safe_echo_redirect and part == ">")) or part.contains("$") or part.contains("`") or part.contains("\\"):
			return false
	if ["ls", "cd", "mkdir", "touch", "cat", "chmod", "rm", "wc", "head", "tail"].has(command):
		for part in parts.slice(1):
			if part.begins_with("-"): continue
			if command == "cd" and ["~", "-", ".."].has(part): continue
			if command == "cd" and part.begins_with("~/") and _wsl_safe_relative_path(part.trim_prefix("~/")): continue
			if not _wsl_safe_relative_path(part): return false
	return true

func _wsl_safe_relative_path(path: String) -> bool:
	if path.is_empty() or path.begins_with("/") or path.begins_with("~"): return false
	for segment in path.split("/", false):
		if segment == "..": return false
	return true

func _shell_quote(argument: String) -> String:
	return "'" + argument.replace("'", "'\\''") + "'"

func _start_wsl_command(command: String, parts: PackedStringArray, prompt_before: String) -> void:
	if not _wsl_command_is_allowed(parts):
		_append_terminal("%s\n[color=#80938d]└─[/color][color=#91dc84]$[/color] %s\n[color=#ffb952]WSL game workspace allows one safe command at a time. Network tools run in the private game lab.[/color]" % [prompt_before, command.replace("[", "[[")])
		return
	if not terminal_cwd.is_empty() and not _wsl_safe_relative_path(terminal_cwd):
		_append_terminal("Current path is outside the WSL game workspace.")
		return
	var command_parts: Array[String] = []
	for part in parts: command_parts.append(_shell_quote(part))
	var shell_command := " ".join(command_parts)
	if parts[0].to_lower() == "echo" and parts.size() == 4 and parts[2] == ">":
		shell_command = "echo %s > %s" % [_shell_quote(parts[1]), _shell_quote(parts[3])]
	if parts[0] == "cd":
		var requested_path := parts[1] if parts.size() > 1 else "~"
		if requested_path == "~": shell_command = "cd \"$HOME/HackerRootGame\""
		elif requested_path == "-": shell_command = "cd \"$HOME/HackerRootGame%s\"" % ("/" + terminal_previous_cwd if not terminal_previous_cwd.is_empty() else "")
		elif requested_path.begins_with("~/"): shell_command = "cd \"$HOME/HackerRootGame/%s\"" % requested_path.trim_prefix("~/")
	var setup := "mkdir -p \"$HOME/HackerRootGame/Desktop\" \"$HOME/HackerRootGame/Documents\" \"$HOME/HackerRootGame/Downloads\" && touch \"$HOME/HackerRootGame/.profile\" \"$HOME/HackerRootGame/Desktop/README.txt\" \"$HOME/HackerRootGame/Documents/notes.txt\""
	var script := "%s && cd \"$HOME/HackerRootGame\" && %s" % [setup,shell_command]
	if not terminal_cwd.is_empty(): script = "%s && cd \"$HOME/HackerRootGame\" && cd %s && %s" % [setup,_shell_quote(terminal_cwd),shell_command]
	var next_cwd := terminal_cwd
	if parts[0] == "cd":
		var destination := parts[1] if parts.size() > 1 else "~"
		if destination == "~":
			next_cwd = ""
		elif destination == "-":
			next_cwd = terminal_previous_cwd
		else:
			var base := terminal_cwd if not destination.begins_with("~/") else ""
			var combined := base.path_join(destination.trim_prefix("~/")) if destination.begins_with("~/") else base.path_join(destination)
			var segments: Array[String] = []
			for segment in combined.split("/", false):
				if segment == "..":
					if segments.is_empty():
						_append_terminal("%s\n[color=#80938d]└─[/color][color=#91dc84]$[/color] %s\nbash: cd: path escapes the game workspace" % [prompt_before, command.replace("[", "[[")])
						return
					segments.pop_back()
				elif segment != "." and not segment.is_empty():
					segments.append(segment)
			next_cwd = "/".join(segments)
	wsl_pending_command = command
	wsl_pending_prompt = prompt_before
	wsl_pending_cwd = next_cwd
	terminal_input.editable = false
	wsl_command_thread = Thread.new()
	var error := wsl_command_thread.start(_execute_wsl_command.bind(PackedStringArray(["--distribution", WSL_DISTRO, "--exec", "bash", "-lc", script])))
	if error != OK:
		terminal_input.editable = true
		_append_terminal("WSL command could not be started.")

func _finish_wsl_command(exit_code: int, output: String) -> void:
	if is_instance_valid(terminal_input): terminal_input.editable = true
	if exit_code == 0 and wsl_pending_command.begins_with("cd"):
		terminal_previous_cwd = terminal_cwd
		terminal_cwd = wsl_pending_cwd
	if is_instance_valid(terminal_prompt_label): terminal_prompt_label.text = _terminal_prompt_markup()
	if is_instance_valid(terminal_title_label): terminal_title_label.text = "Kali WSL  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()]
	var shown_command := wsl_pending_command.replace("[", "[[")
	var safe_output := output.replace("[", "[[").strip_edges()
	if exit_code != 0 and safe_output.is_empty(): safe_output = "Command failed with exit code %d." % exit_code
	_append_terminal("%s\n[color=#80938d]└─[/color][color=#91dc84]$[/color] %s\n%s" % [wsl_pending_prompt, shown_command, safe_output])
	var task := _current_tasks().filter(func(item): return item.command == wsl_pending_command)
	if exit_code == 0 and not task.is_empty() and not completed.has(task[0].id):
		_mirror_wsl_mission_command(wsl_pending_command)
		completed.append(task[0].id)
		_append_terminal("[color=#60e9b2]STEP COMPLETE  ·  %s[/color]\n%s\n%s" % [task[0].title, task[0].learn, _award_learning_xp(_task_xp_reward())])
		var tasks := _current_tasks()
		if _count_completed(tasks) == tasks.size():
			var finished_day := campaign_day
			var title := str(_mission_data().get("title", "Mission"))
			_append_terminal("[color=#8df3cf]CASE DEBRIEF[/color]\n%s\n%s" % [MISSION_DEBRIEFS[finished_day - 1], _award_learning_xp(25)])
			campaign_day = mini(campaign_day + 1, 11)
			_apply_day_look()
			if campaign_day == 11:
				_show_toast("TEN DAY CAMPAIGN COMPLETE  •  +25 XP")
			else:
				_show_toast("%s COMPLETE  •  +25 XP  •  DAY %02d" % [title.to_upper(), campaign_day])
		_save_game()
		_refresh_mission_hud()
		if current_app == "mission": _show_app("mission")
	wsl_pending_command = ""

func _should_use_wsl(parts: PackedStringArray) -> bool:
	if campaign_day == 2 and " ".join(parts) == "ls -l lab1/secret.txt": return false
	return wsl_available and not parts.is_empty() and ["whoami", "pwd", "uname", "date", "id", "hostname", "hostnamectl", "ls", "cd", "mkdir", "touch", "cat", "chmod", "rm", "echo", "wc", "head", "tail"].has(parts[0].to_lower())

func _mirror_wsl_mission_command(command: String) -> void:
	var parts := command.split(" ",false)
	match parts[0].to_lower():
		"mkdir":
			if parts.size() >= 3: _virtual_mkdir(parts[2],parts.has("-p"))
		"touch":
			if parts.size() >= 2: _virtual_touch(parts[1])
		"chmod":
			if parts.size() >= 3: _virtual_chmod(parts[1],parts[2])
		"rm":
			if parts.size() >= 2: _virtual_rm(parts[1],parts.has("-r") or parts.has("-rf"))
		"echo":
			if parts.size() == 4 and parts[2] == ">": _virtual_write(parts[3],parts[1] + "\n")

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
	if _should_use_wsl(command_parts):
		_start_wsl_command(command, command_parts, prompt_before)
		return
	var verb := command_parts[0].to_lower() if not command_parts.is_empty() else ""
	var canonical_command := lowered
	match verb:
		"help": output = _help_text()
		"whoami": output = _terminal_user()
		"id": output = "uid=1000(%s) gid=1000(%s) groups=1000(%s),27(sudo)" % [_terminal_user(),_terminal_user(),_terminal_user()]
		"date": output = Time.get_datetime_string_from_system()
		"hostname": output = "kali"
		"pwd": output = _terminal_absolute_path()
		"clear":
			terminal_lines.clear()
			terminal_output.clear()
			output = ""
		"history": output = _history_text()
		"echo":
			var redirect_index := command_parts.find(">")
			if redirect_index == 2 and command_parts.size() == 4:
				output = _virtual_write(command_parts[3],command_parts[1] + "\n")
			else:
				output = command.trim_prefix(command_parts[0]).strip_edges()
		"ls":
			var normalized_parts := PackedStringArray()
			for part in command_parts: normalized_parts.append(part.to_lower())
			var long_format := normalized_parts.has("-l") or normalized_parts.has("-la") or normalized_parts.has("-al")
			var classify := normalized_parts.has("-f") or normalized_parts.has("--classify")
			var include_hidden := normalized_parts.has("-a") or normalized_parts.has("-la") or normalized_parts.has("-al")
			var target := ""
			for part in command_parts.slice(1):
				if not part.begins_with("-"):
					target = part
			output = _list_directory(long_format,classify,target,include_hidden)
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
		"wc":
			if command_parts.size() < 3 or command_parts[1] != "-l": output = "Usage: wc -l file"
			else:
				var wc_contents := _virtual_cat(command_parts[2])
				output = wc_contents if wc_contents.begins_with("cat:") else "%d %s" % [wc_contents.split("\n",false).size(),command_parts[2]]
		"head", "tail":
			if command_parts.size() < 4 or command_parts[1] != "-n" or not command_parts[2].is_valid_int():
				output = "Usage: %s -n count file" % verb
			else:
				var slice_contents := _virtual_cat(command_parts[3])
				if slice_contents.begins_with("cat:"):
					output = slice_contents
				else:
					var text_lines := slice_contents.split("\n",false)
					var line_count := mini(int(command_parts[2]),text_lines.size())
					output = "\n".join(text_lines.slice(0,line_count) if verb == "head" else text_lines.slice(text_lines.size()-line_count))
		"chmod":
			if command_parts.size() < 3: output = "chmod: missing operand"
			else: output = _virtual_chmod(command_parts[1],command_parts[2])
		"sudo":
			if wsl_available and command_parts.size() >= 4 and command_parts[1] == "chown":
				var chown_result := _virtual_chown(command_parts[2],command_parts[3])
				output = "[sudo] simulated privilege granted in the game lab. Ownership metadata updated." if chown_result.is_empty() else chown_result
			elif command_parts.size() >= 4 and command_parts[1] == "chown": output = _virtual_chown(command_parts[2],command_parts[3])
			elif command_parts.size() >= 3 and command_parts[1] == "nmap": output = _simulate_nmap(command_parts.slice(1))
			elif command_parts.size() >= 2 and command_parts[1] == "tcpdump":
				capture_active = true
				output = "tcpdump: listening on simulated eth0, link-type EN10MB"
			else: output = "sudo: simulated command not available"
		"ip":
			if command_parts.size() >= 2 and ["addr","a"].has(command_parts[1]): output = _network_interfaces(command_parts.has("eth0"))
			elif command_parts.size() >= 2 and command_parts[1] == "route": output = "default via 10.77.0.1 dev eth0 proto static metric 100\n10.77.0.0/24 dev eth0 proto kernel scope link src 10.77.0.20\n10.77.20.0/24 via 10.77.0.1 dev eth0 proto static\n10.77.30.0/24 via 10.77.0.1 dev eth0 proto static\n10.77.99.0/24 via 10.77.0.1 dev eth0 proto static"
			else: output = "Usage: ip {addr|route}"
		"ifconfig": output = _network_interfaces(false)
		"hostnamectl": output = " Static hostname: kali\n       Operating System: Kali GNU/Linux Rolling (simulated)\n                 Kernel: 6.6.0-game\n           Architecture: x86_64"
		"uname": output = "Linux kali 6.6.0-game #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux"
		"ss": output = "Netid  State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port\ntcp    LISTEN  0       128     0.0.0.0:22        0.0.0.0:*\ntcp    LISTEN  0       128     10.77.0.20:8080   0.0.0.0:*"
		"ping":
			var host := "10.77.0.60"
			for part in command_parts.slice(1):
				if not part.begins_with("-") and not part.is_valid_int(): host = part
			var count := 2 if command_parts.has("-c") else 1
			var address := _lab_address_for(host)
			output = _simulate_ping(host, address, 2 if address == "10.77.0.1" else 18, count)
		"traceroute":
			var trace_host := command_parts[command_parts.size()-1] if command_parts.size()>1 else "10.77.0.60"
			var trace_address := _lab_address_for(trace_host)
			output = "traceroute to %s (%s), 2 hops max\n 1  10.77.0.1  2.1 ms\n 2  %s  15.4 ms" % [trace_host, trace_address, trace_address]
		"nslookup":
			var lookup_host := command_parts[1] if command_parts.size()>1 else "academy.hackeroot.local"
			output = "%s\nServer:  10.77.0.1\nAddress: 10.77.0.1#53\n\nName:    %s\nAddress: %s" % [lookup_host, lookup_host, _lab_address_for(lookup_host)]
		"whois": output = "Domain Name: %s\nRegistry Domain ID: SIMULATED\nRegistrar: HackerRoot Training Registry\nThis lookup is simulated inside the lab." % (command_parts[1] if command_parts.size()>1 else "target.local")
		"nmap": output = _simulate_nmap(command_parts)
		"curl":
			output = _simulate_curl(command_parts)
			if command_parts.has("|"):
				var grep_index := command_parts.find("grep")
				var pattern_index := grep_index + 1
				if pattern_index < command_parts.size() and command_parts[pattern_index].begins_with("-"): pattern_index += 1
				var pattern := command_parts[pattern_index].to_lower() if grep_index >= 0 and pattern_index < command_parts.size() else ""
				var matching_lines: Array[String] = []
				for response_line in output.split("\n"):
					if str(response_line).to_lower().contains(pattern): matching_lines.append(str(response_line))
				output = "\n".join(matching_lines)
		"gobuster": output = "Gobuster simulated directory scan\n/status (Status: 200)\n/training (Status: 200)\n/admin (Status: 403)"
		"tcpdump": output = "tcpdump: simulated packet capture\n%s" % (_packet_listing() if not packet_events.is_empty() else "listening on eth0; no lab packets captured yet")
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
		"targets": output = _lab_target_listing()
		_: output = "%s: command not found. Type help for supported simulated commands." % command_parts[0]
	var task := _current_tasks().filter(func(item): return item.command == canonical_command)
	if not task.is_empty() and not output.begins_with("mkdir:") and not output.begins_with("chmod:") and not output.begins_with("touch:") and not output.begins_with("cat:") and not output.begins_with("chown:") and not output.begins_with("Complete") and not output.begins_with("inspect:") and not output.begins_with("packets:"):
		var task_id: String = task[0].id
		if not completed.has(task_id) and _validate_task_result(lowered):
			completed.append(task_id)
			output += "\n\nSTEP COMPLETE — %s\n%s\n%s" % [task[0].title, task[0].learn, _award_learning_xp(_task_xp_reward())]
			var current_tasks := _current_tasks()
			if _count_completed(current_tasks) == current_tasks.size():
				var finished_day := campaign_day
				var completed_title: String = _mission_data().title
				output += "\n\nCASE DEBRIEF\n%s\n%s" % [MISSION_DEBRIEFS[finished_day - 1], _award_learning_xp(25)]
				output += "\n\nMISSION COMPLETE — %s" % completed_title
				campaign_day = mini(campaign_day + 1, 11)
				_apply_day_look()
				if campaign_day == 11:
					output += "\nTEN DAY CAMPAIGN COMPLETE"
					_show_toast("TEN DAY CAMPAIGN COMPLETE  •  NICE WORK")
				else:
					_show_toast("%s COMPLETE  •  +25 XP  •  DAY %02d" % [completed_title.to_upper(), campaign_day])
			_save_game()
			_refresh_mission_hud()
			if current_app == "mission": _show_app("mission")
	else:
		_save_game()
	var shown_command := raw.replace("[", "[[")
	if is_instance_valid(terminal_prompt_label): terminal_prompt_label.text = _terminal_prompt_markup()
	if is_instance_valid(terminal_title_label): terminal_title_label.text = "Kali Terminal  —  %s@kali: %s" % [_terminal_user(), _terminal_cwd_display()]
	if verb != "clear":
		_append_terminal("%s\n[color=#80938d]└─[/color][color=#91dc84]$[/color] %s\n%s" % [prompt_before, shown_command, output])
	if current_app == "packets": _show_app("packets")

func _validate_task_result(command: String) -> bool:
	if command == "packets": return not packet_events.is_empty()
	if command == "inspect 1": return not packet_events.is_empty()
	if command == "inspect 2": return packet_events.size() >= 2
	if command == "ping target.local" and campaign_day == 5: return capture_active and not packet_events.is_empty()
	if command == "ls -l lab1/": return files.has("lab1/secret.txt") and files["lab1/secret.txt"].mode == "0600"
	if command == "ls -l lab1/secret.txt":
		var item: Dictionary = files.get("lab1/secret.txt",{})
		return item.get("mode","") == "0600" and item.get("owner","") == "root"
	return true

func _help_text() -> String:
	var lines := ["Kali GNU/Linux Rolling — terminal command reference", ""]
	lines.append("Files: ls [-laF] [path], cd [path], pwd, mkdir [-p] path, touch file, echo TEXT > file, cat file, head, tail, wc, chmod mode file, rm file, clear, history")
	lines.append("System: whoami, id, date, hostname, hostnamectl, uname -a, ip addr, ip route, ss, ifconfig")
	lines.append("Training network: ping [-c count] host, traceroute host, nslookup host, whois host, nmap options host, curl URL, gobuster dir")
	lines.append("Virtual network: targets lists device IP/MAC/VLAN inventory; scan subnets with nmap -sn 10.77.20.0/24")
	lines.append("Segments: VLAN 10 user LAN, VLAN 20 services, VLAN 30 DMZ, VLAN 99 management, plus isolated simulated WAN")
	lines.append("Packet lab: capture start|stop, packets, inspect number")
	lines.append("Private lab targets: gateway.local (10.77.0.1), academy.local (10.77.0.60), archive.local (10.77.0.61), nexus.local (10.77.0.62)")
	lines.append("Use `targets` to list hosts or `nmap -sV nexus.local` to inspect the Nexus test server.")
	lines.append("")
	return "\n".join(lines)

func _list_directory(long_format: bool, classify: bool = false, requested_path: String = "", include_hidden: bool = false) -> String:
	var absolute := _resolve_virtual_path(requested_path if not requested_path.is_empty() else ".")
	if absolute == "/": return "home"
	if absolute == "/home": return _terminal_user()
	if not _virtual_directory_exists(absolute):
		var entry_key := _virtual_key(absolute)
		if files.has(entry_key): return _format_virtual_entry(entry_key,entry_key.get_file(),long_format,classify)
		return "ls: cannot access '%s': No such file or directory" % requested_path
	var rows: Array[String] = []
	if include_hidden:
		rows.append(".")
		rows.append("..")
	var prefix := _virtual_key(absolute)
	if not prefix.is_empty(): prefix += "/"
	for key in files.keys():
		var key_string := str(key)
		if not key_string.begins_with(prefix): continue
		var remainder := key_string.trim_prefix(prefix)
		if remainder.is_empty() or remainder.contains("/"): continue
		if not include_hidden and remainder.begins_with("."): continue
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
	if not files.has(".profile"):
		files[".profile"] = {"type":"file","content":"# Private shell profile for the game workspace.\n","mode":"0644","owner":owner}

func _command_argument_after_flags(parts: PackedStringArray) -> String:
	for index in range(1,parts.size()):
		if not parts[index].begins_with("-"): return parts[index]
	return ""

func _virtual_mkdir(path: String, recursive: bool) -> String:
	var absolute := _resolve_virtual_path(path)
	var key := _virtual_key(absolute)
	if key.is_empty(): return "mkdir: cannot create directory '/': File exists"
	if files.has(key):
		if recursive and files[key].get("type", "") == "dir": return ""
		return "mkdir: cannot create directory '%s': File exists" % path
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

func _virtual_write(path: String, content: String) -> String:
	var key := _virtual_key(_resolve_virtual_path(path))
	if key.is_empty(): return "bash: cannot write to a directory"
	if not _virtual_directory_exists(_resolve_virtual_path(path).get_base_dir()):
		return "bash: %s: No such file or directory" % path
	var item: Dictionary = files.get(key,{"type":"file","mode":"0644","owner":_terminal_user()})
	if item.get("type","") == "dir": return "bash: %s: Is a directory" % path
	item["content"] = content
	files[key] = item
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
	var target := parts[parts.size()-1] if parts.size()>1 else "nexus.local"
	if parts.has("-sn"):
		var discovery_rows := ["Starting Nmap 7.94 ( simulated )"]
		var discovered := 0
		for host in _lab_hosts():
			var is_match := _ipv4_matches_cidr(str(host.address),target) if target.contains("/") else str(host.address) == _lab_address_for(target)
			if is_match:
				discovered += 1
				discovery_rows.append("Nmap scan report for %s (%s)\nHost is up (0.0020s latency)." % [host.name, host.address])
		if discovered == 0:
			discovery_rows.append("Note: no simulated hosts responded in %s." % target)
		var scanned_addresses := 1
		if target.contains("/") and target.get_slice("/",1).is_valid_int():
			var scan_prefix := int(target.get_slice("/",1))
			if scan_prefix >= 0 and scan_prefix <= 32:
				scanned_addresses = 1 << (32 - scan_prefix)
		discovery_rows.append("Nmap done: %d IP addresses (%d hosts up) scanned" % [scanned_addresses, discovered])
		return "\n".join(discovery_rows)
	var address := _lab_address_for(target)
	var service_rows: Array[Dictionary] = _services_for_lab_host(address)
	var selected_rows: Array[String] = []
	var port_filter := _nmap_requested_ports(parts)
	var filter_ports := parts.has("-p") and parts.find("-p") + 1 < parts.size() and parts[parts.find("-p") + 1] != "-"
	for service in service_rows:
		if not filter_ports or port_filter.has(int(service.port)):
			var version := "  " + str(service.version) if parts.has("-sV") or parts.has("-A") else ""
			selected_rows.append("%d/%s   open  %s%s" % [service.port,service.get("protocol","tcp"),service.name,version])
	var rows := ["Starting Nmap 7.94 ( simulated )", "Nmap scan report for %s (%s)" % [target, address], "Host is up (0.018s latency).", "PORT     STATE SERVICE"]
	rows.append_array(selected_rows)
	if selected_rows.is_empty(): rows.append("No open ports found in the requested range.")
	if parts.has("-O") or parts.has("-A"): rows.append("OS details: Linux 6.1 Debian (simulated)")
	if parts.has("-A"):
		rows.append("Service Info: Host: %s; CPE: cpe:/o:linux:linux_kernel" % target)
	rows.append("Nmap done: 1 IP address (1 host up) scanned in 1.21 seconds")
	return "\n".join(rows)

func _ipv4_matches_cidr(address: String, cidr: String) -> bool:
	var address_parts := address.split(".",false)
	var cidr_parts := cidr.split("/",false)
	if address_parts.size() != 4 or cidr_parts.size() != 2 or not cidr_parts[1].is_valid_int():
		return false
	var prefix := int(cidr_parts[1])
	if prefix < 0 or prefix > 32:
		return false
	var address_value := 0
	var network_value := 0
	var network_octets := cidr_parts[0].split(".",false)
	if network_octets.size() != 4:
		return false
	for index in 4:
		if not address_parts[index].is_valid_int() or not network_octets[index].is_valid_int():
			return false
		var address_octet := int(address_parts[index])
		var network_octet := int(network_octets[index])
		if address_octet < 0 or address_octet > 255 or network_octet < 0 or network_octet > 255:
			return false
		address_value = (address_value << 8) | address_octet
		network_value = (network_value << 8) | network_octet
	var mask := 0 if prefix == 0 else (0xffffffff << (32-prefix)) & 0xffffffff
	return (address_value & mask) == (network_value & mask)

func _lab_hosts() -> Array[Dictionary]:
	var hosts: Array[Dictionary] = []
	for device in LAB_DEVICES:
		if device.get("scan_visible", false):
			hosts.append({"name":device.host,"address":device.address})
	return hosts

func _services_for_lab_host(address: String) -> Array[Dictionary]:
	for device in LAB_DEVICES:
		if str(device.address) == address:
			return (device.get("services",[]) as Array).duplicate(true)
	return []

func _nmap_requested_ports(parts: PackedStringArray) -> Array[int]:
	var port_index := parts.find("-p")
	if port_index < 0 or port_index + 1 >= parts.size() or parts[port_index + 1] == "-": return []
	var selected: Array[int] = []
	for spec in parts[port_index + 1].split(",", false):
		if spec.contains("-"):
			var bounds := spec.split("-", false)
			if bounds.size() == 2 and bounds[0].is_valid_int() and bounds[1].is_valid_int():
				for port in _services_for_any_host_ports():
					if int(port) >= int(bounds[0]) and int(port) <= int(bounds[1]): selected.append(int(port))
		elif spec.is_valid_int(): selected.append(int(spec))
	return selected

func _services_for_any_host_ports() -> Array[int]:
	return [22, 53, 67, 80, 123, 161, 443, 500, 514, 3306, 4500, 8081]

func _lab_target_listing() -> String:
	var rows := ["HACKER ROOT PRIVATE NETWORK FABRIC  /  SIMULATED INVENTORY", "DEVICE              TYPE          IPv4 ADDRESS      MAC ADDRESS          VLAN / ZONE"]
	for device in LAB_DEVICES:
		rows.append("%-19s %-13s %-16s %-20s %02d / %s" % [device.host,device.kind,device.address,device.mac,int(device.vlan),device.zone])
	rows.append("\nVirtual networks: %d  |  Devices: %d  |  Links: %d" % [LAB_NETWORKS.size(),LAB_DEVICES.size(),LAB_LINKS.size()])
	return "\n".join(rows)

func _simulate_curl(parts: PackedStringArray) -> String:
	var address := "http://target.local"
	for part in parts:
		if str(part).begins_with("http://") or str(part).begins_with("https://"):
			address = str(part)
			break
	if parts.has("-w"): return "200"
	var path := "/"
	var authority_start := address.find("://") + 3
	var path_start := address.find("/",authority_start)
	if path_start >= 0: path = address.substr(path_start)
	var headers_only := parts.has("-I") or parts.has("-i") or parts.has("-kI") or parts.has("-sI")
	var status := "403 Forbidden" if path.begins_with("/.hidden") else "200 OK"
	if headers_only:
		var server := "Nexus Repository Manager/3.68.1 (simulated)" if address.contains("nexus") else "nginx/1.24 (simulated)"
		var content_type := "application/json" if path.begins_with("/storage") else "text/html; charset=utf-8"
		return "HTTP/1.1 %s\nServer: %s\nContent-Type: %s\nConnection: close" % [status,server,content_type]
	if path.begins_with("/robots.txt"):
		return "User-agent: *\nDisallow: /admin/\nDisallow: /.hidden/"
	if path.begins_with("/sitemap.xml"):
		return "<?xml version=\"1.0\"?><urlset><url><loc>http://scanme.hackeroot.local/</loc></url><url><loc>http://scanme.hackeroot.local/status</loc></url></urlset>"
	if path.begins_with("/cookies"):
		return "Training cookie example: session_id=demo-session; Secure; HttpOnly; SameSite=Lax"
	if path.begins_with("/storage"):
		return "{\"theme\":\"dark\",\"training_state\":\"demo\",\"contains_secret\":false}"
	if path.begins_with("/.hidden"):
		return "403 Forbidden: this fictional path exists but access is denied."
	if address.contains("nexus") or address.contains("10.77.0.62"):
		return "<!doctype html>\n<html><title>Nexus Repository</title><body>HackerRoot Nexus test repository. Fictional training service.</body></html>"
	return "<!doctype html>\n<html><title>HackerRoot Training Target</title><body><h1>Training Target</h1><p>Fictional lab page for %s</p></body></html>" % address

func _network_interfaces(single: bool) -> String:
	var eth0 := "2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default\n    link/ether 02:77:00:00:00:20 brd ff:ff:ff:ff:ff:ff\n    inet 10.77.0.20/24 brd 10.77.0.255 scope global eth0\n       valid_lft forever preferred_lft forever"
	var loopback := "1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 state UNKNOWN group default\n    inet 127.0.0.1/8 scope host lo"
	return eth0 if single else loopback + "\n" + eth0

func _lab_address_for(host: String) -> String:
	var normalized := host.to_lower()
	for device in LAB_DEVICES:
		if normalized == str(device.host).to_lower() or normalized == str(device.address):
			return str(device.address)
	match host.to_lower():
		"gateway.local", "10.77.0.1": return "10.77.0.1"
		"archive.local", "archive.hackeroot.local", "10.77.0.61": return "10.77.0.61"
		"nexus", "nexus.local", "nexus.hackeroot.local", "10.77.0.62": return "10.77.0.62"
		"kali.local", "10.77.0.20": return "10.77.0.20"
		"academy.local", "academy.hackeroot.local", "target.local", "scanme.hackeroot.local", "10.77.0.60": return "10.77.0.60"
		_: return "10.77.0.60"

func _simulate_ping(host: String, address: String, latency: int, count: int = 1) -> String:
	var replies: Array[String] = []
	for sequence in range(count):
		replies.append("64 bytes from %s: icmp_seq=%d ttl=64 time=%d ms" % [address, sequence + 1, latency])
		if capture_active:
			packet_events.append({"protocol":"ICMP", "src":"10.77.0.20", "dst":address, "size":64})
			packet_events.append({"protocol":"ICMP", "src":address, "dst":"10.77.0.20", "size":64})
	return "PING %s (%s) 56(84) bytes of data.\n%s\n\n--- %s ping statistics ---\n%d packets transmitted, %d received, 0%% packet loss" % [host, address, "\n".join(replies), host, count, count]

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
	_button(page_box,"CLOSE BROWSER",func(): _show_app("terminal"))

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
	_label(column,"kali  •  Linux 6.6.0-game  •  x86_64  •  eth0 10.77.0.20",12,Color("#8198aa"))

func _render_settings(column: VBoxContainer) -> void:
	_label(column,"KALI SETTINGS  /  USER SESSION",13,Color("#6aaee5"))
	_label(column,"Settings",29,Color("#eef6fc"))
	for pair in [["User","%s@kali" % _terminal_user()],["Shell","zsh-style Kali training shell"],["Network","eth0 · 10.77.0.20/24"],["Session","Private simulated lab"]]:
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
	_label(column, "NETWORK LAB  /  FICTIONAL PRIVATE NETWORK FABRIC", 13, Color("#57dec0"))
	_label(column, "Network architecture", 29, Color("#eef6fc"))
	_label(column,"Six segmented virtual networks • stateful edge policy • routed core • simulated Ethernet links",14,Color("#a9bfd0"))
	_label(column,"VIRTUAL NETWORKS  /  VLAN PLAN",13,Color("#6aaee5"))
	for network in LAB_NETWORKS:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",_panel_style(Color("#101b2a"),Color("#28516a")))
		column.add_child(card)
		var details := _vbox(card,4)
		_label(details,"VLAN %03d  ·  %s  ·  %s  ·  GW %s" % [int(network.vlan),network.name,network.cidr,network.gateway],14,Color("#e0e9ef"))
		_label(details,str(network.purpose),12,Color("#8fa8bb"))
	_label(column,"TOPOLOGY LINKS  /  802.1Q + ROUTING",13,Color("#6aaee5"))
	var link_card := PanelContainer.new()
	link_card.add_theme_stylebox_override("panel",_panel_style(Color("#0c1723"),Color("#203b50")))
	column.add_child(link_card)
	var links_box := _vbox(link_card,7)
	for link in LAB_LINKS:
		_label(links_box,"%s  ──[%s]──  %s" % [link.from,link.label,link.to],13,Color("#a5d7d3"))
	_label(column,"DEVICE INVENTORY  /  IP + MAC + SERVICES",13,Color("#6aaee5"))
	for device in LAB_DEVICES:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",_panel_style(Color("#101b2a"),Color("#294257")))
		column.add_child(card)
		var details := _vbox(card,5)
		_label(details,"%s  ·  %s  ·  %s" % [device.name,device.kind,device.zone],14,Color("#e6f1f8"))
		_label(details,"%s  /  %s  /  VLAN %02d  /  %s" % [device.host,device.address,device.vlan,device.mac],12,Color("#85cfc2"))
		_label(details,"%s  ·  %s" % [device.role,device.links],12,Color("#9eb0c0"))
		var interfaces: Array = device.get("interfaces",[])
		for interface_info in interfaces:
			_label(details,"%s  %s  ·  MAC %s  ·  VLAN %02d" % [interface_info.name,interface_info.address,interface_info.mac,interface_info.vlan],11,Color("#8bb7e0"))
		var services: Array = device.get("services",[])
		var service_text := "No inbound services advertised"
		if not services.is_empty():
			var service_names: Array[String] = []
			for service in services:
				service_names.append("%d/%s %s" % [service.port,service.name,service.version])
			service_text = "Services: " + "  ·  ".join(service_names)
		_label(details,service_text,11,Color("#c1cbd4"))
	_label(column,"EDGE FIREWALL POLICY  /  DEFAULT DENY BETWEEN TRUST ZONES",13,Color("#6aaee5"))
	var policy_card := PanelContainer.new()
	policy_card.add_theme_stylebox_override("panel",_panel_style(Color("#0c1723"),Color("#513e40")))
	column.add_child(policy_card)
	var policy_rows := _vbox(policy_card,7)
	for rule in LAB_FIREWALL_POLICY:
		var action_color := Color("#83e6b0") if rule.action == "ALLOW" else Color("#ff9c8e")
		_label(policy_rows,"%s  %s  →  %s  /  %s" % [rule.action,rule.source,rule.destination,rule.service],12,action_color)
	_label(column,"PROTOCOLS  /  Ethernet II, ARP, IPv4, ICMP, TCP, UDP, DNS, DHCP, NTP, SSH, HTTP, HTTPS/TLS, MySQL, SNMPv3, syslog, 802.1Q, static routing",13,Color("#9eb0c0"))
	_label(column,"Traffic is generated by this fictional, isolated training simulator. The WAN range is documentation-only; device services, packets and scan responses are simulated.",12,Color("#829aab"))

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
	if not is_instance_valid(terminal_output): return
	var trimmed_history := terminal_lines.size() > 100
	while terminal_lines.size() > 100:
		terminal_lines.pop_front()
	if trimmed_history:
		# Keep the rendered RichTextLabel bounded too; otherwise long sessions
		# slowly make every append and scroll more expensive.
		terminal_output.text = "\n\n".join(terminal_lines)
	else:
		terminal_output.append_text("\n\n" + text)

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
		world_camera.cull_mask = 0
		_show_app("terminal")
		player.set_active(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func open_workstation(app: String = "terminal") -> void:
	_open_workstation()
	_show_app(app)

func _close_workstation() -> void:
	desktop.visible = false
	world_ui.visible = true
	world_camera.cull_mask = gameplay_camera_cull_mask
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
	world_camera.cull_mask = gameplay_camera_cull_mask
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
	read_field_notes.clear()
	learning_xp = 0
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
	_poll_wsl_threads()
	if not is_instance_valid(player) or not is_instance_valid(interaction_label):
		return
	_update_3d_world(_delta)
	var player_ground := Vector2(player.global_position.x,player.global_position.z)
	var near_mentor := player_ground.distance_to(Vector2(2.8,-1.8)) < 2.7
	var near_console := player_ground.distance_to(Vector2(-3.2,-5.6)) < 2.7
	var note_day := _nearest_field_note()
	if note_day > 0 and player.active and not desktop.visible:
		if note_day > campaign_day:
			interaction_label.text = "[E]  SEALED FIELD NOTES  /  COMPLETE DAY %02d FIRST" % campaign_day
		elif note_day == campaign_day and not read_field_notes.has(note_day):
			interaction_label.text = "[E]  OPTIONAL BEGINNER NOTES  /  DAY %02d" % note_day
		else:
			interaction_label.text = "[E]  OPTIONAL DAY %02d FIELD NOTES" % note_day
	elif near_mentor and player.active and not desktop.visible:
		interaction_label.text = "[E]  TALK TO MARA"
	elif near_console and player.active and not desktop.visible:
		interaction_label.text = "[E]  ACCESS VIRTUAL WORKSTATION"
	else:
		interaction_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not desktop.visible and player.active:
		var note_day := _nearest_field_note()
		var player_ground := Vector2(player.global_position.x,player.global_position.z)
		if note_day > 0:
			_open_field_note(note_day)
		elif player_ground.distance_to(Vector2(2.8,-1.8)) < 2.7:
			_open_dialogue()
		elif player_ground.distance_to(Vector2(-3.2,-5.6)) < 2.7:
			_open_workstation()
	elif event.is_action_pressed("pause_menu"):
		if field_note_panel.visible:
			_close_field_note()
		elif dialogue_panel.visible:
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
		"read_field_notes": read_field_notes,
		"learning_xp": learning_xp,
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
	campaign_day = clampi(int(parsed.get("campaign_day", 1)), 1, 11)
	read_field_notes.clear()
	for note_day in parsed.get("read_field_notes", []):
		var saved_day := int(note_day)
		if saved_day >= 1 and saved_day <= campaign_day and saved_day <= 10 and not read_field_notes.has(saved_day):
			read_field_notes.append(saved_day)
	learning_xp = maxi(0,int(parsed.get("learning_xp",0)))
	files = parsed.get("files", {}) if typeof(parsed.get("files", {})) == TYPE_DICTIONARY else {}
	capture_active = bool(parsed.get("capture_active", false))
	packet_events.clear()
	for packet in parsed.get("packet_events", []):
		if typeof(packet) == TYPE_DICTIONARY and packet.has("src") and packet.has("dst"):
			packet_events.append(packet)
	var saved_position: Array = parsed.get("position", [0,0.1,8])
	if int(parsed.get("version",1)) == 2 and saved_position.size() == 3:
		player.position = Vector3(clampf(float(saved_position[0]),-WORLD_X_LIMIT,WORLD_X_LIMIT),maxf(float(saved_position[1]),0.1),clampf(float(saved_position[2]),WORLD_Z_MIN,WORLD_Z_MAX))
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
