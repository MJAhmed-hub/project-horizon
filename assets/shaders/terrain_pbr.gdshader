shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform sampler2D side_albedo : source_color;
uniform sampler2D side_normal : hint_normal;
uniform sampler2D top_albedo : source_color;
uniform sampler2D top_normal : hint_normal;
uniform vec4 top_tint : source_color = vec4(0.82, 0.96, 0.72, 1.0);
uniform vec4 side_tint : source_color = vec4(0.88, 0.90, 0.88, 1.0);
uniform float uv_scale = 0.22;
uniform float top_roughness = 0.82;
uniform float side_roughness = 0.68;
uniform float metallic_amt = 0.12;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(v_world_nrm);
	vec3 blend_w = abs(n);
	blend_w = pow(blend_w, vec3(3.0));
	blend_w /= max(blend_w.x + blend_w.y + blend_w.z, 0.001);

	vec2 uv_x = v_world_pos.zy * uv_scale;
	vec2 uv_y = v_world_pos.xz * uv_scale;
	vec2 uv_z = v_world_pos.xy * uv_scale;

	vec3 s_col = texture(side_albedo, uv_x).rgb * blend_w.x
	           + texture(side_albedo, uv_y).rgb * blend_w.y
	           + texture(side_albedo, uv_z).rgb * blend_w.z;
	vec3 s_nrm = texture(side_normal, uv_x).rgb * blend_w.x
	           + texture(side_normal, uv_y).rgb * blend_w.y
	           + texture(side_normal, uv_z).rgb * blend_w.z;

	vec3 t_col = texture(top_albedo, uv_y).rgb * top_tint.rgb;
	vec3 t_nrm = texture(top_normal, uv_y).rgb;

	float top_mask = smoothstep(0.45, 0.78, n.y);
	float ao = clamp(n.y * 0.35 + 0.78, 0.42, 1.0);

	ALBEDO = mix(s_col * side_tint.rgb, t_col, top_mask) * ao;
	NORMAL_MAP = mix(s_nrm, t_nrm, top_mask);
	NORMAL_MAP_DEPTH = 1.45;
	ROUGHNESS = mix(side_roughness, top_roughness, top_mask);
	METALLIC = metallic_amt * (1.0 - top_mask * 0.7);
	RIM = 0.36;
	RIM_TINT = 0.55;
}
