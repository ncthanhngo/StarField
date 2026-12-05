shader_type canvas_item;
// Ground tiles and ground decals: snow over the grass in winter.

#include "res://scenes/fx/snow.gdshaderinc"

void fragment() {
	COLOR = snowed(COLOR);
}
