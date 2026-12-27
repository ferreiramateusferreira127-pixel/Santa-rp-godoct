shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

uniform sampler2D foliage_color : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D foliage_mask : filter_linear_mipmap, repeat_disable;
uniform float alpha_threshold : hint_range(0.05, 0.95) = 0.38;
uniform float foliage_roughness : hint_range(0.0, 1.0) = 0.92;
uniform float wind_strength : hint_range(0.0, 0.4) = 0.06;
uniform float wind_speed : hint_range(0.0, 3.0) = 1.1;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float phase = origin.x * 0.7 + origin.z * 0.5;
	float gust = sin(TIME * wind_speed + phase) + 0.35 * sin(TIME * wind_speed * 2.3 + phase * 1.7);
	VERTEX.x += gust * wind_strength * (1.0 + UV.y * 0.25);
	VERTEX.z += gust * wind_strength * 0.5;
}

void fragment() {
	vec3 leaf_color = texture(foliage_color, UV).rgb;
	float leaf_mask = texture(foliage_mask, UV).r;
	ALBEDO = leaf_color * COLOR.rgb;
	ROUGHNESS = foliage_roughness;
	ALPHA = leaf_mask;
	ALPHA_SCISSOR_THRESHOLD = alpha_threshold;
}
