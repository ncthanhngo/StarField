shader_type canvas_item;
// Whole-scene colour grade, drawn on a layer above the world and below the UI
// (DayCycle). Split toning: lit areas lean warm, shadows lean cool, plus a little
// saturation and contrast so shapes read solid (docs/art-bible.md, 3.4).

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec3 warm : source_color = vec3(1.0, 0.86, 0.62);
uniform vec3 cool : source_color = vec3(0.45, 0.48, 0.78);
uniform float strength : hint_range(0.0, 1.0) = 0.32;
uniform float saturation : hint_range(0.0, 2.0) = 1.12;
uniform float contrast : hint_range(0.5, 1.5) = 1.06;

void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	// Tint by brightness; dividing by the tint's mean keeps the brightness about the same.
	vec3 tone = mix(cool, warm, smoothstep(0.12, 0.7, l));
	tone /= max(dot(tone, vec3(1.0 / 3.0)), 0.001);
	c = mix(c, c * tone, strength);
	c = (c - 0.5) * contrast + 0.5;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
