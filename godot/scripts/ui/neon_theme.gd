extends Node
## Restyles the campaign's existing controls as a compact dark network console.

var _canvas: CanvasLayer
var _branding_clock := 0.0

func _ready() -> void:
	process_priority = 200
	call_deferred("_apply_theme")

func _process(delta: float) -> void:
	_branding_clock += delta
	if _branding_clock >= 0.3:
		_branding_clock = 0.0
		_replace_legacy_copy()

func _apply_theme() -> void:
	_canvas = get_parent().get_node_or_null("CanvasLayer") as CanvasLayer
	if not is_instance_valid(_canvas):
		return
	for panel in _canvas.find_children("*", "PanelContainer", true, false):
		(panel as PanelContainer).add_theme_stylebox_override("panel", _panel_style())
	for button in _canvas.find_children("*", "Button", true, false):
		var control := button as Button
		control.add_theme_color_override("font_color", Color("#d3eaf7"))
		control.add_theme_color_override("font_hover_color", Color("#f0ffff"))
		control.add_theme_color_override("font_pressed_color", Color("#52e8ff"))
		control.add_theme_stylebox_override("normal", _button_style(Color("#101c32"), Color("#28647e")))
		control.add_theme_stylebox_override("hover", _button_style(Color("#172b48"), Color("#52e8ff")))
		control.add_theme_stylebox_override("pressed", _button_style(Color("#0b2133"), Color("#ff65c8")))
		control.add_theme_stylebox_override("disabled", _button_style(Color("#0d1727"), Color("#283248")))
	for field in _canvas.find_children("*", "LineEdit", true, false):
		var line := field as LineEdit
		line.add_theme_color_override("font_color", Color("#d9edf7"))
		line.add_theme_color_override("caret_color", Color("#52e8ff"))
		line.add_theme_stylebox_override("normal", _button_style(Color("#071221"), Color("#27647d")))
		line.add_theme_stylebox_override("focus", _button_style(Color("#0b1728"), Color("#52e8ff")))
	for option in _canvas.find_children("*", "OptionButton", true, false):
		var choice := option as OptionButton
		choice.add_theme_stylebox_override("normal", _button_style(Color("#0d1a2c"), Color("#29435e")))
		choice.add_theme_stylebox_override("hover", _button_style(Color("#142641"), Color("#52e8ff")))
	_add_cyberpunk_grade()
	_style_title_screen()
	var scanlines := ColorRect.new()
	scanlines.name = "NeonScanlineOverlay"
	scanlines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scanlines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scanlines.color = Color.WHITE
	scanlines.z_index = 100
	var scan_material := ShaderMaterial.new()
	scan_material.shader = load("res://scripts/ui/neon_scanlines.gdshader") as Shader
	scanlines.material = scan_material
	_canvas.add_child(scanlines)
	_add_reference_hud()
	_replace_legacy_copy()

func _add_cyberpunk_grade() -> void:
	var grade := ColorRect.new()
	grade.name = "CyberpunkNightGrade"
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade.z_index = -100
	var shader_material := ShaderMaterial.new()
	shader_material.shader = load("res://scripts/ui/neon_grade.gdshader") as Shader
	grade.material = shader_material
	_canvas.add_child(grade)
	_canvas.move_child(grade, 0)

func _style_title_screen() -> void:
	var root := get_parent()
	var menu := root.get("menu_screen") as Control
	if not is_instance_valid(menu):
		return
	var cards := menu.find_children("*", "PanelContainer", true, false)
	if cards.is_empty():
		return
	var card := cards[0] as PanelContainer
	card.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	card.offset_left = 38
	card.offset_top = 158
	card.offset_right = 488
	card.offset_bottom = 562
	card.custom_minimum_size = Vector2(450, 404)
	card.clip_contents = true
	for label_node in card.find_children("*", "Label", true, false):
		var title := label_node as Label
		if title.text == "HACKER ROOT":
			title.add_theme_color_override("font_color", Color("#47eaff"))
			title.add_theme_font_size_override("font_size", 44)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.052, 0.105, 0.90)
	style.border_color = Color("#2c839b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0.0,0.0,0.0,0.46)
	style.shadow_size = 8
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _replace_legacy_copy() -> void:
	var root := get_parent()
	for node in root.find_children("*", "Label", true, false):
		var label := node as Label
		if label.text.contains("NEON HARBOR"):
			label.text = label.text.replace("NEON HARBOR", "HALDEN PLAZA")
		if label.text == "James":
			label.text = "Mara"
		elif label.text.contains("MIRA"):
			label.text = label.text.replace("MIRA", "MARA")
		elif label.text.contains("James"):
			label.text = label.text.replace("James", "Mara")

func _add_reference_hud() -> void:
	var root := get_parent()
	var world_ui := root.get("world_ui") as Control
	if not is_instance_valid(world_ui):
		return
	for child in world_ui.get_children():
		if child is PanelContainer:
			child.visible = false
		elif child is Label and (child as Label).text.begins_with("WASD move"):
			child.visible = false
	var interaction := root.get("interaction_label") as Label
	if is_instance_valid(interaction):
		interaction.add_theme_color_override("font_color", Color("#9ff9ff"))
		interaction.add_theme_font_size_override("font_size", 20)
		interaction.add_theme_color_override("font_shadow_color", Color("#07111f"))
		interaction.add_theme_constant_override("shadow_offset_x", 2)
		interaction.add_theme_constant_override("shadow_offset_y", 2)
	_add_profile_card(world_ui, root)
	_add_mission_card(world_ui, root)
	_add_minimap(world_ui)
	_add_link_banner(world_ui)
	_add_shortcut_row(world_ui)

func _add_profile_card(parent: Control, root: Node) -> void:
	var panel := PanelContainer.new()
	panel.name = "OperatorProfileCard"
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(348, 116)
	panel.size = panel.custom_minimum_size
	panel.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var portrait_container := SubViewportContainer.new()
	portrait_container.name = "OperatorPortraitFrame"
	portrait_container.custom_minimum_size = Vector2(68, 88)
	portrait_container.stretch = true
	row.add_child(portrait_container)
	var portrait_view := SubViewport.new()
	portrait_view.name = "OperatorPortraitRender"
	portrait_view.size = Vector2i(128, 128)
	portrait_view.own_world_3d = true
	portrait_view.transparent_bg = false
	portrait_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	portrait_container.add_child(portrait_view)
	var portrait_world := Node3D.new()
	portrait_view.add_child(portrait_world)
	var portrait_environment := WorldEnvironment.new()
	var portrait_env := Environment.new()
	portrait_env.background_mode = Environment.BG_COLOR
	portrait_env.background_color = Color("#0b1424")
	portrait_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	portrait_env.ambient_light_color = Color("#c6d9ff")
	portrait_env.ambient_light_energy = 0.72
	portrait_environment.environment = portrait_env
	portrait_world.add_child(portrait_environment)
	var portrait_model := CyberCharacter.new()
	portrait_model.name = "PortraitOperator"
	portrait_model.archetype = "operator"
	portrait_world.add_child(portrait_model)
	var portrait_key := DirectionalLight3D.new()
	portrait_key.rotation_degrees = Vector3(-28, 32, 0)
	portrait_key.light_color = Color("#c8f2ff")
	portrait_key.light_energy = 1.55
	portrait_world.add_child(portrait_key)
	var portrait_fill := OmniLight3D.new()
	portrait_fill.position = Vector3(-1.3, 1.85, -1.1)
	portrait_fill.light_color = Color("#ff7d42")
	portrait_fill.light_energy = 1.35
	portrait_fill.omni_range = 4.0
	portrait_fill.shadow_enabled = false
	portrait_world.add_child(portrait_fill)
	var portrait_camera := Camera3D.new()
	portrait_camera.position = Vector3(0.24, 1.54, -2.15)
	portrait_camera.fov = 26
	portrait_camera.current = true
	portrait_world.add_child(portrait_camera)
	portrait_camera.look_at(Vector3(0.0, 1.40, 0.0), Vector3.UP)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 3)
	row.add_child(column)
	var name_label := Label.new()
	var callsign := str(root.get("profile_name"))
	name_label.text = callsign if not callsign.is_empty() else "HackerRoot"
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.add_theme_color_override("font_color", Color("#eef8ff"))
	column.add_child(name_label)
	var level := Label.new()
	level.text = "LV. 1   //   HALDEN OPERATIVE"
	level.add_theme_font_size_override("font_size", 10)
	level.add_theme_color_override("font_color", Color("#9cb8cf"))
	column.add_child(level)
	_add_meter(column, "♥  100 / 100", 100.0, Color("#ff5b67"))
	_add_meter(column, "ϟ  80 / 100", 80.0, Color("#31d8f3"))

func _add_meter(parent: VBoxContainer, text: String, amount: float, tint: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	parent.add_child(row)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = 76
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("#e9f6ff"))
	row.add_child(label)
	var meter := ProgressBar.new()
	meter.custom_minimum_size = Vector2(145, 10)
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.value = amount
	meter.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#0b172a")
	background.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(4)
	meter.add_theme_stylebox_override("background", background)
	meter.add_theme_stylebox_override("fill", fill)
	row.add_child(meter)

func _add_mission_card(parent: Control, root: Node) -> void:
	var panel := PanelContainer.new()
	panel.name = "ActiveMissionCard"
	panel.position = Vector2(744, 18)
	panel.custom_minimum_size = Vector2(365, 138)
	panel.size = panel.custom_minimum_size
	panel.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)
	var kicker := Label.new()
	kicker.text = "◆  MAIN QUEST   /   DAY 01"
	kicker.add_theme_font_size_override("font_size", 11)
	kicker.add_theme_color_override("font_color", Color("#ffd044"))
	column.add_child(kicker)
	var title := Label.new()
	title.text = "FIRST CONTACT"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color("#f3f8ff"))
	column.add_child(title)
	var objective := Label.new()
	objective.text = "□  Talk to Mara\n□  Access the network console"
	objective.add_theme_font_size_override("font_size", 12)
	objective.add_theme_color_override("font_color", Color("#bfd1e1"))
	column.add_child(objective)
	var brief := Button.new()
	brief.text = "VIEW MISSION BRIEF  ·  E"
	brief.custom_minimum_size.y = 30
	brief.add_theme_font_size_override("font_size", 11)
	brief.add_theme_color_override("font_color", Color("#e8f8ff"))
	brief.add_theme_stylebox_override("normal", _button_style(Color("#10253a"), Color("#36b5d0")))
	brief.add_theme_stylebox_override("hover", _button_style(Color("#183854"), Color("#70efff")))
	brief.pressed.connect(Callable(root, "open_workstation").bind("mission"))
	column.add_child(brief)

func _add_minimap(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.name = "PlazaMinimap"
	panel.position = Vector2(1120, 18)
	panel.custom_minimum_size = Vector2(138, 138)
	panel.size = panel.custom_minimum_size
	panel.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(panel)
	var image := TextureRect.new()
	image.texture = load("res://assets/ui/plaza_minimap.png") as Texture2D
	image.custom_minimum_size = Vector2(112, 112)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_child(image)

func _add_link_banner(parent: Control) -> void:
	var banner := PanelContainer.new()
	banner.name = "AcademyLinkBanner"
	banner.position = Vector2(382, 18)
	banner.custom_minimum_size = Vector2(350, 44)
	banner.size = banner.custom_minimum_size
	banner.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(banner)
	var label := Label.new()
	label.text = "◉  HALDEN UPLINK — FIRST CONTACT"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#f5d352"))
	banner.add_child(label)

func _add_shortcut_row(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.name = "GameplayShortcuts"
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	row.offset_left = -274
	row.offset_top = -92
	row.offset_right = -20
	row.offset_bottom = -16
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	_add_shortcut(row, "⇧", "SHIFT", Color("#5bdfff"))
	_add_shortcut(row, "◇", "E  TALK", Color("#ffc94f"))
	_add_shortcut(row, "↗", "SPACE", Color("#bd8cff"))

func _add_shortcut(parent: HBoxContainer, icon: String, key: String, tint: Color) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(78, 70)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.055, 0.11, 0.92)
	style.border_color = Color(tint.r, tint.g, tint.b, 0.92)
	style.set_border_width_all(2)
	style.set_corner_radius_all(28)
	style.shadow_color = Color(tint.r, tint.g, tint.b, 0.28)
	style.shadow_size = 7
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	panel.add_child(column)
	var symbol := Label.new()
	symbol.text = icon
	symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	symbol.add_theme_font_size_override("font_size", 23)
	symbol.add_theme_color_override("font_color", Color("#eafaff"))
	column.add_child(symbol)
	var key_label := Label.new()
	key_label.text = key
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_label.add_theme_font_size_override("font_size", 9)
	key_label.add_theme_color_override("font_color", tint)
	column.add_child(key_label)

func _add_chip(parent: HBoxContainer, text: String, tint: Color) -> void:
	var chip := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(tint.r,tint.g,tint.b,0.08)
	style.border_color = Color(tint.r,tint.g,tint.b,0.52)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel",style)
	parent.add_child(chip)
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color",tint)
	label.add_theme_font_size_override("font_size",9)
	chip.add_child(label)
