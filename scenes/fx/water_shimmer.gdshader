shader_type canvas_item;
// Painted water comes alive (the farm's ground art, the islands'): slow wave bands step the
// open water one shade lighter or darker as they roll by, and the foam line laps in and out.
// Only pixels in the painted water ramp change; sand, grass and paths are left alone.
// The ramp is WATER in tools/art_palette.gd (dark to light).

const vec3 WATER[5] = vec3[5](vec3(42.0, 120.0, 144.0) / 255.0, vec3(47.0, 135.0, 152.0) / 255.0,
	vec3(60.0, 163.0, 178.0) / 255.0, vec3(92.0, 188.0, 196.0) / 255.0, vec3(191.0, 232.0, 230.0) / 255.0);

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

int shade(vec3 c) {
	for (int i = 0; i < 5; i++) {
		if (distance(c, WATER[i]) < 0.02) {
			return i;
		}
	}
	return -1;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	int i = c.a > 0.5 ? shade(c.rgb) : -1;
	if (i >= 0) {
		vec2 p = floor(world);
		int j = i;
		float lap = sin(TIME * 1.6 + p.x * 0.19 + p.y * 0.11);
		if (i == 4) {
			j = lap < -0.45 ? 3 : 4; // foam draws back
		} else if (i == 3 && lap > 0.55) {
			vec2 px = TEXTURE_PIXEL_SIZE;
			if (shade(texture(TEXTURE, UV + vec2(px.x, 0.0)).rgb) == 4 || shade(texture(TEXTURE, UV - vec2(px.x, 0.0)).rgb) == 4
					|| shade(texture(TEXTURE, UV + vec2(0.0, px.y)).rgb) == 4 || shade(texture(TEXTURE, UV - vec2(0.0, px.y)).rgb) == 4) {
				j = 4; // and runs up again
			}
		} else if (i <= 2) {
			float w = sin(p.x * 0.09 + p.y * 0.21 - TIME * 1.1) + 0.6 * sin(p.x * 0.047 - p.y * 0.13 + TIME * 0.6);
			if (w > 1.3) {
				j = i + 1;
			} else if (w < -1.4 && i > 0) {
				j = i - 1;
			}
		}
		COLOR = vec4(WATER[j], c.a);
	}
}
