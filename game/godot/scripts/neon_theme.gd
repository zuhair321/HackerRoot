extends Control

@export var accent_color: Color = Color(0.0, 1.0, 1.0)
@export var panel_color: Color = Color(0.05, 0.05, 0.08, 0.95)
@export var font_size: int = 14

var terminal_lines: Array = []
var max_lines: int = 100
var label: Label

func _ready():
	label = get_node_or_null("%TerminalLabel")
	if not label:
		label = Label.new()
		label.name = "TerminalLabel"
		add_child(label)
	label.autowrap = true
	label.horizontal_alignment = HorizontalAlignment.LEFT
	label.vertical_alignment = VerticalAlignment.TOP

	var theme = Theme.new()
	var font = Font.new()
	theme.set_font("font", "Label", font)
	label.theme = theme

func add_line(text: str):
	terminal_lines.push_back(text)
	if terminal_lines.size() > max_lines:
		terminal_lines.pop_front()
	_update_label()

func _update_label():
	var display = terminal_lines.join("\n")
	label.text = display

func clear():
	terminal_lines.clear()
	_update_label()

func set_accent_color(color: Color):
	accent_color = color
	var theme = Theme.new()
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = panel_color
	style_box.border_width = Vector2(1, 1)
	style_box.border_color = accent_color
	theme.set_style_box("panel", "Control", style_box)
	var label_control = get_node_or_null("%TerminalLabel")
	if label_control:
		label_control.theme = theme
		var font_color = theme.get_font_color("font", "Label")
		font_color = accent_color
