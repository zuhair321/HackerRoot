shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float bloom_strength : hint_range(0.0, 1.0) = 0.28;
uniform float bloom_threshold : hint_range(0.4, 1.0) = 0.68;
uniform float contrast_boost : hint_range(0.9, 1.4) = 1.12;
uniform float saturation_boost : hint_range(0.9, 1.5) = 1.18;
uniform float vignette_strength : hint_range(0.0, 0.5) = 0.18;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * 2.5;
	vec3 src = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;

	// Soft 8-tap bloom halo around bright neon emitters without muddying darks.
	vec3 bloom = vec3(0.0);
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2( px.x,  0.0), 0.0).rgb - vec3(bloom_threshold), vec3(0.0));
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2(-px.x,  0.0), 0.0).rgb - vec3(bloom_threshold), vec3(0.0));
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2( 0.0,  px.y), 0.0).rgb - vec3(bloom_threshold), vec3(0.0));
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2( 0.0, -px.y), 0.0).rgb - vec3(bloom_threshold), vec3(0.0));
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2( px.x,  px.y) * 1.4, 0.0).rgb - vec3(bloom_threshold), vec3(0.0)) * 0.65;
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2(-px.x,  px.y) * 1.4, 0.0).rgb - vec3(bloom_threshold), vec3(0.0)) * 0.65;
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2( px.x, -px.y) * 1.4, 0.0).rgb - vec3(bloom_threshold), vec3(0.0)) * 0.65;
	bloom += max(textureLod(screen_texture, SCREEN_UV + vec2(-px.x, -px.y) * 1.4, 0.0).rgb - vec3(bloom_threshold), vec3(0.0)) * 0.65;
	bloom /= 6.6;

	// Gentle cool-indigo split tone in deep shadows only; preserve warm amber & orange highlights.
	float lum = dot(src, vec3(0.2126, 0.7152, 0.0722));
	float shadow_weight = 1.0 - smoothstep(0.04, 0.36, lum);
	vec3 shadow_tinted = src + vec3(0.008, 0.014, 0.045) * shadow_weight;

	// Vivid saturation & gentle S-curve contrast.
	vec3 graded = mix(vec3(lum), shadow_tinted, saturation_boost);
	graded = (graded - vec3(0.5)) * contrast_boost + vec3(0.5);
	graded += bloom * bloom_strength;

	// Subtle cinematic edge vignette.
	vec2 centered = SCREEN_UV - vec2(0.5);
	float vig = 1.0 - dot(centered, centered) * vignette_strength * 2.2;
	graded *= clamp(vig, 0.72, 1.0);

	COLOR = vec4(clamp(graded, vec3(0.0), vec3(1.0)), 1.0);
}
