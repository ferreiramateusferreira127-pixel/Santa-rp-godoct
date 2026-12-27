shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

uniform sampler2D foliage_color : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D foliage_mask : filter_linear_mipmap, repeat_disable;
uniform float alpha_threshold : hint_range(0.05, 0.95) = 0.38;
uniform float foliage_roughness : hint_range(0.0, 1.0) = 0.92;

void fragment() {
	vec3 leaf_color = texture(foliage_color, UV).rgb;
	float leaf_mask = texture(foliage_mask, UV).r;
	ALBEDO = leaf_color * COLOR.rgb;
	ROUGHNESS = foliage_roughness;
	ALPHA = leaf_mask;
	ALPHA_SCISSOR_THRESHOLD = alpha_threshold;
}
