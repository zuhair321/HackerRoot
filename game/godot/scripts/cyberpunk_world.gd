extends Node3D

@export var grid_size: int = 50
@export var grid_spacing: float = 2.0
@export var neon_color: Color = Color(0.0, 1.0, 1.0, 0.3)

var grid: MeshInstance3D
var ground: MeshInstance3D
var lights: Array = []

func _ready():
	_build_ground()
	_build_grid()
	_build_lighting()

func _build_ground():
	ground = MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(grid_size * 2, grid_size * 2)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.05, 0.08)
	mat.emission = Color(0.0, 0.1, 0.15)
	mat.emission_strength = 0.5
	ground.material_override = mat
	add_child(ground)

func _build_grid():
	grid = MeshInstance3D.new()
	var surface = ArrayMesh.new()
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_LINES)
	for i in range(grid_size + 1):
		var pos = i * grid_spacing - grid_size * grid_spacing / 2
		tool.set_color(neon_color)
		tool.add_vertex(Vector3(pos, 0, -grid_size * grid_spacing / 2))
		tool.add_vertex(Vector3(pos, 0, grid_size * grid_spacing / 2))
		tool.add_vertex(Vector3(-grid_size * grid_spacing / 2, 0, pos))
		tool.add_vertex(Vector3(grid_size * grid_spacing / 2, 0, pos))
	tool.commit(surface)
	grid.mesh = surface
	var mat = ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 neon_color : source_color;
void fragment() {
	ALBEDO = neon_color.rgb;
	ALPHA = neon_color.a;
}
"""
	grid.material_override = mat
	add_child(grid)

func _build_lighting():
	var dir_light = DirectionalLight3D.new()
	dir_light.rotation = Quaternion(Vector3(1, 0, 0), -0.8) * Quaternion(Vector3(0, 1, 0), -0.5)
	dir_light.color = Color(1, 0.9, 0.8)
	dir_light.energy = 1.5
	add_child(dir_light)

	var ambient = WorldEnvironment.new()
	var env = Environment.new()
	env.background_color = Color(0.02, 0.02, 0.04)
	env.ambient_light_color = Color(0.1, 0.1, 0.15)
	ambient.environment = env
	add_child(ambient)

func set_neon_color(color: Color):
	neon_color = color
	if grid and grid.material_override:
		grid.material_override.set_shader_parameter("neon_color", color)
