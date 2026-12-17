shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform sampler2D flow_tex : source_color;
uniform vec4 water_tint : source_color = vec4(0.75, 0.94, 1.0, 0.72);
uniform float scroll_speed = 1.6;

void fragment() {
	vec2 uv = vec2(UV.x, fract(UV.y - TIME * scroll_speed));
	vec4 tex = texture(flow_tex, uv);
	float edge_fade = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.85, UV.y);
	ALBEDO = tex.rgb * water_tint.rgb;
	ALPHA = tex.a * water_tint.a * (0.4 + 0.6 * edge_fade);
}
