shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D leaf_tex : source_color;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float sway_speed = 1.8;
uniform float sway_amount = 0.18;
uniform float emission_strength = 0.0;

void vertex() {
	float weight = clamp(1.0 - UV.y, 0.0, 1.0);
	VERTEX.x += sin(TIME * sway_speed + NODE_POSITION_WORLD.x * 0.5 + UV.y * 2.5) * sway_amount * weight;
}

void fragment() {
	vec4 tex = texture(leaf_tex, UV);
	if (tex.a < 0.35) {
		discard;
	}
	ALBEDO = tex.rgb * tint.rgb;
	ROUGHNESS = 0.65;
	if (emission_strength > 0.01) {
		EMISSION = tex.rgb * tint.rgb * emission_strength;
	}
}
