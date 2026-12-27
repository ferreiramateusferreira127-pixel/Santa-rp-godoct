shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 water_deep : source_color = vec4(0.015, 0.12, 0.32, 1.0);
uniform vec4 water_light : source_color = vec4(0.08, 0.50, 0.82, 1.0);
uniform float ripple_scale = 34.0;
uniform float wave_speed = 1.1;

void vertex() {
	float wave_a = sin(UV.x * ripple_scale + TIME * wave_speed);
	float wave_b = cos(UV.y * ripple_scale * 0.72 - TIME * wave_speed * 0.83);
	VERTEX.y += (wave_a + wave_b) * 0.012;
}

void fragment() {
	vec2 centered_uv = UV - vec2(0.5);
	float radial = length(centered_uv);
	float ripple = sin(radial * ripple_scale - TIME * wave_speed);
	float cross_wave = sin((UV.x + UV.y) * 22.0 + TIME * wave_speed * 0.63);
	float highlights = smoothstep(0.72, 0.98, ripple * 0.5 + cross_wave * 0.24 + 0.5);
	vec3 color = mix(water_deep.rgb, water_light.rgb, 0.34 + highlights * 0.42);
	ALBEDO = color;
	ROUGHNESS = 0.09;
	METALLIC = 0.04;
	SPECULAR = 0.9;
	EMISSION = water_light.rgb * (0.045 + highlights * 0.10);
	NORMAL = normalize(vec3(sin(UV.y * 30.0 + TIME) * 0.08, 1.0, cos(UV.x * 27.0 - TIME * 0.8) * 0.08));
}
