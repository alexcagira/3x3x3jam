shader_type canvas_item;
// Redraws the whole screen with only three colours.
// Each pixel's brightness decides which one it gets: dark, middle or light.

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform vec4 color_dark : source_color = vec4(0.1, 0.1, 0.13, 1.0);
uniform vec4 color_middle : source_color = vec4(0.43, 0.43, 0.5, 1.0);
uniform vec4 color_light : source_color = vec4(1.0);
// Brightness (0 = black, 1 = white) where dark turns into middle, and middle into light.
uniform float dark_below : hint_range(0.0, 1.0) = 0.33;
uniform float light_above : hint_range(0.0, 1.0) = 0.66;

void fragment() {
	vec3 original = texture(screen_texture, SCREEN_UV).rgb;
	float brightness = max(original.r, max(original.g, original.b));
	if (brightness < dark_below) {
		COLOR = color_dark;
	} else if (brightness < light_above) {
		COLOR = color_middle;
	} else {
		COLOR = color_light;
	}
}
