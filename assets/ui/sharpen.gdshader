shader_type canvas_item;

// Gentle unsharp mask. Amount stays low so edges crisp without halos.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 0.45) = 0.18;
uniform float radius : hint_range(0.5, 2.0) = 1.0;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * radius;
	vec3 center = texture(screen_texture, SCREEN_UV).rgb;
	vec3 blur = (
		texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb +
		texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb +
		texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb +
		texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb
	) * 0.25;
	vec3 sharp = center + (center - blur) * amount;
	COLOR = vec4(clamp(sharp, 0.0, 1.0), 1.0);
}
