shader_type canvas_item;
// Wind sway for trees and bushes: the top of the sprite leans, the base stays put.
// The phase comes from the node's world position so neighbours move out of step.
// The offset snaps to whole pixels to keep the pixel-art crisp.

// Leaves also get snow in winter.

#include "res://scenes/fx/snow.gdshaderinc"
uniform float amplitude = 1.5; // max lean in pixels at the very top
uniform float speed = 1.3;

void vertex() {
	float phase = MODEL_MATRIX[3].x * 0.05 + MODEL_MATRIX[3].y * 0.03;
	float gust = sin(TIME * speed + phase) + 0.4 * sin(TIME * speed * 2.7 + phase * 1.9);
	float lean = (1.0 - UV.y) * (1.0 - UV.y);
	VERTEX.x += round(gust * amplitude * lean);
}


void fragment() {
	COLOR = snowed(COLOR);
}
