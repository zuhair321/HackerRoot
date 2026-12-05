extends Node
class_name KaliVmController

signal status_changed(message: String)
signal download_progress(received: int, total: int)
signal framebuffer_changed(texture: Texture2D)
signal vm_state_changed(running: bool)

const KALI_VERSION := "2026.3"
const VM_ARCHIVE_NAME := "kali-linux-2026.3-qemu-amd64.7z"
const VM_ARCHIVE_URL := "https://cdimage.kali.org/kali-2026.3/kali-linux-2026.3-qemu-amd64.7z"
const VM_ARCHIVE_SHA256 := "6a73c8496064cc5e6b26a82084b7a7e6d0aea92047e555af34a9208fd430bae8"
const VM_DISK_NAME := "kali-linux-2026.3-qemu-amd64.qcow2"
const VNC_HOST := "127.0.0.1"
const VNC_PORT := 5905
const LAB_NETWORK := "10.77.0.0/24"
const LAB_GATEWAY := "10.77.0.1"
const LAB_KALI_IP := "10.77.0.20"
const LAB_ACADEMY_IP := "10.77.0.60"
const LAB_FILES_IP := "10.77.0.61"
const LAB_HTTP_PORT := 5891
const LAB_SSH_PORT := 5892
const LAB_FILES_PORT := 5893

var http: HTTPRequest
var checksum_thread := Thread.new()
var qemu_pid := -1
var archive_path := ""
var disk_path := ""
var qemu_executable := ""
var extractor_executable := ""
var extract_pid := -1
var rfb := StreamPeerTCP.new()
var lab_servers: Dictionary = {}
var lab_connections: Array[Dictionary] = []
var rfb_state := "disconnected"
var rfb_buffer := PackedByteArray()
var rfb_update_state := "message"
var rfb_rectangles_left := 0
var rfb_rect := Rect2i()
var rfb_width := 0
var rfb_height := 0
var rfb_image: Image
var rfb_texture: ImageTexture
var rfb_request_clock := 0.0
var rfb_connect_clock := 0.0
var rfb_connect_attempts := 0
var rfb_mouse_mask := 0
var is_downloading := false
var is_verifying := false
var is_extracting := false
var vm_running := false
var stop_requested := false
var progress_clock := 0.0
var archive_checked := false
var archive_verified_cache := false

func _ready() -> void:
	var data_dir := OS.get_user_data_dir().path_join("kali_vm")
	DirAccess.make_dir_recursive_absolute(data_dir)
	archive_path = data_dir.path_join(VM_ARCHIVE_NAME)
	disk_path = data_dir.path_join(VM_DISK_NAME)
	qemu_executable = "qemu-system-x86_64.exe" if OS.get_name() == "Windows" else "qemu-system-x86_64"
	extractor_executable = "7z.exe" if OS.get_name() == "Windows" else "7z"
	http = HTTPRequest.new()
	http.body_size_limit = -1
	http.download_chunk_size = 262144
	http.timeout = 0
	http.use_threads = true
	http.accept_gzip = false
	http.request_completed.connect(_on_vm_archive_download_completed)
	add_child(http)

func _exit_tree() -> void:
	if checksum_thread.is_started():
		checksum_thread.wait_to_finish()
	if vm_running and qemu_pid > 0:
		if OS.get_name() == "Windows":
			OS.execute("taskkill", ["/PID", str(qemu_pid), "/T"], [], false)
		else:
			OS.execute("kill", ["-TERM", str(qemu_pid)], [], false)
	if is_extracting and extract_pid > 0:
		if OS.get_name() == "Windows":
			OS.execute("taskkill", ["/PID", str(extract_pid), "/T"], [], false)
		else:
			OS.execute("kill", ["-TERM", str(extract_pid)], [], false)
	_stop_lab_network()

func _process(delta: float) -> void:
	_process_lab_network()
	if is_verifying and not checksum_thread.is_alive():
		var checksum := str(checksum_thread.wait_to_finish()).to_lower()
		is_verifying = false
		_finish_archive_verification(checksum)
	if is_extracting and extract_pid > 0 and not OS.is_process_running(extract_pid):
		is_extracting = false
		extract_pid = -1
		if has_vm_disk():
			status_changed.emit("Prebuilt Kali desktop is ready. Use kali / kali to sign in.")
		else:
			status_changed.emit("Could not unpack the Kali VM. Install 7-Zip and try again.")
	if is_downloading:
		progress_clock += delta
		if progress_clock >= 0.4:
			progress_clock = 0.0
			download_progress.emit(http.get_downloaded_bytes(), http.get_body_size())
	if rfb_state != "disconnected":
		_poll_rfb(delta)
	if vm_running and qemu_pid > 0 and not OS.is_process_running(qemu_pid):
		vm_running = false
		stop_requested = false
		qemu_pid = -1
		_close_rfb()
		_stop_lab_network()
		vm_state_changed.emit(false)
		status_changed.emit("Kali VM stopped.")
	elif vm_running and not stop_requested and rfb_state == "disconnected":
		rfb_connect_clock += delta
		if rfb_connect_clock >= 0.35:
			rfb_connect_clock = 0.0
			rfb_connect_attempts += 1
			if rfb_connect_attempts > 120:
				status_changed.emit("Kali is running, but its local display link did not respond. Stop the VM and try again.")
				rfb_connect_attempts = 0
			else:
				rfb.disconnect_from_host()
				if rfb.connect_to_host(VNC_HOST, VNC_PORT) == OK:
					rfb_state = "connecting"

func qemu_available() -> bool:
	var output: Array = []
	return OS.execute(qemu_executable, ["--version"], output, false) == 0

func has_verified_archive() -> bool:
	if archive_checked:
		return archive_verified_cache
	archive_checked = true
	if FileAccess.file_exists(archive_path):
		archive_verified_cache = FileAccess.get_sha256(archive_path).to_lower() == VM_ARCHIVE_SHA256
	return archive_verified_cache

func has_vm_disk() -> bool:
	return FileAccess.file_exists(disk_path)

func extractor_available() -> bool:
	var output: Array = []
	return OS.execute(extractor_executable, ["--help"], output, false) == 0

func download_kali_vm() -> void:
	if is_downloading or is_verifying or is_extracting:
		return
	if has_vm_disk():
		status_changed.emit("The prebuilt Kali desktop is already ready.")
		return
	if not qemu_available():
		status_changed.emit("QEMU is required to run Kali. Install it before downloading the VM image.")
		return
	if not extractor_available():
		status_changed.emit("7-Zip is required to unpack the official Kali VM archive.")
		return
	var request_path := archive_path + ".part"
	if FileAccess.file_exists(request_path):
		DirAccess.remove_absolute(request_path)
	http.download_file = request_path
	var result := http.request(VM_ARCHIVE_URL)
	if result != OK:
		http.download_file = ""
		status_changed.emit("Could not start the download (%s). Check the connection and try again." % error_string(result))
		return
	is_downloading = true
	progress_clock = 0.0
	status_changed.emit("Downloading the official prebuilt Kali VM archive…")

func _on_vm_archive_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	is_downloading = false
	http.download_file = ""
	var partial_path := archive_path + ".part"
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		if FileAccess.file_exists(partial_path):
			DirAccess.remove_absolute(partial_path)
		status_changed.emit("Kali VM download failed (HTTP %d, result %d). You can retry it." % [response_code, result])
		return
	status_changed.emit("Checking the official Kali VM archive checksum…")
	var thread_result := checksum_thread.start(Callable(self, "_hash_file").bind(partial_path))
	if thread_result != OK:
		DirAccess.remove_absolute(partial_path)
		status_changed.emit("Could not start the VM integrity check (%s)." % error_string(thread_result))
		return
	is_verifying = true
	status_changed.emit("Checking the official Kali VM archive checksum…")

func _hash_file(path: String) -> String:
	return FileAccess.get_sha256(path).to_lower()

func _finish_archive_verification(checksum: String) -> void:
	var partial_path := archive_path + ".part"
	if checksum != VM_ARCHIVE_SHA256:
		archive_checked = true
		archive_verified_cache = false
		DirAccess.remove_absolute(partial_path)
		status_changed.emit("Kali archive checksum did not match the official value. The file was discarded.")
		return
	if FileAccess.file_exists(archive_path):
		DirAccess.remove_absolute(archive_path)
	var rename_result := DirAccess.rename_absolute(partial_path, archive_path)
	if rename_result != OK:
		status_changed.emit("Kali VM archive was verified but could not be saved (%s)." % error_string(rename_result))
		return
	archive_checked = true
	archive_verified_cache = true
	status_changed.emit("Kali VM archive downloaded and verified. Unpacking the ready-to-run disk…")
	var data_dir := OS.get_user_data_dir().path_join("kali_vm")
	extract_pid = OS.create_process(extractor_executable, ["x", "-y", "-o%s" % data_dir, archive_path], false)
	if extract_pid <= 0:
		status_changed.emit("Could not start 7-Zip to unpack Kali.")
		return
	is_extracting = true
	status_changed.emit("Unpacking Kali’s ready-to-run virtual disk…")

func _start_vm() -> void:
	if vm_running or is_downloading or is_verifying or is_extracting:
		status_changed.emit("Kali is already running.")
		return
	if not qemu_available():
		status_changed.emit("QEMU/KVM was not found. Install QEMU on this computer to run the full operating system.")
		return
	if not has_vm_disk():
		status_changed.emit("Download and unpack the official Kali VM first.")
		return
	var accelerator := "kvm:tcg" if OS.get_name() == "Linux" else ("whpx:tcg" if OS.get_name() == "Windows" else "tcg")
	var args := PackedStringArray([
		"-name", "HackerRoot-Kali-Offline",
		"-machine", "q35,accel=%s" % accelerator,
		"-cpu", "max",
		"-smp", "2",
		"-m", "2048",
		"-device", "virtio-vga",
		"-device", "qemu-xhci",
		"-device", "usb-tablet",
		"-drive", "file=%s,if=virtio,format=qcow2" % disk_path,
		"-chardev", "socket,id=lab_http,host=127.0.0.1,port=%d,wait=off" % LAB_HTTP_PORT,
		"-chardev", "socket,id=lab_ssh,host=127.0.0.1,port=%d,wait=off" % LAB_SSH_PORT,
		"-chardev", "socket,id=lab_files,host=127.0.0.1,port=%d,wait=off" % LAB_FILES_PORT,
		"-display", "none",
		"-vnc", "%s:%d" % [VNC_HOST, VNC_PORT - 5900],
		"-nic", "user,id=labnet,model=e1000,restrict=on,net=%s,host=%s,dhcpstart=%s,guestfwd=tcp:%s:80-chardev:lab_http,guestfwd=tcp:%s:22-chardev:lab_ssh,guestfwd=tcp:%s:80-chardev:lab_files" % [LAB_NETWORK, LAB_GATEWAY, LAB_KALI_IP, LAB_ACADEMY_IP, LAB_ACADEMY_IP, LAB_FILES_IP],
		"-no-user-config"
	])
	args.append_array(["-boot", "order=c"])
	if not _start_lab_network():
		return
	var output: Array = []
	qemu_pid = OS.create_process(qemu_executable, args, false)
	if qemu_pid <= 0:
		_stop_lab_network()
		status_changed.emit("QEMU could not start. Verify the QEMU install and that KVM is enabled.")
		return
	vm_running = true
	stop_requested = false
	rfb_connect_attempts = 0
	rfb_connect_clock = 0.0
	vm_state_changed.emit(true)
	status_changed.emit("Starting Kali on the isolated game lab network. Internet and host LAN access are blocked.")

func boot_kali() -> void:
	_start_vm()

func _start_lab_network() -> bool:
	_stop_lab_network()
	var specifications := {
		"academy_http": LAB_HTTP_PORT,
		"academy_ssh": LAB_SSH_PORT,
		"files_http": LAB_FILES_PORT
	}
	for service_name in specifications:
		var listener := TCPServer.new()
		var result := listener.listen(specifications[service_name], "127.0.0.1")
		if result != OK:
			listener.stop()
			_stop_lab_network()
			status_changed.emit("Could not start the private game lab service on port %d." % specifications[service_name])
			return false
		lab_servers[service_name] = listener
	return true

func _stop_lab_network() -> void:
	for service_name in lab_servers:
		(lab_servers[service_name] as TCPServer).stop()
	lab_servers.clear()
	for connection in lab_connections:
		(connection.peer as StreamPeerTCP).disconnect_from_host()
	lab_connections.clear()

func _process_lab_network() -> void:
	for service_name in lab_servers:
		var listener: TCPServer = lab_servers[service_name]
		while listener.is_connection_available():
			var peer := listener.take_connection()
			peer.set_no_delay(true)
			var connection := {"peer": peer, "service": str(service_name), "replied": false}
			if service_name == "academy_ssh":
				peer.put_data("SSH-2.0-OpenSSH_9.2p1 Debian-2+deb12u3\r\n".to_utf8_buffer())
				connection.replied = true
			lab_connections.append(connection)
	var closed: Array[int] = []
	for index in range(lab_connections.size()):
		var connection: Dictionary = lab_connections[index]
		var peer: StreamPeerTCP = connection.peer
		peer.poll()
		if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			closed.append(index)
			continue
		var available := peer.get_available_bytes()
		if available <= 0:
			continue
		var request: Array = peer.get_data(available)
		if request[0] != OK or bool(connection.replied):
			continue
		var service_name := str(connection.service)
		var body := ""
		var server_name := "nginx/1.24 (HackerRoot lab)"
		if service_name == "academy_http":
			body = "<!doctype html><title>Halden Academy</title><h1>Halden Academy lab server</h1><p>Fictional training infrastructure.</p>"
		else:
			server_name = "HackerRoot Files/1.0"
			body = "<!doctype html><title>Archive Node</title><h1>Archive Node</h1><p>Fictional file server for the in-game network lab.</p>"
		var response := "HTTP/1.1 200 OK\r\nServer: %s\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" % [server_name, body.to_utf8_buffer().size(), body]
		peer.put_data(response.to_utf8_buffer())
		connection.replied = true
		lab_connections[index] = connection
	closed.reverse()
	for index in closed:
		(lab_connections[index].peer as StreamPeerTCP).disconnect_from_host()
		lab_connections.remove_at(index)

func stop_vm() -> void:
	if not vm_running:
		_close_rfb()
		return
	if OS.get_name() == "Windows":
		OS.execute("taskkill", ["/PID", str(qemu_pid), "/T"], [], false)
	else:
		OS.execute("kill", ["-TERM", str(qemu_pid)], [], false)
	stop_requested = true
	_close_rfb()
	status_changed.emit("Sending a shutdown signal to Kali…")

func _close_rfb() -> void:
	rfb.disconnect_from_host()
	rfb_state = "disconnected"
	rfb_buffer.clear()
	rfb_update_state = "message"
	rfb_image = null
	rfb_texture = null

func _poll_rfb(delta: float) -> void:
	rfb.poll()
	if rfb_state == "connecting":
		if rfb.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			rfb_state = "version"
			status_changed.emit("Kali is running. Connecting its desktop to this window…")
		elif rfb.get_status() == StreamPeerTCP.STATUS_ERROR or rfb.get_status() == StreamPeerTCP.STATUS_NONE:
			rfb.disconnect_from_host()
			rfb_state = "disconnected"
		return
	if rfb.get_status() == StreamPeerTCP.STATUS_ERROR or rfb.get_status() == StreamPeerTCP.STATUS_NONE:
		if rfb_state != "connecting" and rfb_state != "version":
			_close_rfb()
			status_changed.emit("The Kali display disconnected.")
		return
	var available := rfb.get_available_bytes()
	if available > 0:
		var data := rfb.get_data(available)
		if data[0] == OK:
			rfb_buffer.append_array(data[1])
	_process_rfb_buffer()
	rfb_request_clock += delta
	if rfb_state == "ready" and rfb_request_clock >= 0.08 and rfb_update_state == "message":
		rfb_request_clock = 0.0
		_send_framebuffer_request(true)

func _process_rfb_buffer() -> void:
	var progressed := true
	while progressed:
		progressed = false
		match rfb_state:
			"version":
				if rfb_buffer.size() >= 12:
					_take_rfb(12)
					rfb.put_data("RFB 003.008\n".to_ascii_buffer())
					rfb_state = "security_types"
					progressed = true
			"security_types":
				if rfb_buffer.size() >= 1:
					var count := int(rfb_buffer[0])
					if count == 0:
						_close_rfb()
						status_changed.emit("QEMU refused the local display connection.")
						return
					if rfb_buffer.size() >= count + 1:
						var types := _take_rfb(count + 1).slice(1)
						if not types.has(1):
							_close_rfb()
							status_changed.emit("QEMU offered an unsupported display authentication method.")
							return
					_send_bytes([1])
					rfb_state = "security_result"
					progressed = true
			"security_result":
				if rfb_buffer.size() >= 4:
					var result := _read_u32(rfb_buffer, 0)
					_take_rfb(4)
					if result != 0:
						_close_rfb()
						status_changed.emit("QEMU rejected the local display connection.")
						return
					_send_bytes([1])
					rfb_state = "server_init"
					progressed = true
			"server_init":
				if rfb_buffer.size() >= 24:
					var name_length := _read_u32(rfb_buffer, 20)
					if rfb_buffer.size() >= 24 + name_length:
						rfb_width = _read_u16(rfb_buffer, 0)
						rfb_height = _read_u16(rfb_buffer, 2)
						_take_rfb(24 + name_length)
						_setup_rfb_pixel_format()
						rfb_state = "ready"
						_send_framebuffer_request(false)
						status_changed.emit("Kali desktop connected inside the game.")
						progressed = true
			"ready":
				progressed = _process_server_message()

func _process_server_message() -> bool:
	if rfb_update_state == "message":
		if rfb_buffer.is_empty():
			return false
		var message_type := int(rfb_buffer[0])
		if message_type == 0:
			if rfb_buffer.size() < 4:
				return false
			rfb_rectangles_left = _read_u16(rfb_buffer, 2)
			_take_rfb(4)
			rfb_update_state = "rect_header"
			return true
		if message_type == 2:
			_take_rfb(1)
			return true
		if message_type == 3:
			if rfb_buffer.size() < 8:
				return false
			var cut_length := _read_u32(rfb_buffer, 4)
			if rfb_buffer.size() < 8 + cut_length:
				return false
			_take_rfb(8 + cut_length)
			return true
		_take_rfb(1)
		return true
	if rfb_update_state == "rect_header":
		if rfb_rectangles_left <= 0:
			rfb_update_state = "message"
			return true
		if rfb_buffer.size() < 12:
			return false
		rfb_rect = Rect2i(_read_u16(rfb_buffer, 0), _read_u16(rfb_buffer, 2), _read_u16(rfb_buffer, 4), _read_u16(rfb_buffer, 6))
		var encoding := _read_s32(rfb_buffer, 8)
		_take_rfb(12)
		rfb_rectangles_left -= 1
		if encoding == 0:
			rfb_update_state = "raw_pixels"
			return true
		if encoding == -223:
			rfb_width = rfb_rect.size.x
			rfb_height = rfb_rect.size.y
			_create_frame(rfb_width, rfb_height)
			rfb_update_state = "rect_header"
			return true
		rfb_update_state = "rect_header"
		return true
	if rfb_update_state == "raw_pixels":
		var pixel_count := rfb_rect.size.x * rfb_rect.size.y
		var pixel_bytes := pixel_count * 4
		if rfb_buffer.size() < pixel_bytes:
			return false
		var pixels := _take_rfb(pixel_bytes)
		_apply_pixels(pixels)
		rfb_update_state = "rect_header"
		return true
	return false

func _setup_rfb_pixel_format() -> void:
	# 32-bit little-endian RGB in R,G,B,padding byte order. The display shader
	# supplies opaque alpha, so no pixel-by-pixel color conversion is required.
	_send_bytes([0, 0, 0, 0, 32, 24, 0, 1, 0, 255, 0, 255, 0, 255, 0, 8, 16, 0, 0, 0])
	# Raw pixels plus DesktopSize updates. No compression library is required.
	_send_bytes([2, 0, 0, 2, 0, 0, 0, 0, 255, 255, 255, 33])

func _send_framebuffer_request(incremental: bool) -> void:
	if rfb_state != "ready":
		return
	_send_bytes([3, 1 if incremental else 0, 0, 0, 0, 0, (rfb_width >> 8) & 255, rfb_width & 255, (rfb_height >> 8) & 255, rfb_height & 255])
	rfb_update_state = "message"

func _create_frame(width: int, height: int) -> void:
	if width <= 0 or height <= 0 or width > 4096 or height > 2160:
		return
	rfb_image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	rfb_image.fill(Color.BLACK)
	if rfb_texture == null:
		rfb_texture = ImageTexture.create_from_image(rfb_image)
	else:
		rfb_texture.set_image(rfb_image)
	framebuffer_changed.emit(rfb_texture)

func _apply_pixels(pixels: PackedByteArray) -> void:
	if rfb_rect.size.x <= 0 or rfb_rect.size.y <= 0:
		return
	if rfb_image == null or rfb_image.get_width() != rfb_width or rfb_image.get_height() != rfb_height:
		_create_frame(rfb_width, rfb_height)
	var patch := Image.create_from_data(rfb_rect.size.x, rfb_rect.size.y, false, Image.FORMAT_RGBA8, pixels)
	rfb_image.blit_rect(patch, Rect2i(Vector2i.ZERO, rfb_rect.size), rfb_rect.position)
	if rfb_texture == null:
		rfb_texture = ImageTexture.create_from_image(rfb_image)
	else:
		rfb_texture.update(rfb_image)
	framebuffer_changed.emit(rfb_texture)

func _send_key(keysym: int, down: bool) -> void:
	_send_bytes([4, 1 if down else 0, 0, 0, (keysym >> 24) & 255, (keysym >> 16) & 255, (keysym >> 8) & 255, keysym & 255])

func send_key_event(event: InputEventKey) -> void:
	if rfb_state != "ready" or event.echo:
		return
	var keysym := _keysym_for_event(event)
	if keysym != 0:
		_send_key(keysym, event.pressed)

func _keysym_for_event(event: InputEventKey) -> int:
	match event.keycode:
		KEY_BACKSPACE: return 0xff08
		KEY_TAB: return 0xff09
		KEY_ENTER, KEY_KP_ENTER: return 0xff0d
		KEY_ESCAPE: return 0xff1b
		KEY_INSERT: return 0xff63
		KEY_DELETE: return 0xffff
		KEY_HOME: return 0xff50
		KEY_END: return 0xff57
		KEY_PAGEUP: return 0xff55
		KEY_PAGEDOWN: return 0xff56
		KEY_LEFT: return 0xff51
		KEY_UP: return 0xff52
		KEY_RIGHT: return 0xff53
		KEY_DOWN: return 0xff54
		KEY_SHIFT: return 0xffe1 if not event.shift_pressed else 0xffe2
		KEY_CTRL: return 0xffe3 if not event.shift_pressed else 0xffe4
		KEY_ALT: return 0xffe9 if not event.shift_pressed else 0xffea
		KEY_META: return 0xffeb if not event.shift_pressed else 0xffec
		KEY_F1: return 0xffbe
		KEY_F2: return 0xffbf
		KEY_F3: return 0xffc0
		KEY_F4: return 0xffc1
		KEY_F5: return 0xffc2
		KEY_F6: return 0xffc3
		KEY_F7: return 0xffc4
		KEY_F8: return 0xffc5
		KEY_F9: return 0xffc6
		KEY_F10: return 0xffc7
		KEY_F11: return 0xffc8
		KEY_F12: return 0xffc9
	if event.unicode > 0 and event.unicode <= 255:
		return event.unicode
	if event.unicode > 255:
		return 0x01000000 | event.unicode
	return 0

func send_pointer_event(position: Vector2, view_size: Vector2, event: InputEventMouse) -> void:
	if rfb_state != "ready" or rfb_width <= 0 or rfb_height <= 0:
		return
	var ratio := minf(view_size.x / float(rfb_width), view_size.y / float(rfb_height))
	var image_size := Vector2(rfb_width, rfb_height) * ratio
	var offset := (view_size - image_size) * 0.5
	var local := (position - offset) / ratio
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		var mask := 1 << (button.button_index - 1) if button.button_index <= 3 else 0
		if button.button_index <= 3:
			rfb_mouse_mask = rfb_mouse_mask | mask if button.pressed else rfb_mouse_mask & ~mask
		elif button.button_index == MOUSE_BUTTON_WHEEL_UP:
			rfb_mouse_mask |= 8
		elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rfb_mouse_mask |= 16
		_send_pointer(local)
		if button.button_index == MOUSE_BUTTON_WHEEL_UP or button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rfb_mouse_mask &= ~24
	elif event is InputEventMouseMotion:
		_send_pointer(local)

func _send_pointer(position: Vector2) -> void:
	var x := clampi(roundi(position.x), 0, rfb_width - 1)
	var y := clampi(roundi(position.y), 0, rfb_height - 1)
	_send_bytes([5, rfb_mouse_mask, (x >> 8) & 255, x & 255, (y >> 8) & 255, y & 255])

func _take_rfb(count: int) -> PackedByteArray:
	var result := rfb_buffer.slice(0, count)
	rfb_buffer = rfb_buffer.slice(count)
	return result

func _read_u16(data: PackedByteArray, offset: int) -> int:
	return (int(data[offset]) << 8) | int(data[offset + 1])

func _read_u32(data: PackedByteArray, offset: int) -> int:
	return (int(data[offset]) << 24) | (int(data[offset + 1]) << 16) | (int(data[offset + 2]) << 8) | int(data[offset + 3])

func _read_s32(data: PackedByteArray, offset: int) -> int:
	var value := _read_u32(data, offset)
	return value - 0x100000000 if value >= 0x80000000 else value

func _send_bytes(values: Array) -> void:
	var bytes := PackedByteArray()
	for value in values:
		bytes.append(int(value) & 255)
	if rfb.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		rfb.put_data(bytes)
