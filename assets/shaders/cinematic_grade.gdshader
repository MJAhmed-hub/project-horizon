shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette_strength = 0.34;
uniform float underwater_strength = 0.0;
uniform float warmth = 0.04;

void fragment() {
	vec2 uv = SCREEN_UV;
	if (underwater_strength > 0.01) {
		uv.x += sin(uv.y * 18.0 + TIME * 2.4) * 0.0028 * underwater_strength;
		uv.y += cos(uv.x * 14.0 + TIME * 1.9) * 0.0020 * underwater_strength;
	}
	vec3 col = texture(screen_tex, uv).rgb;
	// Subtle filmic S-curve contrast + warm/cool grade
	col = clamp((col - 0.5) * 1.08 + 0.5, 0.0, 1.0);
	col.r += warmth * 0.08;
	col.b -= warmth * 0.05;
	if (underwater_strength > 0.01) {
		col = mix(col, col * vec3(0.75, 0.96, 1.12), underwater_strength * 0.45);
	}
	// Soft cinematic vignette
	vec2 d = SCREEN_UV - vec2(0.5);
	float vig = 1.0 - dot(d, d) * vignette_strength * 1.35;
	COLOR = vec4(col * clamp(vig, 0.45, 1.0), 1.0);
}
