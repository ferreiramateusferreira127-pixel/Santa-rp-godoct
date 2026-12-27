shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 water_deep : source_color = vec4(0.035, 0.24, 0.29, 1.0);
uniform vec4 water_light : source_color = vec4(0.24, 0.66, 0.68, 1.0);
uniform float ripple_scale = 34.0;
uniform float wave_speed = 1.1;

void fragment() {
	vec2 centered_uv = UV - vec2(0.5);
	float radial = length(centered_uv);
	float ripple = sin(radial * ripple_scale - TIME * wave_speed);
	float cross_wave = sin((UV.x + UV.y) * 22.0 + TIME * wave_speed * 0.63);
	float highlights = smoothstep(0.72, 0.98, ripple * 0.5 + cross_wave * 0.24 + 0.5);
	vec3 color = mix(water_deep.rgb, water_light.rgb, 0.22 + highlights * 0.38);
	ALBEDO = color;
	ROUGHNESS = 0.18;
	METALLIC = 0.12;
	EMISSION = water_light.rgb * highlights * 0.055;
	NORMAL = normalize(vec3(sin(UV.y * 30.0 + TIME) * 0.08, 1.0, cos(UV.x * 27.0 - TIME * 0.8) * 0.08));
}
