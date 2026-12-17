shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform sampler2D ray_tex : source_color;
uniform vec4 ray_color : source_color = vec4(1.0, 0.92, 0.65, 0.28);
uniform float pulse_speed = 0.8;

void fragment() {
	vec4 tex = texture(ray_tex, UV);
	float shimmer = 0.82 + 0.18 * sin(TIME * pulse_speed + UV.x * 6.0);
	ALBEDO = tex.rgb * ray_color.rgb;
	ALPHA = tex.a * ray_color.a * shimmer;
}
