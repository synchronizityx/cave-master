shader_type canvas_item;

// Soften harsh sketch edges, then a light nearest-pixel snap for 16-bit charm.
// Applied only to the gameplay world layer so HUD and menus stay native-sharp.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform vec2 view_size = vec2(480.0, 270.0);
uniform float soften : hint_range(0.0, 0.45) = 0.22;
uniform float pixel_mix : hint_range(0.0, 1.0) = 0.38;

void fragment() {
	vec2 px = 1.0 / view_size;
	vec3 center = texture(screen_texture, SCREEN_UV).rgb;
	vec3 blur = (
		texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb +
		texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb +
		texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb +
		texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb
	) * 0.25;
	vec3 calmed = mix(center, blur, soften);
	vec2 snapped = (floor(SCREEN_UV * view_size) + vec2(0.5)) / view_size;
	vec3 crisp = texture(screen_texture, snapped).rgb;
	COLOR = vec4(mix(calmed, crisp, pixel_mix), 1.0);
}
