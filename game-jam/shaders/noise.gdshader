shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D noise_texture : repeat_enable, filter_nearest;
uniform float strength : hint_range(0.0, 1.0, 0.1) = 0.5;

void fragment() {
	vec4 normal_color = textureLod(screen_texture, SCREEN_UV, 0.0);
	float noise_offset = texture(noise_texture, vec2(TIME)).x;
	vec4 noise_color = texture(noise_texture, UV + noise_offset * 10.0);
	COLOR = mix(normal_color, noise_color, strength);
}
