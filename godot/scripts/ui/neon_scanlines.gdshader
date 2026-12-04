shader_type canvas_item;

void fragment() {
	float band = fract(UV.y * 180.0);
	float scanline = step(0.985, band);
	COLOR = vec4(0.08, 0.38, 0.55, scanline * 0.045);
}
