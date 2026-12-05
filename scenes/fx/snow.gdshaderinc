// Winter: green pixels (grass, leaves) turn to snow as the global `snow_cover` goes 0 -> 1.
// Dirt, wood, stone and water keep their colours; shading follows the pixel's brightness.

global uniform float snow_cover;

vec4 snowed(vec4 c) {
	float green = c.g - max(c.r, c.b);
	float m = snow_cover * smoothstep(0.015, 0.09, green);
	float light = dot(c.rgb, vec3(0.3, 0.55, 0.15));
	vec3 snow = mix(vec3(0.72, 0.8, 0.92), vec3(0.98, 0.99, 1.0), smoothstep(0.25, 0.65, light));
	return vec4(mix(c.rgb, snow, m), c.a);
}
