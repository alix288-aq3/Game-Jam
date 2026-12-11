shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D noise_texture : repeat_enable, filter_nearest;
uniform sampler2D second_noise_texture : repeat_enable, filter_nearest;
uniform float contrast : hint_range(0.0, 5.0, 0.1) = 2;
uniform float contrast_cutoff : hint_range(0.0, 1.0, 0.1) = 0.5;
uniform float contrast_noise : hint_range(0.0, 1.0, 0.1) = 0.1;
uniform float noise_overlay : hint_range(0.0, 1.0, 0.1) = 0.0;
uniform float pixelate_size : hint_range(1.0, 10.0, 0.1) = 3.0;
uniform float pixelate_overlay : hint_range(0.0, 1.0, 0.1) = 1.0;
uniform vec3 color_multiplier = vec3(1.0, 1.0, 1.0);

void fragment() {
	vec2 pixelate_uv = floor(SCREEN_UV / SCREEN_PIXEL_SIZE / pixelate_size) * SCREEN_PIXEL_SIZE * pixelate_size;
	vec4 pixel_color = textureLod(screen_texture, pixelate_uv, 0.0);
	vec4 normal_color = textureLod(screen_texture, SCREEN_UV, 0.0);
	vec4 color = mix(normal_color, pixel_color, pixelate_overlay);
	
	float noise_offset = texture(noise_texture, vec2(TIME)).x;
	vec2 noise_uv = SCREEN_UV / SCREEN_PIXEL_SIZE / 50.0;
	vec4 noise_color = texture(noise_texture, noise_uv + noise_offset * 10.0);
	
	vec4 scaled_noise_color = noise_color * contrast_noise;
	vec4 contrast_boosted = ((color - contrast_cutoff) * (contrast + (contrast * scaled_noise_color))) + contrast_cutoff;
	
	vec4 deepfry_color = contrast_boosted * vec4(color_multiplier, 1.0);
	
	vec4 noise_overlay_color = texture(second_noise_texture, UV + noise_offset * 10.0);
	
	COLOR = mix(deepfry_color, noise_overlay_color, noise_overlay);
}
