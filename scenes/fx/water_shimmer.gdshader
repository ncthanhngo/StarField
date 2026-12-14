shader_type canvas_item;
// Painted water comes alive (the farm's ground art, the islands'):
// - near a beach, long unbroken waves follow the shoreline in and break white on the sand;
//   the art keeps each water pixel's distance from the sand in its alpha
//   (tools/distance_field.gd shore_alpha: 1 - px / 150, 1 = no beach near);
// - the shore foam laps in and out;
// - out in open water a few soft ripples glint and fade.
// Only pixels in the painted water ramp change, and they come out opaque.
// The ramps are WATER and LUSH_WATER in tools/art_palette.gd (dark to light); a pixel
// stays in its own ramp.

const vec3 WATER[5] = vec3[5](vec3(42.0, 120.0, 144.0) / 255.0, vec3(47.0, 135.0, 152.0) / 255.0,
	vec3(60.0, 163.0, 178.0) / 255.0, vec3(92.0, 188.0, 196.0) / 255.0, vec3(191.0, 232.0, 230.0) / 255.0);
const vec3 LUSH[5] = vec3[5](vec3(74.0, 152.0, 208.0) / 255.0, vec3(90.0, 171.0, 222.0) / 255.0,
	vec3(132.0, 200.0, 239.0) / 255.0, vec3(168.0, 220.0, 246.0) / 255.0, vec3(244.0, 252.0, 254.0) / 255.0);
const float WAVE_GAP = 26.0; // px between shore waves
const float WAVE_REACH = 44.0; // px out from the sand where they show
const float WAVE_SPEED = 0.22; // waves per second
const vec2 RIPPLE_CELL = vec2(40.0, 22.0); // at most one ripple in each

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

int shade(vec3 c) {
	for (int i = 0; i < 5; i++) {
		if (distance(c, WATER[i]) < 0.02) {
			return i;
		}
		if (distance(c, LUSH[i]) < 0.02) {
			return i + 5;
		}
	}
	return -1;
}

float hash(vec2 v) {
	return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	int i = c.a > 0.5 ? shade(c.rgb) : -1;
	bool lush = i >= 5;
	i = lush ? i - 5 : i;
	if (i >= 0) {
		vec2 p = floor(world);
		int j = i;
		float lap = sin(TIME * 1.6 + p.x * 0.19 + p.y * 0.11);
		float d = (1.0 - c.a) * 150.0; // px from the sand
		if (i == 4) {
			j = lap < -0.2 ? 3 : 4; // the shore foam draws back
		} else if (c.a < 0.997 && d < WAVE_REACH) {
			// A wave starts out at WAVE_REACH and rolls in to the sand: thin and pale far out,
			// a thick white crest close in.
			float ph = d / WAVE_GAP + TIME * WAVE_SPEED;
			float k = fract(ph) * WAVE_GAP; // px behind the crest
			float near = 1.0 - d / WAVE_REACH;
			float width = 1.0 + floor(near * 2.5);
			if (k < width) {
				j = near > 0.55 ? 4 : 3;
			} else if (k < width + 1.0 && near > 0.3) {
				j = 3;
			} else if (k < width + 2.0) {
				j = max(i - 1, 0); // the trough behind it
			}
		} else if (i <= 2) {
			vec2 q = p + vec2(TIME * 2.5, 0.0);
			vec2 cell = floor(q / RIPPLE_CELL);
			float h = hash(cell);
			float glint = sin(TIME * 0.9 + h * 37.0);
			vec2 r = floor(q - cell * RIPPLE_CELL) - floor(vec2(4.0 + h * 24.0, 4.0 + fract(h * 9.7) * 12.0));
			// a soft arc 9 px long, lit while it glints
			bool arc = (r.y == 0.0 && r.x >= 2.0 && r.x <= 6.0) || (r.y == 1.0 && (r.x == 1.0 || r.x == 7.0))
				|| (r.y == 2.0 && (r.x == 0.0 || r.x == 8.0));
			if (glint > 0.4 && arc) {
				j = min(i + (glint > 0.8 ? 2 : 1), 3);
			}
		}
		COLOR = vec4(lush ? LUSH[j] : WATER[j], 1.0);
	}
}
